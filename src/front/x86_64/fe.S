	.file	"fe.S"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"Sure"
.LC1:
	.string	"Here"
.LC2:
	.string	"The "
.LC3:
	.string	"Please"
	.text
	.p2align 4
	.type	is_prose_line, @function
is_prose_line:
	jmp	.L63
	.p2align 4
	.p2align 4,,10
	.p2align 3
.L44:
	addq	$1, %rdi
.L63:
	movzbl	(%rdi), %edx
	cmpb	$32, %dl
	je	.L44
	cmpb	$9, %dl
	je	.L44
	testb	%dl, %dl
	je	.L58
	cmpb	$123, %dl
	je	.L58
	movzbl	(%rdi), %ecx
	cmpl	$108, %ecx
	je	.L66
.L16:
	movzbl	(%rdi), %r8d
	cmpl	$107, %r8d
	je	.L67
.L17:
	cmpb	$35, %dl
	je	.L60
	cmpl	$96, %ecx
	jne	.L11
	cmpb	$96, 1(%rdi)
	je	.L68
.L11:
	subq	$24, %rsp
	movl	$4, %edx
	leaq	.LC0(%rip), %rsi
	movl	%r8d, 12(%rsp)
	movq	%rdi, (%rsp)
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movl	$4, %edx
	leaq	.LC1(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	cmpl	$73, 12(%rsp)
	movq	(%rsp), %rdi
	je	.L69
.L18:
	movl	$4, %edx
	leaq	.LC2(%rip), %rsi
	movq	%rdi, (%rsp)
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movl	$6, %edx
	leaq	.LC3(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L9
	movq	(%rsp), %rdi
	movzbl	(%rdi), %eax
	testb	%al, %al
	je	.L5
	addq	$1, %rdi
	.p2align 4
	.p2align 3
.L14:
	cmpb	$42, %al
	jne	.L15
	movzbl	(%rdi), %eax
	cmpb	$42, %al
	je	.L9
	testb	%al, %al
	je	.L5
	addq	$1, %rdi
.L15:
	movzbl	(%rdi), %eax
	addq	$1, %rdi
	testb	%al, %al
	jne	.L14
.L5:
	xorl	%eax, %eax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L66:
	cmpb	$105, 1(%rdi)
	jne	.L16
	movzbl	2(%rdi), %eax
	subl	$32, %eax
	jne	.L16
	ret
	.p2align 4,,10
	.p2align 3
.L58:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L67:
	movzbl	1(%rdi), %eax
	subl	$32, %eax
	jne	.L17
	ret
.L68:
	cmpb	$96, 2(%rdi)
	jne	.L11
.L60:
	movl	$1, %eax
	ret
.L69:
	cmpb	$32, 1(%rdi)
	jne	.L18
.L9:
	movl	$1, %eax
	addq	$24, %rsp
	ret
	.size	is_prose_line, .-is_prose_line
	.section	.rodata.str1.1
.LC5:
	.string	"too many locals"
	.section	.rodata.str1.8
	.align 8
.LC6:
	.string	"  lyn FILE [ARG...] | --check FILE | --fmt FILE|FOLDER | --aot FILE -o OUT | debug FILE | prof [--only NAME] FILE | cover FILE | code FILE FN | qa | --safe-check FILE | --safe-own FILE | --hot-patch BASE PATCH | harness FILE | --version\n  lyn help  (commands: cat ls cp find ...)\n  LYN_OPT=0 lyn FILE  (without the optimizer)\n"
.LChot_patch:
	.string	"--hot-patch"
	.text
	.p2align 4
	.type	usage, @function
usage:
	subq	$8, %rsp
	movq	stderr(%rip), %rsi
	leaq	lyn_version(%rip), %rdi		/* of lyn.toml: tools/cmd/build.lyn */
	call	fputs@PLT
	movl	$10, %edi
	movq	stderr(%rip), %rsi
	call	fputc@PLT
	movq	stderr(%rip), %rsi
	leaq	.LC6(%rip), %rdi
	call	fputs@PLT
	movl	$2, %edi
	call	exit@PLT
	.size	usage, .-usage
	.p2align 4
	.type	tok_push, @function
tok_push:
	subq	$24, %rsp
	movslq	tok_n(%rip), %rdx
	movl	tok_cap(%rip), %eax
	movq	toks(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L87
	testl	%eax, %eax
	jne	.L91
	movq	src_n(%rip), %rax		/* of the length of the text: there are more letters than three to each piece, nearly always */
	xorl	%edx, %edx
	movl	$3, %ecx
	divq	%rcx
	xorl	%edx, %edx
	addl	$256, %eax
	movl	%eax, %esi
	salq	$5, %rsi
.L88:
	movl	%edx, 12(%rsp)
	movl	%eax, tok_cap(%rip)
	call	fe_realloc
	movslq	12(%rsp), %rdx
	movq	%rax, toks(%rip)
	movq	%rax, %rdi
.L87:
	movl	$0, 36(%rsp)			/* its two halves that nobody writes: what was in the stack beside a line may look like an address of our heap, and then */
	movl	$0, 60(%rsp)			/* image.S makes no file of the program. In Windows, where the heap has always one place, never */
	movdqu	32(%rsp), %xmm0
	leal	1(%rdx), %eax
	salq	$5, %rdx
	movl	%eax, tok_n(%rip)
	movups	%xmm0, (%rdi,%rdx)
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 16(%rdi,%rdx)
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L91:
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$5, %rsi
	jmp	.L88
	.size	tok_push, .-tok_push
	.p2align 4
	.globl	env_push
	.type	env_push, @function
env_push:
	subq	$24, %rsp
	movslq	env_n(%rip), %rdx
	movl	env_cap(%rip), %eax
	movq	%rdi, %rcx
	movq	env(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L93
	/* The env stack must never move: evaluators hold pointers to variable slots (assignment
	   targets, argument values) across calls that push more locals, and a realloc at cap 64
	   left them writing into freed memory (#547). Reserve a big virtual range once
	   (MAP_NORESERVE, 4M entries * 48 B) and bump inside it; out of reserve -> E507. */
	testl	%eax, %eax
	jne	.Lenv_full
	movq	%rcx, 8(%rsp)
	movl	%edx, 4(%rsp)
	xorl	%edi, %edi
	movl	$201326592, %esi
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.Lenv_full
	movl	$4194304, env_cap(%rip)
	movq	8(%rsp), %rcx
	movslq	4(%rsp), %rdx
	movq	%rax, env(%rip)
	movq	%rax, %rdi
.L93:
	leal	1(%rdx), %eax
	movdqu	32(%rsp), %xmm0
	movl	%eax, env_n(%rip)
	leaq	(%rdx,%rdx,2), %rax
	salq	$4, %rax
	addq	%rax, %rdi
	movq	64(%rsp), %rax
	movups	%xmm0, 8(%rdi)
	movdqu	48(%rsp), %xmm0
	movq	%rcx, (%rdi)
	movq	%rax, 40(%rdi)
	movups	%xmm0, 24(%rdi)
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.Lenv_full:
	leaq	.Lenv_ovf(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	env_push, .-env_push

/* env_push for `x := e`: reuse the entry when this call already bound the name.
 * Pushing a new one per loop iteration made loops quadratic and ended in E507. */
	.type	env_drop, @function
env_drop:					/* rdi = env_n right after the push */
	cmpl	env_n(%rip), %edi
	jne	1f
	subl	$1, env_n(%rip)
	ret
1:	leaq	(%rdi,%rdi,2), %rax		/* names bound by the body stay visible */
	salq	$4, %rax
	addq	env(%rip), %rax
	leaq	.Lenv_dead(%rip), %rcx
	movq	%rcx, -48(%rax)
	ret
.Lenv_dead:
	.string	""
	.size	env_drop, .-env_drop

	.type	env_bind, @function
env_bind:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movslq	call_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	.Lebn_new
	leaq	run_env_arr(%rip), %rcx
	movslq	(%rcx,%rax,4), %r13
	movslq	env_n(%rip), %rbx
	movq	%rdi, %r12
.Lebn_l:
	decq	%rbx
	cmpq	%r13, %rbx
	jl	.Lebn_miss
	leaq	(%rbx,%rbx,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movq	(%rax), %rdi
	cmpq	%r12, %rdi
	je	.Lebn_hit
	movzbl	(%rdi), %ecx
	cmpb	(%r12), %cl
	jne	.Lebn_l
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lebn_l
.Lebn_hit:
	leaq	(%rbx,%rbx,2), %rax
	salq	$4, %rax
	addq	env(%rip), %rax
	movdqu	32(%rsp), %xmm0
	movups	%xmm0, 8(%rax)
	movdqu	48(%rsp), %xmm0
	movups	%xmm0, 24(%rax)
	movq	64(%rsp), %rcx
	movq	%rcx, 40(%rax)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lebn_miss:
	movq	%r12, %rdi
.Lebn_new:
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	env_push
	.size	env_bind, .-env_bind
	.section	.rodata
.Lenv_ovf:
	.string	"E507: environment stack exhausted (too many live locals / recursion)"
	.text
	.p2align 4
	.globl	aalloc
	.type	aalloc, @function
aalloc:
	cmpl	$0, gc_on(%rip)			/* run time: collected heap (gc.S) */
	jne	gc_alloc
	leaq	7(%rdi), %rdx
	movq	arena_n(%rip), %rcx
	movq	arena_cap(%rip), %rax
	andq	$-8, %rdx
	movq	arena(%rip), %rdi
	addq	%rcx, %rdx
	cmpq	%rdx, %rax
	jnb	.L108
	/* The arena must never move (AST nodes, strings and env values point into it):
	   no realloc. Reserve a big virtual range once (MAP_NORESERVE, 8 GiB, fallback 2 GiB) and bump inside it;
	   pages are committed only when touched. Out of reserve -> abort (clean, no dangling pointers). */
	testq	%rdi, %rdi
	jne	.L106
	subq	$24, %rsp
	movq	%rdx, 8(%rsp)
	movq	%rcx, (%rsp)
	movabsq	$8589934592, %rsi
	movq	img_at(%rip), %rdi		/* 0, or where an image wants it */
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	jne	.Lar_ok
	movabsq	$2147483648, %rsi
	xorl	%edi, %edi
	movl	$3, %edx
	movl	$16418, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	.L106
	movq	%rax, arena(%rip)
	movabsq	$2147483648, %rsi
	jmp	.Lar_set
.Lar_ok:
	movq	%rax, arena(%rip)
	movabsq	$8589934592, %rsi
.Lar_set:
	movq	%rsi, arena_cap(%rip)
	movq	8(%rsp), %rdx
	cmpq	%rdx, %rsi
	jb	.L106
	movq	(%rsp), %rcx
	movq	arena(%rip), %rax
	leaq	(%rax,%rcx), %rax
	movq	%rdx, arena_n(%rip)
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L108:
	movq	%rdx, arena_n(%rip)
	leaq	(%rdi,%rcx), %rax
	ret
	.section	.text.unlikely
	.type	aalloc.cold, @function
aalloc.cold:
.LFSB25:
.L106:
	call	abort@PLT
	.text
	.size	aalloc, .-aalloc
	.section	.text.unlikely
	.size	aalloc.cold, .-aalloc.cold
	.text
	.p2align 4
	.globl	astr
	.type	astr, @function
astr:
	pushq	%rbp
	movq	%rdi, %rbp
	pushq	%rbx
	subq	$8, %rsp
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	gc_raw				/* letters only */
	addq	$8, %rsp
	movq	%rbx, %rdx
	movq	%rbp, %rsi
	popq	%rbx
	movq	%rax, %rdi
	popq	%rbp
	jmp	memcpy@PLT
	.size	astr, .-astr
	.p2align 4
	.globl	acat
	.type	acat, @function
acat:
	pushq	%r12
	movq	%rdi, %r12
	pushq	%rbp
	movq	%rsi, %rbp
	pushq	%rbx
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	leaq	1(%rbx,%rax), %rdi
	call	aalloc
	movq	%r12, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	stpcpy@PLT
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.size	acat, .-acat
	.text
	.p2align 4
	.set	FIH, 4096
	.local	fi_n, fi_room, fi_next
	.comm	fi_n, 4, 4			/* how many functions are in these lists */
	.comm	fi_room, 4, 4
	.comm	fi_next, 8, 8			/* of each function: the next one whose name alone has that hash, and one more */
	.pushsection .bss.zz,"aw",@nobits
	.balign	8
fi_head: .skip	4*FIH				/* the first one, and one more */
fi_last: .skip	4*FIH
	.popsection
/* the lists have all functions that there are now. All registers but rax are kept */
	.type	fi_sync, @function
fi_sync:
	movl	nfns(%rip), %eax
	cmpl	fi_n(%rip), %eax
	jne	1f
	ret
1:	pushq	%rbx
	pushq	%rbp
	pushq	%rdi
	pushq	%rsi
	pushq	%rcx
	pushq	%rdx
	pushq	%r12
	movslq	fi_n(%rip), %rbx
	movl	%eax, %ebp
	testl	%ebx, %ebx
	je	2f
	cmpl	%ebx, %ebp
	jg	3f
2:	xorl	%ebx, %ebx			/* others: from the first one */
	leaq	fi_head(%rip), %rdi
	xorl	%eax, %eax
	movl	$FIH, %ecx
	rep stosq
3:	cmpl	fi_room(%rip), %ebp
	jle	4f
	leal	256(%rbp,%rbp), %esi
	movl	%esi, fi_room(%rip)
	movslq	%esi, %rsi
	shlq	$2, %rsi
	movq	fi_next(%rip), %rdi
	call	fe_realloc
	movq	%rax, fi_next(%rip)
4:	cmpl	%ebp, %ebx
	jge	9f
	leaq	(%rbx,%rbx,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	movq	fi_next(%rip), %r12
	movl	$0, (%r12,%rbx,4)
	incq	%rbx
	testq	%rdi, %rdi
	je	4b
	call	rk_hash
	andl	$FIH-1, %eax
	leaq	fi_last(%rip), %rcx
	movslq	(%rcx,%rax,4), %rdx
	movl	%ebx, (%rcx,%rax,4)
	testl	%edx, %edx
	je	5f
	movl	%ebx, -4(%r12,%rdx,4)
	jmp	4b
5:	leaq	fi_head(%rip), %rcx
	movl	%ebx, (%rcx,%rax,4)
	jmp	4b
9:	movl	%ebp, fi_n(%rip)
	popq	%r12
	popq	%rdx
	popq	%rcx
	popq	%rsi
	popq	%rdi
	popq	%rbp
	popq	%rbx
	ret

/* the name rdi, alone: rsi 0, or the text where its module is, up to the point that is just before rdi; edx where to go on, 0 the first > rax the function that has
 * it, 0 none, and then edx where to go on for one more */
	.type	fi_look, @function
fi_look:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	%edx, %ebx
	testl	%ebx, %ebx
	jne	1f
	call	fi_sync
	call	rk_hash
	andl	$FIH-1, %eax
	leaq	fi_head(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
	testl	%ebx, %ebx
	jne	1f
7:	xorl	%eax, %eax
	jmp	9f
1:	leal	-1(%rbx), %eax
	leaq	(%rax,%rax,2), %rcx
	shlq	$5, %rcx
	addq	fns(%rip), %rcx
	movq	fi_next(%rip), %rdx
	movl	(%rdx,%rax,4), %ebx
	movq	8(%rcx), %r8
	xorl	%edx, %edx
2:	movzbl	(%r12,%rdx), %esi
	cmpb	(%r8,%rdx), %sil
	jne	5f
	incq	%rdx
	testl	%esi, %esi
	jne	2b
	testq	%r13, %r13
	je	8f
	movq	(%rcx), %r8			/* and its module */
	testq	%r8, %r8
	je	5f
	movq	%r13, %rdi
3:	movzbl	(%r8), %esi
	testl	%esi, %esi
	je	4f
	cmpb	(%rdi), %sil
	jne	5f
	incq	%r8
	incq	%rdi
	jmp	3b
4:	incq	%rdi				/* and then the point */
	cmpq	%r12, %rdi
	je	8f
5:	testl	%ebx, %ebx
	jne	1b
	jmp	7b
8:	movq	%rcx, %rax
	movl	%ebx, %edx
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	.type	find_fn0, @function
/* rdi a name, or module.name > rax the first function that is called so, 0 none */
find_fn0:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rdi, %r13
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fi_look
	movq	%rax, %r12
1:	movzbl	(%r13), %eax			/* a.b: b of a. P.m of a is a.P.m */
	incq	%r13
	testl	%eax, %eax
	je	9f
	cmpl	$'.', %eax
	jne	1b
	movq	%r13, %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	call	fi_look
	testq	%rax, %rax
	je	1b
	testq	%r12, %r12
	je	2f
	cmpq	%r12, %rax
	cmova	%r12, %rax
2:	movq	%rax, %r12
	jmp	1b
9:	movq	%r12, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	find_fn0, .-find_fn0

/* find_fn(name): an unqualified name is first a function of the CALLER'S module (checker:
 * chk_mod; evaluator: run_mod_arr[call_depth], set by fn_call), then one of the language, then
 * the first match in any import. A `get` in one module never hides the language's `get` in
 * another. Answers are remembered per call site: a name in the tree keeps its address.
 * (#549, #534) */
	.text
	.p2align 4
	.globl	find_fn
	.type	find_fn, @function
find_fn:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	chk_mod(%rip), %r12
	testq	%r12, %r12
	jne	1f
	movslq	call_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	1f
	leaq	run_mod_arr(%rip), %rcx
	movq	(%rcx,%rax,8), %r12
1:	movq	%rbx, %rax
	leaq	(%rax,%r12,2), %rax
	shrq	$3, %rax
	andl	$16383, %eax
	leaq	(%rax,%rax,4), %rax
	leaq	ff_seen(%rip), %r15
	leaq	(%r15,%rax,8), %r15		/* name module nfns copy answer */
	cmpq	(%r15), %rbx
	jne	2f
	cmpq	8(%r15), %r12
	jne	2f
	movslq	nfns(%rip), %rax
	cmpq	16(%r15), %rax
	jne	2f
	movq	%rbx, %rdi
	movq	24(%r15), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2f
	movq	32(%r15), %rax
	jmp	9f
2:	call	find_fn_slow
	movq	%rax, %r13
	movq	24(%r15), %rdi
	call	fe_free
	movq	%rbx, %rdi
	call	fe_strdup
	movq	%rax, 24(%r15)
	movq	%rbx, (%r15)
	movq	%r12, 8(%r15)
	movslq	nfns(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%r13, 32(%r15)
	movq	%r13, %rax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	find_fn, .-find_fn

/* own_fn(name), without a point: the function with that name of the module that asks, 0 it has none */
	.globl	own_fn
	.type	own_fn, @function
own_fn:
	pushq	%rbx
	call	find_fn
	movq	%rax, %rbx
	testq	%rax, %rax
	je	9f
	movq	(%rax), %rdi
	movq	chk_mod(%rip), %rsi		/* as find_fn */
	testq	%rsi, %rsi
	jne	1f
	movslq	call_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	8f
	leaq	run_mod_arr(%rip), %rcx
	movq	(%rcx,%rax,8), %rsi
	testq	%rsi, %rsi
	je	8f
1:	cmpq	%rsi, %rdi
	je	9f
	call	qcmp
	testl	%eax, %eax
	je	9f
8:	xorl	%ebx, %ebx
9:	movq	%rbx, %rax
	popq	%rbx
	ret
	.size	own_fn, .-own_fn

/* rbx=name r12=module or 0 → rax. Keeps rbx r12 r15 */
	.type	find_fn_slow, @function
find_fn_slow:
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rbx, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	jne	.Lff_orig
	movq	%rbx, %rdi			/* nearly all the names that come here are of the language: nobody has them */
	call	ucb_may
	testl	%eax, %eax
	je	.Lff_ret
	testq	%r12, %r12
	je	.Lff_orig
	xorl	%edx, %edx
.Lff_l:
	movq	%rbx, %rdi
	xorl	%esi, %esi
	call	fi_look
	testq	%rax, %rax
	je	.Lff_core
	movq	%rax, %r14
	movl	%edx, %r13d
	movq	0(%r14), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	movl	%r13d, %edx
	movq	%r14, %rax
	je	.Lff_ret
	testl	%edx, %edx
	jne	.Lff_l
.Lff_core:
	leaq	ff_core(%rip), %r14
3:	cmpb	$0, (%r14)
	je	4f
	movq	%r14, %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	je	.Lff_none
	movq	%r14, %rdi
	call	strlen@PLT
	leaq	1(%r14,%rax), %r14
	jmp	3b
4:	movq	%rbx, %rdi
	call	sp_row
	testq	%rax, %rax
	je	.Lff_orig
.Lff_none:
	xorl	%eax, %eax
	jmp	.Lff_ret
.Lff_orig:
	movq	%rbx, %rdi
	call	find_fn0
.Lff_ret:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	ret
	.size	find_fn_slow, .-find_fn_slow
	.section	.rodata
ff_core:
	.string	"get"
	.string	"get_or"
	.string	"len"
	.string	"print"
	.string	"range"
	.string	"abs"
	.string	"clamp"
	.string	"str_len"
	.string	"str_int"
	.string	"str_float"
	.string	"str_concat"
	.string	"str_slice"
	.string	"str_contains"
	.string	"str_format"
	.string	"list_filter"
	.string	"list_map"
	.string	"list_pop"
	.string	"list_rev"
	.string	"list_set"
	.string	"list_slice"
	.string	"list_sum"
	.string	"map_new"
	.string	"map_get"
	.string	"map_set"
	.string	"json_parse"
	.string	"json_stringify"
	.string	"env_get"
	.string	"read_file"
	.string	"read_file_soft"
	.string	"write_file"
	.string	"http_get"
	.string	"dbg"
	.irp	n, assert, loan, sql_eval, pg_eval, sh_eval, py_call, js_eval, c_eval, asm_eval, lua_eval, perl_eval, deno_eval, html_eval, css_eval, html_write, css_write, browser_eval, wrapping_add, wrapping_sub, wrapping_mul, grad_rev, vjp, intent, intent_ok, intent_wire, intent_parse
	.string	"\n"
	.endr
	.byte	0
	.text
	.globl	ff_seen, ff_seen_end
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
ff_seen:	.skip	655360			/* 16384 of 40: the checker asks twice for each name */
ff_seen_end:
	.popsection
	.bss
	.comm	chk_mod,8,8
	.comm	chk_fn,8,8
	.globl	pv_file, pv_want
	.comm	pv_file,8,8			/* lyn --check FILE: prove still runs when a type check failed */
	.comm	pv_want,4,4
	.comm	lit_tab,8,8
	.comm	lit_mask,8,8
	.comm	lit_n,8,8
	.pushsection .bss.zz,"aw",@nobits
	.globl	run_fn_arr
	.balign	8
run_fn_arr:	.skip	32768	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.globl	run_mod_arr
	.balign	8
run_mod_arr:	.skip	32768	
	.popsection
	.text

/* rdi=method short name (e.g. "tag"). rax=fn* whose name ends with .meth, else 0 */
	.globl	find_method
	.type	find_method, @function
find_method:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movl	nfns(%rip), %r13d
	testl	%r13d, %r13d
	jle	.Lfm0
	xorl	%r14d, %r14d
	movq	fns(%rip), %rbx
.Lfm_loop:
	cmpl	%r13d, %r14d
	jge	.Lfm0
	/* fn stride 96 (3*32): name @8 */
	leaq	(%r14,%r14,2), %rax
	salq	$5, %rax
	leaq	(%rbx,%rax), %r8
	movq	8(%r8), %rdi
	testq	%rdi, %rdi
	je	.Lfm_next
	pushq	%r8
	movl	$46, %esi
	call	strrchr@PLT
	popq	%r8
	testq	%rax, %rax
	je	.Lfm_next
	leaq	1(%rax), %rdi
	movq	%r12, %rsi
	pushq	%r8
	call	qcmp
	popq	%r8
	testl	%eax, %eax
	jne	.Lfm_next
	movq	%r8, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lfm_next:
	incl	%r14d
	jmp	.Lfm_loop
.Lfm0:
	xorl	%eax, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	find_method, .-find_method

	.section	.rodata.str1.1
.LC9:
	.string	"lyn: "
	.text
	.p2align 4
	.globl	die
	.text
	.type	die, @function
die:
	cmpb	$1, (%rdi)			/* of the text of a program: syntax.S says it */
	je	syn_die
	movl	$0, sy_on(%rip)			/* the mistake is told in the true world: its line is in a true file */
	movq	$0, sy_clock(%rip)
	pushq	%rbx
	leaq	16(%rsp), %r10			/* arguments on the stack */
	movq	%rdi, %rbx
	subq	$208, %rsp
	andq	$-16, %rsp			/* some callers are misaligned; never crash here */
	movq	%rsi, 40(%rsp)
	movq	%rdx, 48(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%r8, 64(%rsp)
	movq	%r9, 72(%rsp)
	testb	%al, %al
	je	.L134
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm1, 96(%rsp)
	movaps	%xmm2, 112(%rsp)
	movaps	%xmm3, 128(%rsp)
	movaps	%xmm4, 144(%rsp)
	movaps	%xmm5, 160(%rsp)
	movaps	%xmm6, 176(%rsp)
	movaps	%xmm7, 192(%rsp)
.L134:
	movq	$0, %rax
	movq	%rax, 24(%rsp)
	xorl	%eax, %eax
	movl	$5, %edx
	movl	$1, %esi
	movq	stderr(%rip), %rcx
	movq	%r10, %rax
	leaq	.LC9(%rip), %rdi
	movl	$8, (%rsp)
	movq	%rax, 8(%rsp)
	leaq	32(%rsp), %rax
	movl	$48, 4(%rsp)
	movq	%rax, 16(%rsp)
	cmpl	$0, mist_on(%rip)		/* --check says all of them, each one once: mistakes.S */
	jne	.Ldie_many
	call	fwrite@PLT
	movq	stderr(%rip), %rdi
	movq	%rsp, %rdx
	movq	%rbx, %rsi
	call	vfprintf@PLT
.Ldie_where:
	cmpq	$0, dbg_catch(%rip)		/* in what p asks, and not in a function that it calls: who asks knows where */
	je	1f
	movl	call_depth(%rip), %eax
	cmpl	dbg_catchd(%rip), %eax
	jg	1f
	movq	$0, chk_fn(%rip)
	movq	stderr(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	jmp	.Ldie_exit
1:
	/* #536: name the function being checked / evaluated */
	movq	chk_fn(%rip), %rax
	testq	%rax, %rax
	jne	.Ldie_ctx
	call	run_marks
	movslq	call_depth(%rip), %rcx
	testq	%rcx, %rcx
	jle	.Ldie_nl
	cmpq	$4095, %rcx
	ja	.Ldie_nl
	movq	%rcx, %rdi
	call	run_fn_at
	testq	%rax, %rax
	je	.Ldie_nl
.Ldie_ctx:
	movq	stderr(%rip), %rdi
	leaq	.LCdie_in(%rip), %rsi
	movq	0(%rax), %rdx
	movq	8(%rax), %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
.Ldie_nl:
	call	dbg_die_ctx
	cmpq	$0, chk_fn(%rip)		/* #579: who has to declare the effect, up to main */
	je	1f
	movq	%rbx, %rdi
	leaq	.LCdie_need(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	1f
	call	rk_calls_show
1:	movq	stderr(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
.Ldie_exit:
	cmpl	$0, mist_on(%rip)
	jne	mist_back
	cmpq	$0, dbg_catch(%rip)		/* lyn debug asked for it: it goes on, in dbg_back (debug.S). die never comes back to who called it */
	je	1f
	call	*dbg_backp(%rip)
1:	movl	$1, %edi
	call	exit@PLT
.Ldie_many:
	leaq	mist_buf(%rip), %rdi
	movl	$16384, %esi
	movq	%rbx, %rdx
	movq	%rsp, %rcx
	call	vsnprintf@PLT
	call	mist_new
	testl	%eax, %eax
	je	mist_back
	movq	stderr(%rip), %rsi
	leaq	.LC9(%rip), %rdi
	call	fputs@PLT
	movq	stderr(%rip), %rsi
	leaq	mist_buf(%rip), %rdi
	call	fputs@PLT
	jmp	.Ldie_where
	.size	die, .-die
	.section	.rodata.str1.1
.LC10:
	.string	"rb"
.LCdie_in:
	.string	" (in fn %s.%s)"
.LCdie_need:
	.string	" needs / "
.LC11:
	.string	"open %s"
	.text
	.p2align 4
	.globl	fopen_text
	.type	fopen_text, @function
fopen_text:				/* fopen, but a folder is a miss: its size is not one */
	pushq	%rbx
	call	fopen@PLT
	movq	%rax, %rbx
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	call	fgetc@PLT
	movl	%eax, %edi			/* back it goes: a pipe cannot be read again from its start */
	testl	%eax, %eax
	js	2f
	movq	%rbx, %rsi
	call	ungetc@PLT
	jmp	1f
2:	movq	%rbx, %rdi
	call	ferror@PLT
	testl	%eax, %eax
	je	1f
	movq	%rbx, %rdi
	call	fclose@PLT
	xorl	%ebx, %ebx
1:	movq	%rbx, %rax
	popq	%rbx
	ret
	.size	fopen_text, .-fopen_text

	.globl	fread_raw, fopen_text
	.type	fread_raw, @function
fread_raw:				/* FILE* > rax its text, of fe_malloc, with a zero after it, rdx how long: to the end, for /proc and pipes say no size */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, %r12
	testq	%rax, %rax
	jg	1f
	movl	$65536, %r12d
1:	addq	$1, %r12			/* one more, to see the end without growing */
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	clearerr@PLT
	movq	%r12, %rdi
	call	fe_malloc
	movq	%rax, %rbp
	xorl	%r13d, %r13d			/* r13 = bytes so far */
2:	testq	%rbp, %rbp
	je	4f
	leaq	0(%rbp,%r13), %rdi
	movl	$1, %esi
	movq	%r12, %rdx
	subq	%r13, %rdx
	movq	%rbx, %rcx
	call	fread@PLT
	addq	%rax, %r13
	testq	%rax, %rax
	je	3f
	cmpq	%r12, %r13
	jb	2b
	addq	%r12, %r12
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	fe_realloc
	movq	%rax, %rbp
	jmp	2b
3:	movb	$0, 0(%rbp,%r13)
	movq	%rbp, %rax
	movq	%r13, %rdx
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
4:	leaq	.LC_nomem(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	fread_raw, .-fread_raw

	.type	fread_all, @function
fread_all:				/* the same, in the arena */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	call	fread_raw
	movq	%rax, %rbx
	movq	%rdx, %rbp
	leaq	1(%rdx), %rdi
	call	aalloc
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%rbx, %rsi
	leaq	1(%rbp), %rdx
	call	memcpy@PLT
	movq	%rbx, %rdi
	call	fe_free
	movq	%r12, %rax
	movq	%rbp, %rdx			/* how many bytes, as a text ends at a 0 */
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.LC_nomem: .string "read_file: no memory for the file"
	.size	fread_all, .-fread_all
	.type	read_file, @function
read_file:				/* rdi the path of a program > its text, of fe_malloc. A folder is none, and a pipe is read to its end */
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbp
	leaq	.LC10(%rip), %rsi
	call	fopen_text
	testq	%rax, %rax
	je	.L140
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	fread_raw
	movq	%rax, %rbp
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%rbp, %rax
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
.L140:
	movq	%rbp, %rsi
	leaq	.LC11(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	read_file, .-read_file
	.globl	read_stdin
	.type	read_stdin, @function
read_stdin:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	read_stdin_body
	ret
read_stdin_body:
	pushq	%rbx
	pushq	%r12
	xorl	%r12d, %r12d
	movl	$4096, %edi
	call	fe_malloc
	movq	%rax, %rbx
	testq	%rbx, %rbx
	je	.Lrsbad
.Lrsloop:
	movq	stdin(%rip), %rcx
	leaq	(%rbx,%r12), %rdi
	movl	$4095, %edx
	movl	$1, %esi
	call	fread@PLT
	addq	%rax, %r12
	testq	%rax, %rax
	je	.Lrsdone
	movq	%rbx, %rdi
	leaq	8192(%r12), %rsi
	call	fe_realloc
	testq	%rax, %rax
	je	.Lrsbad
	movq	%rax, %rbx
	jmp	.Lrsloop
.Lrsdone:
	movb	$0, (%rbx,%r12)
	movq	%rbx, %rax
	popq	%r12
	popq	%rbx
	ret
.Lrsbad:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	read_stdin, .-read_stdin
	.section	.rodata.str1.1
.LC12:
	.string	"open"
.LC14:
	.string	"%lld\n"
	.section	.rodata.str1.1
.LC16:
	.string	"check: bin Int"
.LClen:
	.string	"len"
.LCprof:
	.string	"prof"
.Lprof_only:
	.string	"--only"
.LCcover:
	.string	"--cover-run"
.LCcode:
	.string	"code"
.LCdebug:
	.string	"debug"
.LCsafe_own:
	.string	"--safe-own"
.LCret:
	.string	"ret"
.LC17:
	.string	"print"
.LC18:
	.string	"wire_out"
.LC19:
	.string	"wire_inbox_put"
	.section	.rodata.str1.8
	.align 8
.LC20:
	.string	"E311: print/wire_out/wire_inbox needs / io"
	.section	.rodata.str1.1
.LC21:
	.string	"read_file"
.LC22:
	.string	"write_file"
.LC23:
	.string	"read_file_soft"
.LC24:
	.string	"E311: fs op needs / fs"
.LC25:
	.string	"http_get"
.LC26:
	.string	"E311: http_get needs / net"
.LCxc_gs: .string "graft_set"
.LCxc_as: .string "adrenaline_set"
.LCxc_fa: .string "forget_after"
.LCe301: .string "E301: xc mutator needs / xc"
.LCxc_eff: .string "xc"
.LCtui_eff: .string "tui"
.LC27:
	.string	"str_concat"
.LC28:
	.string	"env_get"
.LC29:
	.string	"intent_k"
.LC30:
	.string	"wire_inbox_last"
.LC31:
	.string	"taint"
.LCta:
	.string	"Tn|%lld"
.LC32:
	.string	"verify_gate"
.LC33:
	.string	"epi_tag"
.LC34:
	.string	"epi_unwrap"
.LC35:
	.string	"str_len"
.LC36:
	.string	"abs"
.LC37:
	.string	"list_sum"
.LC38:
	.string	"h_offer"
.LC39:
	.string	"h_claim"
.LC40:
	.string	"handshake_offer"
.LC41:
	.string	"handshake_claim"
.LC42:
	.string	"h_clear"
.LC43:
	.string	"handshake_clear"
.LC44:
	.string	"list_rev"
.LC45:
	.string	"is_tainted"
.LCdbg:
	.string	"dbg"
.LCdbgio:
	.string	"E311: dbg needs / io"
	.text
	.p2align 4
	.type	ty_find, @function
	.pushsection .bss.zz,"aw",@nobits
	.balign	4
chk_hs:	.skip	4*128				/* the hash of each name of chk_nm */
	.popsection
ty_find:
	call	ty_at
	js	9f
	leaq	chk_ty(%rip), %rdx
	movl	(%rdx,%rax,4), %eax
9:	ret
/* the last variable that is called rdi > eax its number, -1 (and SF) there is none. Keeps rdi */
ty_at:
	pushq	%rbx
	pushq	%r12
	pushq	%rdi
	call	rk_hash
	movl	%eax, %r12d
	movslq	chk_n(%rip), %rbx
1:	leaq	chk_hs(%rip), %rcx
2:	decq	%rbx
	js	8f
	cmpl	%r12d, (%rcx,%rbx,4)
	jne	2b
	leaq	chk_nm(%rip), %rdx
	movq	(%rdx,%rbx,8), %rsi
	testq	%rsi, %rsi
	je	1b
	movq	(%rsp), %rdi
	call	qcmp
	testl	%eax, %eax
	jne	1b
8:	popq	%rdi
	movl	%ebx, %eax
	popq	%r12
	popq	%rbx
	testl	%eax, %eax
	ret
	.size	ty_find, .-ty_find

	.globl	ty_push
	.type	ty_push, @function
ty_push:
	movl	chk_n(%rip), %eax
	cmpl	$127, %eax
	jg	.Ltyfull
	testq	%rdi, %rdi
	je	.Ltyfull
	movslq	%eax, %rdx
	leaq	chk_nm(%rip), %rcx
	movq	%rdi, (%rcx,%rdx,8)
	leaq	chk_ty(%rip), %rcx
	movl	%esi, (%rcx,%rdx,4)
	incl	chk_n(%rip)
	pushq	%rdx
	call	rk_hash
	popq	%rdx
	leaq	chk_hs(%rip), %rcx
	movl	%eax, (%rcx,%rdx,4)
.Ltyfull:
	ret
	.size	ty_push, .-ty_push

	.type	ty_set, @function
ty_set:
	pushq	%rsi
	call	ty_at
	popq	%rsi
	js	ty_push
	leaq	chk_ty(%rip), %rdx
	movl	%esi, (%rdx,%rax,4)
	ret
	.size	ty_set, .-ty_set

	.type	ty_ok, @function
ty_ok:
	movl	%edi, ty_got(%rip)
	movl	%esi, ty_want(%rip)
	cmpl	%esi, %edi
	je	.Ltyyes
	cmpl	$6, %edi
	je	.Ltyyes
	cmpl	$6, %esi
	je	.Ltyyes
	xorl	%eax, %eax
	ret
.Ltyyes:
	movl	$1, %eax
	ret
	.size	ty_ok, .-ty_ok

	.type	ty_bind_fn, @function
ty_bind_fn:
	pushq	%rbx
	pushq	%rbp
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	32(%rbx), %ebp
	xorl	%ecx, %ecx
.Ltybf:
	cmpl	%ebp, %ecx
	jge	.Ltybd
	movq	24(%rbx), %rax
	movslq	%ecx, %rdx
	salq	$4, %rdx
	addq	%rdx, %rax
	movq	(%rax), %rdi
	movl	8(%rax), %esi
	movl	%ecx, (%rsp)
	call	ty_push
	movl	(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Ltybf
.Ltybd:
	addq	$8, %rsp
	popq	%rbp
	popq	%rbx
	ret
	.size	ty_bind_fn, .-ty_bind_fn

	.type	check_user_args, @function
check_user_args:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	40(%rbx), %r13d
	cmpl	%r13d, 32(%r12)
	jne	.Ltydie_n
	xorl	%r14d, %r14d
.Ltyarg:
	cmpl	%r13d, %r14d
	jge	.Ltyargd
	movq	32(%rbx), %rax
	movslq	%r14d, %rdx
	movq	(%rax,%rdx,8), %rax
	testq	%rax, %rax
	je	.Ltydie
	movl	4(%rax), %edi
	movq	24(%r12), %rax
	movslq	%r14d, %rdx
	salq	$4, %rdx
	movl	8(%rax,%rdx), %esi
	call	ty_ok
	testl	%eax, %eax
	je	.Ltydie
	addl	$1, %r14d
	jmp	.Ltyarg
.Ltyargd:
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ltydie:
	call	ty_die
.Ltydie_n:
	movq	%r12, %rdi
	movq	%rbx, %rsi
	call	ty_die_arity
	.size	check_user_args, .-check_user_args

	.type	rec_field_ty, @function
rec_field_ty:					/* rdi=field name → eax type, 6 = unknown */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	xorl	%ebx, %ebx
	movl	$-1, %ebp
1:	cmpl	nrecs(%rip), %ebx
	jge	5f
	movslq	%ebx, %r13
	salq	$5, %r13
	addq	recs(%rip), %r13		/* name, fields, types, count */
	xorl	%r14d, %r14d
2:	cmpl	24(%r13), %r14d
	jge	4f
	movq	8(%r13), %rax
	movq	(%rax,%r14,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	3f
	movq	16(%r13), %rax
	movl	(%rax,%r14,4), %eax
	cmpl	$-1, %ebp
	je	6f
	cmpl	%eax, %ebp
	je	3f
	movl	$6, %ebp
	jmp	5f
6:	movl	%eax, %ebp
3:	incl	%r14d
	jmp	2b
4:	incl	%ebx
	jmp	1b
5:	movl	$6, %eax
	cmpl	$-1, %ebp
	cmovne	%ebp, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	rec_field_ty, .-rec_field_ty

/* may the name rdi be one of those that check_expr knows? > CF. Keeps rdi */
	.type	ck_named, @function
ck_named:
	cmpl	$0, ck_bits_on(%rip)
	je	2f
1:	call	rk_hash
	andl	$2047, %eax
	leaq	ck_bits(%rip), %rcx
	btl	%eax, (%rcx)
	ret
2:	movl	$1, ck_bits_on(%rip)
	pushq	%rdi
	pushq	%rbx
	leaq	ck_names(%rip), %rbx
3:	movslq	(%rbx), %rdi
	testq	%rdi, %rdi
	je	4f
	leaq	ck_names(%rip), %rax
	addq	%rax, %rdi
	addq	$4, %rbx
	call	rk_hash
	andl	$2047, %eax
	leaq	ck_bits(%rip), %rcx
	btsl	%eax, (%rcx)
	jmp	3b
4:	popq	%rbx
	popq	%rdi
	jmp	1b
	.section .rodata
	.balign	4
ck_names:
	.long	.LC17-ck_names, .LC18-ck_names, .LC19-ck_names, .LC21-ck_names, .LC22-ck_names, .LC23-ck_names, .LC25-ck_names, .LCxc_gs-ck_names, .LCxc_as-ck_names, .LCxc_fa-ck_names, .LC27-ck_names, .LC28-ck_names, .LC29-ck_names, .LC30-ck_names, .LC31-ck_names, .LC32-ck_names, .LC33-ck_names, .LC34-ck_names, .LC35-ck_names, .LC36-ck_names, .LC37-ck_names, .LC38-ck_names, .LC39-ck_names, .LC40-ck_names, .LC41-ck_names, .LC42-ck_names, .LC43-ck_names, .LC44-ck_names, .LC45-ck_names, .LCdbg-ck_names, 0
	.text
	.local	ck_bits, ck_bits_on
	.comm	ck_bits, 256, 8
	.comm	ck_bits_on, 4, 4

	.type	check_expr, @function
	.globl	check_expr
check_expr:
	movl	(%rdi), %ecx
	cmpl	$3, %ecx
	jne	1f
	leaq	n_asf(%rip), %rax		/* the checker put it itself: rk_later_f */
	cmpq	%rax, 24(%rdi)
	jne	1f
	pushq	%rdi
	movq	32(%rdi), %rax
	movq	(%rax), %rdi
	call	check_expr
	popq	%rdi
	movl	4(%rdi), %eax
	ret
1:
	cmpl	$8, %ecx
	ja	.L336
	leaq	.L214(%rip), %rdx
	movl	%ecx, %eax
	subq	$40, %rsp
	movslq	(%rdx,%rax,4), %rax
	movq	%rbx, 16(%rsp)
	movq	%rdi, %rbx
	movq	%rbp, 24(%rsp)
	movq	%rsi, %rbp
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L214:
	.long	.L222-.L214
	.long	.L221-.L214
	.long	.L220-.L214
	.long	.L219-.L214
	.long	.L218-.L214
	.long	.L217-.L214
	.long	.L216-.L214
	.long	.L215-.L214
	.long	.L341-.L214
	.text
	.p2align 4,,10
	.p2align 3
.L217:
	movq	48(%rdi), %rdi
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	call	check_expr
.L341:
	movl	$3, 4(%rbx)
	movl	$3, %ecx
.L211:
	movq	16(%rsp), %rbx
	movq	24(%rsp), %rbp
	movl	%ecx, %eax
	addq	$40, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L215:
	movl	80(%rdi), %edi
	xorl	%edx, %edx
	testl	%edi, %edi
	jle	.L224
.L223:
	movq	72(%rbx), %rax
	movq	%rbp, %rsi
	movq	%rdx, (%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	(%rsp), %rdx
	addq	$1, %rdx
	cmpl	%edx, 80(%rbx)
	jg	.L223
.L224:
	movl	$5, 4(%rbx)
	movl	$5, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L222:
	movl	$1, 4(%rdi)
	movl	$1, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L219:
	movl	40(%rdi), %esi
	movq	%r14, 32(%rsp)
	xorl	%edx, %edx
	testl	%esi, %esi
	jle	.L226
.L225:
	movq	32(%rbx), %rax
	movq	%rbp, %rsi
	movl	%ecx, 12(%rsp)
	movq	%rdx, (%rsp)
	movq	(%rax,%rdx,8), %rdi
	call	check_expr
	movq	(%rsp), %rdx
	movl	12(%rsp), %ecx
	addq	$1, %rdx
	cmpl	%edx, 40(%rbx)
	jg	.L225
.L226:
	movl	%ecx, 12(%rsp)
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	call_check			/* text.S: is there such a function, with so many arguments, and may we call it */
	movq	24(%rbx), %rdi			/* a closure in a variable goes before any function, also of a module that nobody asked for */
	call	ty_find
	cmpl	$-1, %eax
	jne	.L249u
	movq	24(%rbx), %rdi			/* one of this module goes before the ones of the language */
	call	own_fn
	testq	%rax, %rax
	jne	.Lchk_own
	movq	24(%rbx), %rdi
	movq	%rbp, %rsi
	call	rk_ffi
	movl	12(%rsp), %ecx
	movq	24(%rbx), %rax
	leaq	.LC17(%rip), %rsi
	movl	%ecx, (%rsp)
	movq	%rax, %rdi
	movq	%rax, %r14
	call	ck_named			/* nearly always it is none of these */
	jnc	.Lchk_other
	leaq	.LC17(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Ldbgq
	testq	%rbp, %rbp
	je	.L235
	cmpb	$0, 40(%rbp)
	je	.L236
.L235:
	xorl	%ecx, %ecx
	jmp	.L343
.Ldbgq:
	leaq	.LCdbg(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L234
	testq	%rbp, %rbp
	je	.Ldbgok
	cmpb	$0, 40(%rbp)
	jne	.Ldbgok
	leaq	.LCdbgio(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Ldbgok:
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	movl	4(%rax), %ecx
	movl	%ecx, 4(%rbx)
	movq	32(%rsp), %r14
	jmp	.L211
.L343:
	movl	%ecx, 4(%rbx)
	movq	32(%rsp), %r14
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L218:
	movq	48(%rdi), %rdi
	movq	%r14, 32(%rsp)
	call	check_expr
	movq	56(%rbx), %rdi
	movq	%rbp, %rsi
	movl	%eax, %r14d
	call	check_expr
	cmpl	$1, %r14d
	je	.L252
	cmpl	$4, %r14d
	je	.L252
	cmpl	$6, %r14d
	jne	.L231
.L252:
	cmpl	$1, %eax
	je	.L233b
	cmpl	$4, %eax
	je	.L233b
	cmpl	$6, %eax
	jne	.L231
.L233b:
	cmpl	$1, %r14d
	jne	.L233f
	cmpl	$4, %eax
	jne	.L233f
	cmpb	$1, 65(%rbx)			/* -x of a Float (surf_primary_extra): the 0 is one too */
	jne	.L231
	movq	48(%rbx), %rdx
	movl	$9, (%rdx)
	movl	$4, 4(%rdx)
	movabsq	$-9223372036854775808, %rcx
	movq	%rcx, 8(%rdx)
	movl	$4, %r14d
.L233f:
	cmpl	$4, %r14d
	jne	.L233
	cmpl	$1, %eax
	je	.L231
	jmp	.L233
.L231:
	leal	(%r14,%rax), %ecx		/* an I (1) and an F (4): as rk_mix of fe_surface.S says it */
	cmpl	$5, %ecx
	jne	1f
	cmpl	$1, %eax
	je	2f
	cmpl	$4, %eax
	jne	1f
2:	movzbl	64(%rbx), %esi
	leaq	rk_apart(%rip), %rdi
	xorl	%eax, %eax
	call	die
1:	leaq	.LC16(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L216:
	movl	$0, 4(%rdi)
	xorl	%ecx, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L221:
	movl	$2, 4(%rdi)
.L228:
	movl	$2, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L220:
	movq	16(%rbx), %rdi
	call	ty_find
	cmpl	$-1, %eax
	jne	.L220g
	movq	16(%rbx), %rdi			/* g:=ffi_call is the same */
	movq	%rbp, %rsi
	call	rk_ffi
	movl	$6, %eax
.L220g:
	movl	%eax, 4(%rbx)
	movl	%eax, %ecx
	jmp	.L211
.L212:
	movl	$6, %ecx
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L233:
	movl	$1, %ecx
	cmpl	$4, %r14d
	je	.L233r
	cmpl	$4, %eax
	je	.L233r
	cmpl	$6, %r14d			/* nobody knows what one is, nor what they give: x*x of a L[F], and x/2 */
	je	1f
	cmpl	$6, %eax
	jne	.L233s
1:	movl	$6, %ecx
	jmp	.L233s
.L233r:
	movl	$4, %ecx
.L233s:
	movl	%ecx, 4(%rbx)
	cmpl	$1, %ecx
	jne	1f
	movq	%rbx, %rdi
	call	chk_count
	movl	4(%rbx), %ecx
1:	movq	32(%rsp), %r14
	jmp	.L211
	.p2align 4,,10
	.p2align 3
.L234:
	leaq	.LC18(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L342
	leaq	.LC19(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L342
	leaq	.LC21(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC22(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC23(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L242
	leaq	.LC25(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lchk_xc
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 42(%rbp)
	je	.L344
	.p2align 4
	.p2align 3
.L244:
	movl	$2, 4(%rbx)
	movq	32(%rsp), %r14
	jmp	.L228
	.p2align 4,,10
	.p2align 3
.L342:
	testq	%rbp, %rbp
	je	.L239
	cmpb	$0, 40(%rbp)
	je	.L236
.L239:
	movl	$2, %ecx
	jmp	.L343
	.p2align 4,,10
	.p2align 3
.L242:
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 41(%rbp)
	jne	.L244
	leaq	.LC24(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lchk_xc:
	leaq	.LCxc_gs(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lchk_xc_need
	leaq	.LCxc_as(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lchk_xc_need
	leaq	.LCxc_fa(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L245
.Lchk_xc_need:
	testq	%rbp, %rbp
	je	.L244
	cmpb	$0, 43(%rbp)
	jne	.L244
	leaq	.LCe301(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L245:
	leaq	.LC27(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC28(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC29(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC30(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC31(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L249u
	leaq	.LC32(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC33(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC34(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L249u
	leaq	.LC35(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC36(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC37(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L233
	leaq	.LC38(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC39(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC40(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC41(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L244
	leaq	.LC42(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L246
	leaq	.LC43(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L246
	leaq	.LC44(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L340
	leaq	.LC45(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	movl	(%rsp), %ecx
	testl	%eax, %eax
	je	.L345
.Lchk_other:
	movq	%r14, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L249
	movq	24(%rbx), %rdi
	call	find_fn
.Lchk_own:
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	check_user_args
	movq	(%rsp), %rax
	movl	36(%rax), %ecx
	jmp	.L343
.L344:
	leaq	.LC26(%rip), %rdi
	call	die
.L249:
	movq	%r14, %rdi
	movq	%rbp, %rsi
	call	kit_check_call
	testl	%eax, %eax
	jne	.L249k
	leaq	.LClen(%rip), %rsi
	movq	%r14, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L249u
	movl	$1, %eax
.L249k:
	movl	%eax, 4(%rbx)
	movl	%eax, %ecx
	movq	32(%rsp), %r14
	jmp	.L211
.L249u:
	movl	$6, 4(%rbx)
	movq	32(%rsp), %r14
	jmp	.L212
.L345:
	movl	$3, 4(%rbx)
	movq	32(%rsp), %r14
	jmp	.L211
.L340:
	movq	32(%rsp), %r14
	jmp	.L224
.L246:
	xorl	%eax, %eax
	movq	32(%rsp), %r14
	xorl	%ecx, %ecx
	movl	%eax, 4(%rbx)
	jmp	.L211
.L236:
	leaq	.LC20(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L336:
	cmpl	$9, %ecx
	jne	.L336u
	movl	$4, 4(%rdi)
	movl	$4, %eax
	ret
.L336u:
	cmpl	$11, %ecx
	jne	.L336x
	pushq	%rdi
	movq	48(%rdi), %rdi			/* f(x).name */
	call	check_expr
	movq	(%rsp), %rdi
	movq	16(%rdi), %rdi
	call	rec_field_ty
	popq	%rdi
	movl	%eax, 4(%rdi)
	ret
.L336x:
	cmpl	$13, %ecx			/* f(x)(y) */
	je	3f
	cmpl	$10, %ecx			/* P{n:f(x)} */
	jne	5f
3:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	cmpl	$13, %ecx
	jne	31f
	movq	48(%rbx), %rdi
	call	check_expr
31:	xorl	%r12d, %r12d
4:	cmpl	40(%rbx), %r12d
	jge	41f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movq	%rbp, %rsi
	call	check_expr
	incl	%r12d
	jmp	4b
41:	movl	$6, 4(%rbx)
	movl	$6, %eax
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
5:
	cmpl	$15, %ecx			/* f()?  or_else(f(),g()) */
	jne	1f
	pushq	%rdi
	pushq	%rsi
	pushq	56(%rdi)
	movq	48(%rdi), %rdi
	call	check_expr
	popq	%rdi
	movq	(%rsp), %rsi
	testq	%rdi, %rdi
	je	2f
	pushq	%rdi
	call	check_expr
	popq	%rdi
2:	popq	%rsi
	popq	%rdi
1:	movl	$6, 4(%rdi)
	movl	$6, %eax
	ret
	.size	check_expr, .-check_expr

/* rdi an expression > rax its I, when every part is a constant that fits. CF when it is not one */
	.type	chk_i, @function
chk_i:
	cmpl	$0, (%rdi)
	jne	1f
	movq	8(%rdi), %rax
	clc
	ret
1:	cmpl	$4, (%rdi)
	jne	8f
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	movq	48(%rbx), %rdi
	call	chk_i
	jc	7f
	movq	%rax, %r12
	movq	56(%rbx), %rdi
	call	chk_i
	jc	7f
	movzbl	64(%rbx), %ecx
	cmpb	$'+', %cl
	jne	2f
	addq	%rax, %r12
	jo	6f
	jmp	5f
2:	cmpb	$'-', %cl
	jne	3f
	subq	%rax, %r12
	jo	6f
	jmp	5f
3:	cmpb	$'*', %cl
	jne	4f
	imulq	%rax, %r12
	jo	6f
	jmp	5f
4:	cmpb	$'/', %cl
	jne	7f
	testq	%rax, %rax
	je	9f
	cmpq	$-1, %rax
	jne	41f
	movabsq	$-9223372036854775808, %rcx
	cmpq	%rcx, %r12
	je	6f
41:	movq	%rax, %rcx
	movq	%r12, %rax
	cqto
	idivq	%rcx
	movq	%rax, %r12
	jmp	5f
5:	movq	%r12, %rax
	popq	%r12
	popq	%rbx
	clc
	ret
6:	popq	%r12
	popq	%rbx
	leaq	chk_ovf(%rip), %rdi
	xorl	%eax, %eax
	call	die
9:	popq	%r12
	popq	%rbx
	leaq	chk_div0(%rip), %rdi
	xorl	%eax, %eax
	call	die
7:	popq	%r12
	popq	%rbx
8:	stc
	ret
	.size	chk_i, .-chk_i

/* rbx a count of I: when it is only constants, it is done now. One that does not fit stops here (#1014) */
	.type	chk_count, @function
chk_count:
	pushq	%rbx
	movq	%rbx, %rdi
	call	chk_i
	jc	1f
	movl	$0, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$1, 4(%rbx)
1:	popq	%rbx
	ret
	.size	chk_count, .-chk_count
	.section	.rodata
chk_ovf: .string	"E513: integer overflow"
chk_div0: .string	"E514: division by zero"
	.text
	.p2align 4
/* the statement rbx of the function r12, without the blocks in it. ck_was: how many variables there were before that of its loop */
	.local	ck_was
	.comm	ck_was, 4, 4
	.type	ck_head, @function
ck_head:
	subq	$8, %rsp
	movl	4(%rbx), %eax
	movl	%eax, chk_loc(%rip)
	cmpl	$8, (%rbx)
	jb	1f
	cmpl	$0, chk_loops(%rip)
	je	.Lck_noloop
1:	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L348
	movq	%r12, %rsi
	call	check_expr
.L348:
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	.Ltybind
	cmpl	$2, %eax
	je	.Ltybind
	cmpl	$3, %eax
	jne	.L348b
	testq	%r12, %r12
	je	.L348b
	movq	16(%rbx), %rax
	testq	%rax, %rax
	je	.L348b
	movl	4(%rax), %edi
	movl	36(%r12), %esi
	call	ty_ok
	testl	%eax, %eax
	jne	.L348b
	call	ty_die
.Ltybind:
	movq	8(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L348b
	movq	16(%rbx), %rax
	movl	$6, %esi
	testq	%rax, %rax
	je	.Ltybp
	movl	4(%rax), %esi
.Ltybp:
	call	ty_set
.L348b:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L349
	movq	%r12, %rsi
	call	check_expr
.L349:
	movl	chk_n(%rip), %eax
	movl	%eax, ck_was(%rip)
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	.Lckh_9
	movq	%r12, %rsi
	call	check_expr
	/* loop variable: Int over range(), element type over a list literal */
	movq	112(%rbx), %rax
	testq	%rax, %rax
	je	.Lckh_9
	movq	120(%rbx), %rax
	movl	$6, %esi
	cmpl	$7, (%rax)
	je	.Lforty_list
	cmpl	$3, (%rax)
	jne	.Lforty_go
	movq	24(%rax), %rdi
	leaq	.LCrange(%rip), %rsi
	call	qcmp
	movl	$6, %esi
	testl	%eax, %eax
	jne	.Lforty_go
	movl	$1, %esi
	jmp	.Lforty_go
.Lforty_list:
	cmpl	$0, 80(%rax)
	jle	.Lforty_go
	movl	80(%rax), %ecx
	movq	72(%rax), %rax
	movq	(%rax), %rdx
	movl	4(%rdx), %esi
.Lforty_all:
	decl	%ecx
	js	.Lforty_go
	movslq	%ecx, %rdx
	movq	(%rax,%rdx,8), %rdx
	cmpl	4(%rdx), %esi
	je	.Lforty_all
	movl	$6, %esi			/* mixed */
.Lforty_go:
	movq	112(%rbx), %rdi
	call	ty_push
.Lckh_9:
	addq	$8, %rsp
	ret
/* it has a mistake: nobody knows what its variables have */
ck_unknown:
	subq	$8, %rsp
	movl	(%rbx), %eax
	decl	%eax
	cmpl	$1, %eax
	ja	1f
	movq	8(%rbx), %rdi
	testq	%rdi, %rdi
	je	1f
	movl	$6, %esi
	call	ty_set
1:	movl	chk_n(%rip), %eax
	movl	%eax, ck_was(%rip)
	movq	112(%rbx), %rdi
	movl	$6, %esi
	call	ty_push
	addq	$8, %rsp
	ret
	.type	check_stmts, @function
check_stmts:
	testl	%esi, %esi
	jle	.L378
	pushq	%r13
	movl	%esi, %esi
	pushq	%r12
	salq	$7, %rsi
	movq	%rdx, %r12
	pushq	%rbp
	leaq	(%rdi,%rsi), %r13
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$24, %rsp
	movl	chk_n(%rip), %eax
	movl	%eax, 8(%rsp)
.L356:
	cmpl	$0, mist_on(%rip)
	jne	1f
	call	ck_head
	jmp	.L350
1:	movq	%rbx, %rdi
	call	mist_is
	testl	%eax, %eax
	jne	2f
	leaq	ck_head(%rip), %rdi
	call	mist_try
	testl	%eax, %eax
	je	.L350
	movq	%rbx, %rdi
	call	mist_bad
2:	call	ck_unknown
.L350:
	movl	ck_was(%rip), %eax
	movl	%eax, 12(%rsp)
	movq	32(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L351
	movl	40(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L351:
	movq	48(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L352
	movl	56(%rbx), %esi
	movq	%r12, %rdx
	call	check_stmts
.L352:
	movq	64(%rbx), %rdi
	testq	%rdi, %rdi
	je	.L353
	movl	72(%rbx), %esi
	movq	%r12, %rdx
	incl	chk_loops(%rip)
	call	check_stmts
	decl	chk_loops(%rip)
.L353:
	movl	12(%rsp), %eax
	movl	%eax, chk_n(%rip)
	movl	104(%rbx), %eax
	testl	%eax, %eax
	jle	.L354
	xorl	%ebp, %ebp
.L355:
	movq	96(%rbx), %rax
	movq	%r12, %rdx
	movl	(%rax,%rbp,4), %esi
	movq	88(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	addq	$1, %rbp
	call	check_stmts
	cmpl	%ebp, 104(%rbx)
	jg	.L355
.L354:
	subq	$-128, %rbx
	cmpq	%r13, %rbx
	jne	.L356
	movl	8(%rsp), %eax
	movl	%eax, chk_n(%rip)
	addq	$24, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.p2align 4,,10
	.p2align 3
.L378:
	ret
	.size	check_stmts, .-check_stmts
	.p2align 4
	.globl	match_id
	.type	match_id, @function
match_id:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	toks(%rip), %rax
	cmpl	$1, (%rax)
	je	.L382
.L389:
	xorl	%eax, %eax
	ret
	.p2align 4,,10
	.p2align 3
.L382:
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	.L389
	subq	$24, %rsp
	movq	%rdi, %rsi
	movq	%rax, %rdi
	movl	%edx, 12(%rsp)
	call	qcmp
	testl	%eax, %eax
	je	.L392
	xorl	%eax, %eax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L392:
	movl	12(%rsp), %edx
	movl	$1, %eax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	addq	$24, %rsp
	ret
	.size	match_id, .-match_id
	.section	.rodata.str1.1
.LC85:
	.string	"main"
.LC86:
	.string	"no main"
	.section	.rodata.str1.1
	.string	".Litoa:\n  .string \"%lld\"\n.Lftoa:\n  .string \"%g\"\n  .bss\n.Ltoa:\n  .skip 32\n  .text\n  .globl lyn_print\nlyn_print:\n  jmp puts@PLT\n  .globl lyn_box_str\nlyn_box_str:\n  movq %rdi, %rax\n  ret\n  .globl lyn_aot_str_concat\nlyn_aot_str_concat:\n  pushq %rbx\n  pushq %r12\n  pushq %r13\n  movq %rdi, %rbx\n  movq %rsi, %r12\n  call strlen@PLT\n  movq %rax, %r13\n  movq %r12, %rdi\n  call strlen@PLT\n  leaq 1(%rax,%r13), %rdi\n  call lyn_aot_malloc@PLT\n  testq %rax, %rax\n  jz 1f\n  movq %rax, %r13\n  movq %rax, %rdi\n  movq %rbx, %rsi\n  call strcpy@PLT\n  movq %r13, %rdi\n  movq %r12, %rsi\n  call strcat@PLT\n  movq %r13, %rax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n1:\n  xorl %eax, %eax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n  .globl lyn_aot_str_slice\nlyn_aot_str_slice:\n  pushq %rbx\n  pushq %r12\n  pushq %r13\n  movq %rdi, %rbx\n  movq %rsi, %r12\n  movq %rdx, %r13\n  call strlen@PLT\n  xorl %ecx, %ecx\n  testq %r12, %r12\n  cmovs %rcx, %r12\n  cmpq %rax, %r12\n  cmovg %rax, %r12\n  testq %r13, %r13\n  cmovs %rcx, %r13\n  cmpq %rax, %r13\n  cmovg %rax, %r13\n  cmpq %r12, %r13\n  cmovl %r12, %r13\n  subq %r12, %r13\n  leaq 1(%r13), %rdi\n  call lyn_aot_malloc@PLT\n  testq %rax, %rax\n  jz 2f\n  movq %rax, %rdi\n  leaq (%rbx,%r12), %rsi\n  movq %r13, %rdx\n  call memcpy@PLT\n  movb $0, (%rax,%r13)\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n2:\n  xorl %eax, %eax\n  popq %r13\n  popq %r12\n  popq %rbx\n  ret\n"
	.section	.rodata.str1.1
.LC94:
	.string	"S"
	.section	.rodata.str1.8
	.align 8
.LC95:
	.string	"{\"li\":1,\"k\":\"%s\",\"c\":%s,\"r\":\"%s\",\"b\":\"%s\",\"f\":%s}"
	.text
	.p2align 4
	.type	mk_wire.constprop.0, @function
mk_wire.constprop.0:
	pushq	%r15
	movq	%rdi, %r15
	pushq	%r14
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	movq	%rcx, %r12
	pushq	%rbp
	movq	%rdx, %rbp
	pushq	%rbx
	subq	$24, %rsp
	call	strlen@PLT
	movq	%r13, %rdi
	movq	%rax, %rbx
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, %r14
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, 8(%rsp)
	call	strlen@PLT
	leaq	65(%rbx,%r14), %rsi
	movq	8(%rsp), %rbx
	addq	%rsi, %rbx
	addq	%rax, %rbx
	movq	%rbx, %rdi
	call	aalloc
	pushq	%r12
	movq	%r13, %r8
	movq	%r15, %rcx
	pushq	%rbp
	movq	%rax, %r14
	movq	%rbx, %rsi
	movq	%rax, %rdi
	leaq	.LC94(%rip), %r9
	leaq	.LC95(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$40, %rsp
	movq	%r14, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.size	mk_wire.constprop.0, .-mk_wire.constprop.0
	.p2align 4
	.type	em_i64, @function
em_i64:
	pushq	%r13
	movq	%rsi, %r13
	pushq	%r12
	pushq	%rbp
	xorl	%ebp, %ebp
	pushq	%rbx
	movq	%rdi, %rbx
	subq	$8, %rsp
	jmp	.L563
	.p2align 4,,10
	.p2align 3
.L568:
	addl	%eax, %eax
	movslq	%eax, %rsi
.L562:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L561:
	leal	1(%rdx), %eax
	addl	$8, %ebp
	movl	%eax, 8(%rbx)
	movb	%r12b, (%rdi,%rdx)
	cmpl	$64, %ebp
	je	.L567
.L563:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	%r13, %r12
	movl	%ebp, %ecx
	movq	(%rbx), %rdi
	sarq	%cl, %r12
	cmpl	%eax, %edx
	jl	.L561
	testl	%eax, %eax
	jne	.L568
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L562
	.p2align 4,,10
	.p2align 3
.L567:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.size	em_i64, .-em_i64
	.section	.rodata.str1.1
.LC96:
	.string	"."
.LC97:
	.string	"LYN_ROOT"
.LC98:
	.string	"HOME"
	.text
	.p2align 4
	.type	lyn_root0, @function
lyn_root0:
	subq	$24, %rsp
	leaq	.LC97(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L570
	cmpb	$0, (%rax)
	jne	.L569
.L570:
	leaq	.LC98(%rip), %rdi
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	call	getenv@PLT
	testq	%rax, %rax
	je	.L573
	leaq	.LC98(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	14(%rax), %rdi
.L572:
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbx
	call	stpcpy@PLT
	movabsq	$31095752997696611, %rdx
	movabsq	$8386658438904696879, %rcx
	movq	%rcx, (%rax)
	movq	%rdx, 6(%rax)
	subq	%rbx, %rax
	leaq	14(%rax), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	16(%rsp), %rbp
	movq	8(%rsp), %rbx
	movq	%rax, %rdi
	addq	$24, %rsp
	jmp	memcpy@PLT
	.p2align 4,,10
	.p2align 3
.L569:
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L573:
	movl	$15, %edi
	leaq	.LC96(%rip), %rbp
	jmp	.L572
	.size	lyn_root0, .-lyn_root0

/* lyn_root: $LYN_ROOT, else <checkout> when the binary lives in <checkout>/target/…,
 * else $HOME/Projects/lyn, else "." (#550) */
	.section	.rodata.str1.1
.LCroot_exe:
	.string	"/proc/self/exe"
.LCroot_lib:
	.string	"/lib/lyn/src/lyn.txt"
.LCroot_tgt:
	.string	"/target/"
	.text
	.p2align 4
	.type	lyn_root, @function
	.globl	lyn_root
lyn_root:
	subq	$8, %rsp
	leaq	.LC97(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.Lrt_exe
	cmpb	$0, (%rax)
	jne	.Lrt_ret
.Lrt_exe:
	leaq	.LCroot_exe(%rip), %rdi
	leaq	lyn_root_buf(%rip), %rsi
	movl	$4095, %edx
	call	readlink@PLT
	testq	%rax, %rax
	jle	.Lrt_home
	leaq	lyn_root_buf(%rip), %rdi
	movb	$0, (%rdi,%rax)
	leaq	.LCroot_tgt(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.Lrt_beside
	movb	$0, (%rax)
	leaq	lyn_root_buf(%rip), %rax
	cmpb	$0, (%rax)
	jne	.Lrt_ret
.Lrt_beside:				/* PREFIX/bin/lyn and PREFIX/lib/lyn, when that one is no link (`lyn install`) */
	leaq	lyn_root_buf(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Lrt_home
	movb	$0, (%rax)
	leaq	lyn_root_buf(%rip), %rdi
	movl	$'/', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.Lrt_home
	movq	%rax, (%rsp)
	leaq	.LCroot_lib(%rip), %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	leaq	lyn_root_buf(%rip), %rdi
	xorl	%esi, %esi
	call	access@PLT
	testl	%eax, %eax
	jne	.Lrt_home
	movq	(%rsp), %rax
	movb	$0, 8(%rax)
	leaq	lyn_root_buf(%rip), %rax
	jmp	.Lrt_ret
.Lrt_home:
	addq	$8, %rsp
	jmp	lyn_root0
.Lrt_ret:
	addq	$8, %rsp
	ret
	.size	lyn_root, .-lyn_root
	.bss
	.pushsection .bss.zz,"aw",@nobits
	.globl	lyn_root_buf
	.balign	8
lyn_root_buf:	.skip	4096	
	.popsection
	.section	.rodata.str1.1
.LC99:
	.string	"\001u"
.LC100:
	.string	"\001b"
	.text
	.p2align 4
/* #1019: the slot of the text rdi in the table rsi of mask rdx: the one that holds equal letters, or the free one for it > rax */
lit_slot:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	movq	%rsi, %r13
	movq	%rdx, %r14
	movl	$0x811c9dc5, %ebx
1:	movzbl	(%rdi), %eax
	testl	%eax, %eax
	je	2f
	xorl	%eax, %ebx
	imull	$16777619, %ebx, %ebx
	incq	%rdi
	jmp	1b
2:	andq	%r14, %rbx
	leaq	(%r13,%rbx,8), %r15
	movq	(%r15), %rsi
	testq	%rsi, %rsi
	je	3f
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	3f
	incq	%rbx
	jmp	2b
3:	movq	%r15, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a text literal in rsi+1 bytes of the arena > rax the one copy of those letters in this text. The table lives only while lex_all runs */
lit_one:
	cmpl	$0, gc_on(%rip)
	jne	8f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	leaq	8(%rsi), %r15
	andq	$-8, %r15			/* what aalloc took for it */
	movq	lit_n(%rip), %rax
	addq	%rax, %rax
	cmpq	lit_mask(%rip), %rax
	jb	5f
	movq	lit_mask(%rip), %r14
	leaq	1(%r14,%r14), %r14
	orq	$63, %r14
	leaq	1(%r14), %rdi
	movl	$8, %esi
	call	calloc@PLT
	testq	%rax, %rax
	je	.L106
	movq	%rax, %r13
	xorl	%ebx, %ebx
	movq	lit_tab(%rip), %rcx
	testq	%rcx, %rcx
	je	4f
3:	movq	lit_tab(%rip), %rcx
	movq	(%rcx,%rbx,8), %rdi
	testq	%rdi, %rdi
	je	31f
	pushq	%rdi
	pushq	%rdi
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	lit_slot
	popq	%rdi
	popq	%rdi
	movq	%rdi, (%rax)
31:	incq	%rbx
	cmpq	lit_mask(%rip), %rbx
	jbe	3b
	movq	lit_tab(%rip), %rdi
	call	free@PLT
4:	movq	%r13, lit_tab(%rip)
	movq	%r14, lit_mask(%rip)
5:	movq	%r12, %rdi
	movq	lit_tab(%rip), %rsi
	movq	lit_mask(%rip), %rdx
	call	lit_slot
	movq	(%rax), %rbx
	testq	%rbx, %rbx
	jne	6f
	movq	%r12, (%rax)
	incq	lit_n(%rip)
	movq	%r12, %rbx
	jmp	7f
6:	movq	%r12, %rdi			/* the second copy goes back to the arena, zeros as it was */
	subq	arena(%rip), %rdi
	movq	%rdi, arena_n(%rip)
	movq	%r12, %rdi
	movq	%r15, %rcx
	xorl	%eax, %eax
	cld
	rep stosb
7:	movq	%rbx, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movq	%rdi, %rax
	ret

lit_end:
	movq	lit_tab(%rip), %rdi
	xorl	%eax, %eax
	movq	%rax, lit_tab(%rip)
	movq	%rax, lit_mask(%rip)
	movq	%rax, lit_n(%rip)
	jmp	free@PLT

	.p2align 4
	.globl	lex_all, src, src_i, src_n, tok_cap, read_file	/* fmt.S */
	.type	lex_all, @function
lex_all:
	subq	$120, %rsp
	call	lit_end				/* left by a text that had a mistake */
	movl	$1, line_no(%rip)
	movq	%rbp, 80(%rsp)
	movq	src_i(%rip), %rbp
	movq	%r14, 104(%rsp)
	movq	src_n(%rip), %r14
	movl	$0, tok_n(%rip)
	cmpq	%r14, %rbp
	jnb	.L679
	movq	%r15, 112(%rsp)
	movq	src(%rip), %r15
	movq	%rbx, 72(%rsp)
	movq	%r12, 88(%rsp)
	movq	%r13, 96(%rsp)
	movl	$1, 12(%rsp)
	jmp	.L580
	.p2align 4,,10
	.p2align 3
.L738:
	movl	$8388627, %edx
	movsbl	%cl, %ebx
	btq	%rax, %rdx
	jnc	.L584
	movq	%r13, src_i(%rip)
	movq	%r13, %rbp
	cmpb	$10, %cl
	je	.L737
.L581:
	cmpq	%r14, %rbp
	jnb	.L728
.L580:
	leaq	(%r15,%rbp), %r12
	leaq	1(%rbp), %r13
	movzbl	(%r12), %ecx
	leal	-9(%rcx), %eax
	cmpb	$23, %al
	jbe	.L738
	movzbl	%cl, %ebx
	cmpb	$47, %cl
	jne	.L584
	cmpq	%r14, %r13
	jnb	.L584
	cmpb	$47, (%r15,%r13)
	je	.L739
.L584:
	movb	%cl, 16(%rsp)
	movq	%r13, src_i(%rip)
	leaq	lx_kinds(%rip), %r9
	movzbl	16(%rsp), %eax
	movzwl	(%r9,%rax,2), %edi
	movq	%rax, %rcx
	movl	%edi, %edx
	shrw	$10, %dx
	andl	$1, %edx
	cmpl	$95, %ebx
	sete	%al
	orb	%al, %dl
	jne	.L740
	testw	$2048, %di
	jne	.L741
	cmpl	$34, %ebx
	je	.L742
	cmpl	$58, %ebx
	je	.L743
	cmpl	$61, %ebx
	je	.L744
	cmpl	$33, %ebx
	je	.L745
	cmpl	$60, %ebx
	je	.L746
	cmpl	$62, %ebx
	je	.L747
	cmpl	$45, %ebx
	jne	.L649
	cmpq	%r14, %r13
	jnb	.L650
	cmpb	$62, (%r15,%r13)
	je	.L651
.L650:
	movl	$31, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L740:
	movl	12(%rsp), %r11d
	movq	%r13, %rax
	xorl	%ebx, %ebx
	xorl	%r10d, %r10d
	.p2align 4
	.p2align 3
.L591:
	cmpq	%r14, %rax
	jnb	.L748
.L594:
	movzbl	(%r15,%rax), %edi
	movq	%rdi, %rcx
	testb	$8, (%r9,%rdi,2)
	jne	.L598
	cmpb	$95, %dil
	jne	.L734
	addq	$1, %rax
	movl	%edx, %r10d
	cmpq	%r14, %rax
	jb	.L594
.L748:
	testb	$8, -2(%r9)
	jne	.L591
.L734:
	testb	%bl, %bl
	je	.L600
	movl	%r11d, line_no(%rip)
.L600:
	testb	%r10b, %r10b
	je	.L597
	movq	%rax, src_i(%rip)
	movq	%rax, %r13
.L597:
	subq	%rbp, %rax
	movl	$1, 32(%rsp)
	movq	%r13, %rbp
	leaq	1(%rax), %rdi
	movq	%rax, %rbx
	call	aalloc
	movq	%rbx, %rdx
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	subq	$32, %rsp
	movq	$0, 80(%rsp)
	movb	$0, (%rax,%rbx)
	movq	%rax, 72(%rsp)
	movl	44(%rsp), %eax
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	movl	line_no(%rip), %eax
	movl	%eax, 44(%rsp)
	addq	$32, %rsp
	cmpq	%r14, %rbp
	jb	.L580
.L728:
	movq	72(%rsp), %rbx
	movq	88(%rsp), %r12
	movq	96(%rsp), %r13
	movq	112(%rsp), %r15
.L579:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	movl	$0, 64(%rsp)
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	call	lit_end
	movq	112(%rsp), %rbp
	movq	136(%rsp), %r14
	addq	$152, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L598:
	addq	$1, %rax
	leal	1(%r11), %edi
	cmpb	$10, %cl
	movl	%edx, %r10d
	cmove	%edi, %r11d
	cmove	%edx, %ebx
	jmp	.L591
	.p2align 4,,10
	.p2align 3
.L743:
	cmpq	%r14, %r13
	jnb	.L636
	cmpb	$61, (%r15,%r13)
	je	.L749
.L636:
	movl	$11, %eax
.L640:
	movl	%eax, 32(%rsp)
	movl	12(%rsp), %eax
	subq	$32, %rsp
	movq	%r13, %rbp
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	addq	$32, %rsp
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L744:
	cmpq	%r14, %r13
	jnb	.L638
	cmpb	$61, (%r15,%r13)
	je	.L639
.L678:
	movl	$27, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L741:
	subl	$48, %ebx
	movl	12(%rsp), %ecx
	xorl	%esi, %esi
	movq	%r13, %rbp
	movslq	%ebx, %rbx
	jmp	.L604
	.p2align 4,,10
	.p2align 3
.L751:
	subl	$48, %ebx
	movl	$1, %edx
	movslq	%ebx, %rbx
.L606:
	addq	%rdi, %rbx
.L604:
	cmpq	%r14, %rbp
	jnb	.L750
	movzbl	(%r15,%rbp), %edi
	movq	%rdi, %rax
	testb	$8, 1(%r9,%rdi,2)
	je	.L736
	leaq	(%rbx,%rbx,4), %rdi
	addq	$1, %rbp
	movzbl	%al, %ebx
	addq	%rdi, %rdi
	cmpb	$10, %al
	jne	.L751
	addl	$1, %ecx
	movl	$1, %esi
	movl	$1, %edx
	movq	$-38, %rbx
	jmp	.L606
	.p2align 4,,10
	.p2align 3
.L736:
	testb	%sil, %sil
	je	.L609
	movl	%ecx, line_no(%rip)
.L609:
	cmpq	%r14, %rbp
	jnb	.L611
	cmpb	$46, (%r15,%rbp)
	jne	.Lsurf_notfrac
	leaq	1(%rbp), %rax
	cmpq	%r14, %rax
	jnb	.Lsurf_notfrac
	movzbl	(%r15,%rax), %edi
	subb	$48, %dil
	cmpb	$9, %dil
	ja	.Lsurf_notfrac
	movq	%rax, %rbp
.Lsurf_frac:
	addq	$1, %rbp
	cmpq	%r14, %rbp
	jnb	.Lsurf_fracdone
	movzbl	(%r15,%rbp), %edi
	subb	$48, %dil
	cmpb	$9, %dil
	jbe	.Lsurf_frac
.Lsurf_fracdone:
	movq	%rbp, src_i(%rip)
	movq	%rbp, %rax
.Lsurf_back:
	subq	$1, %rax
	movzbl	(%r15,%rax), %edi
	cmpb	$46, %dil
	je	.Lsurf_back
	subb	$48, %dil
	cmpb	$9, %dil
	jbe	.Lsurf_back
	addq	$1, %rax
	movq	%rbp, %rdx
	subq	%rax, %rdx
	movq	%rax, 16(%rsp)
	movq	%rdx, 24(%rsp)
	leaq	1(%rdx), %rdi
	call	aalloc
	movq	%rax, 40(%rsp)
	movq	16(%rsp), %rsi
	addq	%r15, %rsi
	movq	24(%rsp), %rdx
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	40(%rsp), %rax
	movq	24(%rsp), %rdx
	movb	$0, (%rax,%rdx)
	movq	%rax, %rdi
	call	surf_atof
	movsd	%xmm0, 48(%rsp)
	movl	$38, 32(%rsp)
	movq	$0, 40(%rsp)
	jmp	.L729
.Lsurf_notfrac:
	testb	%dl, %dl
	je	.L752
	movq	%rbp, src_i(%rip)
.L611:
	movq	%rbp, %rax			/* one of 18 digits always fits */
	subq	%r13, %rax
	cmpq	$18, %rax
	jb	1f
	leaq	(%r15,%rbp), %rsi
	leaq	-1(%r15,%r13), %rdi
	movq	%r15, %rdx
	movl	12(%rsp), %ecx
	call	surf_whole
1:	movl	$2, 32(%rsp)
	movq	$0, 40(%rsp)
	movq	%rbx, 48(%rsp)
.L729:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	movl	line_no(%rip), %eax
	movl	%eax, 44(%rsp)
	addq	$32, %rsp
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L737:
	addl	$1, 12(%rsp)
	movl	12(%rsp), %eax
	movl	%eax, line_no(%rip)
	jmp	.L581
	.p2align 4,,10
	.p2align 3
.L742:
	cmpq	%r14, %r13
	jnb	.L618
	movl	12(%rsp), %esi
	movq	%r13, %rbx
	movl	$1, %edi
	jmp	.L617
	.p2align 4,,10
	.p2align 3
.L619:
	cmpb	$10, %al
	leal	1(%rsi), %ecx
	movq	%rbp, %rbx
	cmove	%ecx, %esi
	cmove	%edi, %edx
.L622:
	cmpq	%r14, %rbx
	jnb	.L753
.L617:
	leaq	(%r15,%rbx), %rcx
	leaq	1(%rbx), %rbp
	movzbl	(%rcx), %eax
	cmpb	$34, %al
	je	.L754
	cmpb	$92, %al
	jne	.L619
	cmpq	%r14, %rbp
	jnb	.L755
	addq	$2, %rbx
	cmpb	$10, (%r15,%rbp)
	jne	.L622
	addl	$1, %esi
	movl	$1, %edx
	cmpq	%r14, %rbx
	jb	.L617
.L753:
	testb	%dl, %dl
	je	.L628
	movl	%esi, line_no(%rip)
.L628:
	movq	%rbx, src_i(%rip)
.L618:
	leaq	-1(%r15,%r13), %rdx		/* where it begins */
	movl	12(%rsp), %esi
	leaq	.LC99(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L754:
	testb	%dl, %dl
	je	.L625
	movl	%esi, line_no(%rip)
.L625:
	subq	%r13, %rbx
	leaq	(%r15,%r13), %rsi
	movq	%rcx, 24(%rsp)
	leaq	1(%rbx), %rdi
	movq	%rsi, 16(%rsp)
	call	aalloc
	movq	16(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	24(%rsp), %rcx
	movb	$0, 0(%r13,%rbx)
	movq	%rbp, src_i(%rip)
	cmpb	$10, (%rcx)
	je	.L756
.L627:
	movq	%r13, %r9			/* what it says is never longer than what is written: in the same place */
	movzbl	0(%r13), %eax
	testb	%al, %al
	je	.L687
	movl	$1, %edx
	xorl	%edi, %edi
	movl	$9, %r11d
	jmp	.L634
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L630:
	movb	%al, -1(%r9,%rdx)
	movzbl	(%rsi), %eax
	movq	%rcx, %rdi
	testb	%al, %al
	je	.L757
.L690:
	addq	$1, %rdx
.L634:
	leaq	1(%rdi), %rcx
	leaq	0(%r13,%rcx), %rsi
	cmpb	$92, %al
	jne	.L630
	movzbl	(%rsi), %r10d
	testb	%r10b, %r10b
	je	.L630
	movl	$10, %eax
	cmpb	$110, %r10b
	je	.L633
	movl	$13, %eax			/* \\r was read as the letter r */
	cmpb	$114, %r10b
	je	.L633
	cmpb	$120, %r10b			/* \x1b: a byte, by its two digits; it was read as x1b */
	jne	.Lhex_no
	movzbl	1(%rsi), %eax
	call	.Lhex_one
	js	.Lhex_no
	movl	%eax, %ecx
	shll	$4, %ecx
	movzbl	2(%rsi), %eax
	call	.Lhex_one
	js	.Lhex_no
	orl	%ecx, %eax
	je	.Lhex_no			/* a text ends there */
	addq	$2, %rdi
	jmp	.L633
.Lhex_one:					/* the digit al > eax, less than 0 when it is not one */
	subl	$'0', %eax
	js	1f
	cmpl	$10, %eax
	jb	2f
	orl	$32, %eax
	subl	$'a'-'0', %eax
	js	1f
	cmpl	$6, %eax
	jae	1f
	addl	$10, %eax
2:	testl	%eax, %eax
	ret
1:	movl	$-1, %eax
	testl	%eax, %eax
	ret
.Lhex_no:
	movl	%r11d, %eax
	cmpb	$116, %r10b
	je	.L633
	movl	%r10d, %eax
	cmpb	$34, %r10b
	je	.L633
	cmpb	$92, %r10b
	je	.L633
	movb	$92, -1(%r9,%rdx)		/* it is none of ours: both letters stay, "\033" and "\d" are what they say */
	incq	%rdx
.L633:
	addq	$2, %rdi
	movb	%al, -1(%r9,%rdx)
	leaq	0(%r13,%rdi), %rsi
	movzbl	(%rsi), %eax
	testb	%al, %al
	jne	.L690
	.p2align 4
	.p2align 3
.L757:
	addq	%r9, %rdx
.L629:
	movb	$0, (%rdx)
	movq	%r9, %rdi
	movq	%rbx, %rsi
	call	lit_one
	movq	%rax, %r9
	movl	$3, 32(%rsp)
	movq	%r9, 40(%rsp)
	movq	$0, 48(%rsp)
	jmp	.L729
.L638:
	subl	$33, %ecx
	cmpb	$93, %cl
	ja	.L653
	leaq	.L655(%rip), %rsi
	movzbl	%cl, %ecx
	movslq	(%rsi,%rcx,4), %rax
	addq	%rsi, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L655:
	.long	.L642-.L655
	.long	.L653-.L655
	.long	.L676-.L655
	.long	.L653-.L655
	.long	.L675-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L674-.L655
	.long	.L673-.L655
	.long	.L672-.L655
	.long	.L671-.L655
	.long	.L670-.L655
	.long	.L650-.L655
	.long	.L668-.L655
	.long	.L667-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L636-.L655
	.long	.L665-.L655
	.long	.L644-.L655
	.long	.L678-.L655
	.long	.L647-.L655
	.long	.L661-.L655
	.long	.L660-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L659-.L655
	.long	.L653-.L655
	.long	.L658-.L655
	.long	.L657-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L653-.L655
	.long	.L691-.L655
	.long	.L653-.L655
	.long	.L656-.L655
	.long	.L654-.L655
	.text
	.p2align 4,,10
	.p2align 3
.L745:
	cmpq	%r14, %r13
	jnb	.L638
	cmpb	$61, (%r15,%r13)
	je	.L758
.L642:
	movl	$34, %eax
	jmp	.L640
	.p2align 4,,10
	.p2align 3
.L746:
	cmpq	%r14, %r13
	jnb	.L644
	cmpb	$61, (%r15,%r13)
	je	.L645
.L644:
	movl	$21, %eax
	jmp	.L640
.L747:
	cmpq	%r14, %r13
	jnb	.L647
	cmpb	$61, (%r15,%r13)
	je	.L648
.L647:
	movl	$20, %eax
	jmp	.L640
.L670:
	movl	$10, %eax
	jmp	.L640
.L667:
	movl	$33, %eax
	jmp	.L640
.L668:
	movl	$13, %eax
	jmp	.L640
.L671:
	movl	$30, %eax
	jmp	.L640
.L672:
	movl	$32, %eax
	jmp	.L640
.L675:
	movl	$18, %eax
	jmp	.L640
.L676:
	movl	$15, %eax
	jmp	.L640
.L665:
	movl	$12, %eax
	jmp	.L640
.L661:
	movl	$16, %eax
	jmp	.L640
.L654:
	movl	$19, %eax
	jmp	.L640
.L656:
	movl	$7, %eax
	jmp	.L640
.L657:
	movl	$17, %eax
	jmp	.L640
.L658:
	movl	$9, %eax
	jmp	.L640
.L659:
	movl	$8, %eax
	jmp	.L640
.L660:
	movl	$14, %eax
	jmp	.L640
.L758:
	addq	$2, %rbp
	movl	$24, 32(%rsp)
	movq	%rbp, src_i(%rip)
	.p2align 4
	.p2align 3
.L730:
	movl	12(%rsp), %eax
	subq	$32, %rsp
	movq	$0, 72(%rsp)
	movq	$0, 80(%rsp)
	movl	%eax, 88(%rsp)
	movdqa	64(%rsp), %xmm0
	movups	%xmm0, (%rsp)
	movdqa	80(%rsp), %xmm0
	movups	%xmm0, 16(%rsp)
	call	tok_push
	addq	$32, %rsp
	jmp	.L581
.L645:
	addq	$2, %rbp
	movl	$25, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L648:
	addq	$2, %rbp
	movl	$26, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L752:
	movq	%r13, %rbp
	jmp	.L611
.L651:
	addq	$2, %rbp
	movl	$29, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L649:
	cmpl	$38, %ebx
	jne	.L652
	cmpq	%r14, %r13
	jnb	.L653
	cmpb	$38, (%r15,%r13)
	je	.L759
.L653:
	movl	12(%rsp), %esi
	movl	%ebx, %edx
	leaq	.LC100(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L652:
	cmpl	$124, %ebx
	jne	.L638
	cmpq	%r14, %r13
	jnb	.L653
	cmpb	$124, (%r15,%r13)
	jne	.Lsurf_bar
	addq	$2, %rbp
	movl	$36, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.Lsurf_bar:
	addq	$1, %rbp
	movl	$37, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L739:
	cmpl	$0, easy_on(%rip)
	je	.Lln_no
	cmpb	$'#', 2(%r15,%rbp)		/* //#N, of compact --lines: the next line is the line N of the file */
	jne	.Lln_no
	leaq	3(%r15,%rbp), %rdi
	xorl	%eax, %eax
.Lln_digit:
	movzbl	(%rdi), %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	.Lln_end
	imull	$10, %eax
	addl	%ecx, %eax
	incq	%rdi
	jmp	.Lln_digit
.Lln_end:
	decl	%eax
	movl	%eax, 12(%rsp)
	movl	%eax, line_no(%rip)
.Lln_no:
	movq	src_i(%rip), %rcx
	cmpq	%r14, %rcx
	jnb	.L728
	movq	%rcx, %rax
	xorl	%edx, %edx
	jmp	.L587
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L589:
	addq	$1, %rax
	movl	$1, %edx
	cmpq	%rax, %r14
	je	.L760
	movq	%rax, %rbp
.L587:
	cmpb	$10, (%r15,%rax)
	jne	.L589
	testb	%dl, %dl
	je	.L692
	movq	%rbp, src_i(%rip)
	jmp	.L581
.L756:
	addl	$1, line_no(%rip)
	jmp	.L627
.L750:
	testb	$8, -1(%r9)
	je	.L736
	leaq	(%rbx,%rbx,4), %rdi
	movq	$-49, %rbx
	addq	%rdi, %rdi
	jmp	.L606
.L749:
	addq	$2, %rbp
	movl	$28, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L639:
	addq	$2, %rbp
	movl	$23, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L759:
	addq	$2, %rbp
	movl	$35, 32(%rsp)
	movq	%rbp, src_i(%rip)
	jmp	.L730
.L692:
	movq	%rcx, %rbp
	jmp	.L581
.L687:
	movq	%r9, %rdx
	jmp	.L629
.L760:
	movq	%r14, src_i(%rip)
	movq	72(%rsp), %rbx
	movq	88(%rsp), %r12
	movq	96(%rsp), %r13
	movq	112(%rsp), %r15
	jmp	.L579
.L674:
	movl	$4, %eax
	jmp	.L640
.L691:
	movl	$6, %eax
	jmp	.L640
.L755:
	testb	%dl, %dl
	je	.L621
	movl	%esi, line_no(%rip)
.L621:
	movq	%rbp, src_i(%rip)
	jmp	.L618
.L673:
	movl	$5, %eax
	jmp	.L640
.L679:
	movl	$1, 12(%rsp)
	jmp	.L579
	.size	lex_all, .-lex_all
	.section	.rodata.str1.1
.LC101:
	.string	"compile cmp"
	.section	.rodata.str1.8
	.align 8
.LC102:
	.string	"compile: unsupported call/expr (use eval)"
.LCsi:
	.string	"str_int"
.LCsf:
	.string	"str_float"
.LCassert:
	.string	"assert"
.LCgrad:
	.string	"grad"
.LCjvp:
	.string	"jvp"
.LCget:
	.string	"get"
.LCwa:
	.string	"wrapping_add"
.LCws:
	.string	"wrapping_sub"
.LCwm:
	.string	"wrapping_mul"
.LCrange:
	.string	"range"
.LCloan:
	.string	"loan"
.LCkind:
	.string	"\"kind\""
.LCconf:
	.string	"\"confidence\""
.LCreply:
	.string	"\"reply\""
.LCbody:
	.string	"\"body\""
.LCfuel:
	.string	"\"fuel\""
.LCquantum:
	.string	"quantum"
.LClayered:
	.string	"layered-ir"
.LCqstatus:
	.string	"{\"backend\":\"sim\",\"qubits\":3,\"qpu_hw\":false,\"door\":\"qpu_submit\",\"evidence\":\"/tmp/lyn_qpu_evidence.json\"}\n"
.LClayers:
	.string	"agent\ntensor\ncpu\ndialect mlir.agent\ndialect mlir.tensor\ndialect mlir.cpu\n"
	.text
	.p2align 4
	.type	compile_expr, @function
compile_expr:
	subq	$56, %rsp
	movq	%rbx, 8(%rsp)
	movq	%rbp, 16(%rsp)
	# kind 9 = Float lit → PUSH_F64 (op 23)
	cmpl	$9, (%rsi)
	je	.Lce_f64
	cmpl	$8, (%rsi)
	ja	.L844
	movl	(%rsi), %eax
	leaq	.L764(%rip), %rdx
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
.Lce_f64:
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lcef1
	testl	%eax, %eax
	jne	.Lcef2a
	movl	$256, %esi
	movl	$256, %eax
	jmp	.Lcef3
.Lcef2a:
	addl	%eax, %eax
	movslq	%eax, %rsi
.Lcef3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lcef1:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$23, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	8(%rbp), %rsi
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	addq	$56, %rsp
	jmp	em_i64
	.section	.rodata
	.align 4
	.align 4
.L764:
	.long	.L763-.L764
	.long	.L769-.L764
	.long	.L768-.L764
	.long	.L767-.L764
	.long	.L766-.L764
	.long	.L765-.L764
	.long	.L844-.L764
	.long	.L844-.L764
	.long	.L763-.L764
	.text
	.p2align 4,,10
	.p2align 3
.L763:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	(%rdi), %rdi
	cmpl	%eax, %edx
	jl	.L783
	testl	%eax, %eax
	je	.L825
	addl	%eax, %eax
	movslq	%eax, %rsi
.L784:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L783:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$1, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	8(%rbp), %rsi
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	addq	$56, %rsp
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L844:
	movq	%r12, 24(%rsp)
.L762:
	leaq	.LC102(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	call	die
	.p2align 4,,10
	.p2align 3
.L769:
	movslq	8(%rdi), %rdx
	movl	12(%rdi), %eax
	movq	%r12, 24(%rsp)
	movq	%r14, 40(%rsp)
	movq	(%rdi), %rdi
	movq	%r15, 48(%rsp)
	cmpl	%eax, %edx
	jl	.L775
	testl	%eax, %eax
	jne	.L850
	movl	$256, %esi
	movl	$256, %eax
.L776:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L775:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$2, (%rdi,%rdx)
	movl	24(%rbx), %eax
	movq	16(%rbp), %r14
	movq	16(%rbx), %r12
	movl	%eax, %r15d
	testl	%eax, %eax
	jle	.L777
	movq	%r13, 32(%rsp)
	xorl	%ebp, %ebp
	movl	%eax, %r13d
	jmp	.L780
	.p2align 4,,10
	.p2align 3
.L778:
	addq	$1, %rbp
	cmpq	%rbp, %r13
	je	.L851
.L780:
	movq	(%r12,%rbp,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L778
	movq	32(%rsp), %r13
	movslq	%ebp, %rsi
.L779:
	movq	16(%rsp), %rbp
	movq	24(%rsp), %r12
	movq	%rbx, %rdi
	movq	40(%rsp), %r14
	movq	8(%rsp), %rbx
	movq	48(%rsp), %r15
	addq	$56, %rsp
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L768:
	movl	40(%rdi), %eax
	movq	%r13, 32(%rsp)
	movq	%r15, 48(%rsp)
	movq	32(%rdi), %r13
	movq	%r12, 24(%rsp)
	movl	%eax, %r15d
	movq	%r14, 40(%rsp)
	testl	%eax, %eax
	jle	.L852
	movq	16(%rsi), %r14
	movl	%eax, %r12d
	xorl	%ebp, %ebp
	jmp	.L787
	.p2align 4,,10
	.p2align 3
.L785:
	addq	$1, %rbp
	cmpq	%rbp, %r12
	je	.L853
.L787:
	movq	0(%r13,%rbp,8), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.L785
	movslq	%ebp, %rbp
.L786:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L791
	testl	%eax, %eax
	jne	.L854
	movl	$256, %esi
	movl	$256, %eax
.L792:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L791:
	leal	1(%rdx), %eax
	movq	%rbp, %rsi
	movl	%eax, 8(%rbx)
	movb	$17, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	16(%rsp), %rbp
	movq	8(%rsp), %rbx
	movq	24(%rsp), %r12
	movq	32(%rsp), %r13
	movq	40(%rsp), %r14
	movq	48(%rsp), %r15
	addq	$56, %rsp
	jmp	em_i64
	.p2align 4,,10
	.p2align 3
.L766:
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	movl	$6, %ebp
	subl	$42, %eax
	cmpb	$3, %al
	ja	.L793
	movzbl	%al, %eax
	leaq	CSWTCH.368(%rip), %rdx
	movzbl	(%rdx,%rax), %ebp
.L793:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L794
	testl	%eax, %eax
	jne	.L855
	movl	$256, %esi
	movl	$256, %eax
.L795:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L794:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%bpl, (%rdi,%rdx)
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	addq	$56, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L765:
	movq	48(%rsi), %rsi
	call	compile_expr
	movq	56(%rbp), %rsi
	movq	%rbx, %rdi
	call	compile_expr
	movzbl	64(%rbp), %eax
	subl	$33, %eax
	cmpb	$43, %al
	ja	.L797
	leaq	.L799(%rip), %rdx
	movzbl	%al, %eax
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section	.rodata
	.align 4
	.align 4
.L799:
	.long	.L804-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L803-.L799
	.long	.L802-.L799
	.long	.L801-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L800-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L797-.L799
	.long	.L798-.L799
	.text
	.p2align 4,,10
	.p2align 3
.L767:
	movq	%r12, 24(%rsp)
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	24(%rsi), %r12
	leaq	.LC17(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L817
	cmpl	$1, 40(%rbp)
	je	.L856
.L817:
	leaq	.LCsi(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmsf
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmsie
	testl	%eax, %eax
	jne	.Lvmsie2
	movl	$256, %esi
	movl	$256, %eax
.Lvmsie3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmsie:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$20, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmsie2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmsie3
.Lvmsf:
	/* str_float → op 24 */
	leaq	.LCsf(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmassert
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmsfe
	testl	%eax, %eax
	jne	.Lvmsfe2
	movl	$256, %esi
	movl	$256, %eax
.Lvmsfe3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmsfe:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$24, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmsfe2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmsfe3
.Lvmassert:
	/* assert(cond) → compile cond; op 25 */
	leaq	.LCassert(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmgrad
	cmpl	$1, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmase
	testl	%eax, %eax
	jne	.Lvmase2
	movl	$256, %esi
	movl	$256, %eax
.Lvmase3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmase:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$25, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmase2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmase3
.Lvmgrad:
	/* grad(fn,x) → compile x; op 26 + fn_index ; returns tangent Float */
	leaq	.LCgrad(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmjvp
	cmpl	$2, 40(%rbp)
	jne	.L762
	/* arg0 must be bare ident of user fn */
	movq	32(%rbp), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)			/* ident? */
	jne	.L762
	movq	16(%rax), %rdi			/* name */
	call	find_fn
	testq	%rax, %rax
	je	.L762
	movq	%rax, vm_c_fn(%rip)
	/* compile x (arg1) */
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	/* resolve fn index */
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmgi:
	cmpq	%r8, %r9
	je	.Lvmgf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmgi
	jmp	.L762
.Lvmgf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmge
	testl	%eax, %eax
	jne	.Lvmge2
	movl	$256, %esi
	movl	$256, %eax
.Lvmge3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmge:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$26, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmge2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmge3
.Lvmjvp:
	/* jvp(fn,x,seed) → op 27 + fn_idx; returns list [y, dy] */
	leaq	.LCjvp(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmget
	cmpl	$3, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	.L762
	movq	16(%rax), %rdi
	call	find_fn
	testq	%rax, %rax
	je	.L762
	movq	%rax, vm_c_fn(%rip)
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	16(%rax), %rsi
	call	compile_expr
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmji:
	cmpq	%r8, %r9
	je	.Lvmjf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmji
	jmp	.L762
.Lvmjf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmje
	testl	%eax, %eax
	jne	.Lvmje2
	movl	$256, %esi
	movl	$256, %eax
.Lvmje3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmje:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$27, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmje2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmje3
.Lvmget:
	/* get(list, idx) → op 28 */
	leaq	.LCget(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw
	cmpl	$2, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmgte
	testl	%eax, %eax
	jne	.Lvmgte2
	movl	$256, %esi
	movl	$256, %eax
.Lvmgte3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmgte:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$28, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmgte2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmgte3
.Lvmw:
	leaq	.LCwa(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw2
	movl	$3, %r13d
	jmp	.Lvmwgo
.Lvmw2:
	leaq	.LCws(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmw3
	movl	$4, %r13d
	jmp	.Lvmwgo
.Lvmw3:
	leaq	.LCwm(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lvmuser
	movl	$5, %r13d
.Lvmwgo:
	cmpl	$2, 40(%rbp)
	jne	.L762
	movl	%r13d, vm_c_op(%rip)
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movl	vm_c_op(%rip), %r13d
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmwe
	testl	%eax, %eax
	jne	.Lvmwe2
	movl	$256, %esi
	movl	$256, %eax
.Lvmwe3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmwe:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	%r13b, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmwe2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmwe3
.Lvmuser:
	movq	%r12, %rdi
	call	find_fn
	testq	%rax, %rax
	je	.Lvmcat
	movq	%rax, vm_c_fn(%rip)
	movl	$0, vm_c_i(%rip)
	movl	40(%rbp), %eax
	testl	%eax, %eax
	jle	.Lvmua
.Lvmul:
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movslq	vm_c_i(%rip), %rcx
	movq	(%rax,%rcx,8), %rsi
	call	compile_expr
	addl	$1, vm_c_i(%rip)
	movl	40(%rbp), %eax
	cmpl	%eax, vm_c_i(%rip)
	jl	.Lvmul
.Lvmua:
	# fn index
	movq	vm_c_fn(%rip), %r8
	movq	fns(%rip), %r9
	xorl	%eax, %eax
.Lvmui:
	cmpq	%r8, %r9
	je	.Lvmuf
	addq	$96, %r9
	addl	$1, %eax
	cmpl	nfns(%rip), %eax
	jl	.Lvmui
	jmp	.L762
.Lvmuf:
	movslq	%eax, %rsi
	movq	%rsi, vm_c_fn(%rip)
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.Lvmue
	testl	%eax, %eax
	jne	.Lvmue2
	movl	$256, %esi
	movl	$256, %eax
.Lvmue3:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.Lvmue:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$21, (%rdi,%rdx)
	movq	%rbx, %rdi
	movq	vm_c_fn(%rip), %rsi
	call	em_i64
	movslq	40(%rbp), %rsi
	movq	%rbx, %rdi
	call	em_i64
	movq	24(%rsp), %r12
	jmp	.L761c
.Lvmue2:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.Lvmue3
.Lvmcat:
	leaq	.LC27(%rip), %rsi
	movq	%r12, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L762
	cmpl	$2, 40(%rbp)
	jne	.L762
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	8(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L820
	testl	%eax, %eax
	je	.L836
	addl	%eax, %eax
	movslq	%eax, %rsi
.L821:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L820:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$8, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.L761:
	movq	8(%rsp), %rbx
	movq	16(%rsp), %rbp
	addq	$56, %rsp
	ret
.L761c:
	movq	32(%rsp), %r13
	movq	40(%rsp), %r14
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L851:
	movq	32(%rsp), %r13
.L777:
	movl	28(%rbx), %eax
	cmpl	%eax, %r15d
	jl	.L781
	testl	%eax, %eax
	je	.L824
	addl	%eax, %eax
	movslq	%eax, %rsi
	salq	$3, %rsi
.L782:
	movl	%eax, 28(%rbx)
	movq	%r12, %rdi
	call	fe_realloc
	movl	24(%rbx), %r15d
	movq	%rax, 16(%rbx)
	movq	%rax, %r12
.L781:
	movslq	%r15d, %rsi
	leal	1(%r15), %eax
	movq	%r14, (%r12,%rsi,8)
	movl	%eax, 24(%rbx)
	jmp	.L779
	.p2align 4,,10
	.p2align 3
.L825:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L784
	.p2align 4,,10
	.p2align 3
.L836:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L821
	.p2align 4,,10
	.p2align 3
.L853:
	cmpl	$63, %r15d
	jg	.L857
.L789:
	movslq	%r15d, %rbp
	leal	1(%r15), %r12d
	movq	%r14, 0(%r13,%rbp,8)
	movl	%r12d, 40(%rbx)
	jmp	.L786
.L797:
	leaq	.LC101(%rip), %rdi
	xorl	%eax, %eax
	movq	%r12, 24(%rsp)
	movq	%r13, 32(%rsp)
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	call	die
	.p2align 4,,10
	.p2align 3
.L850:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L776
	.p2align 4,,10
	.p2align 3
.L855:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L795
	.p2align 4,,10
	.p2align 3
.L854:
	addl	%eax, %eax
	movslq	%eax, %rsi
	jmp	.L792
	.p2align 4,,10
	.p2align 3
.L856:
	movq	32(%rbp), %rax
	movq	%rbx, %rdi
	movq	(%rax), %rsi
	call	compile_expr
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L818
	testl	%eax, %eax
	je	.L835
	addl	%eax, %eax
	movslq	%eax, %rsi
.L819:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L818:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$7, (%rdi,%rdx)
	movq	24(%rsp), %r12
	jmp	.L761c
.L798:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L813
	testl	%eax, %eax
	je	.L833
	addl	%eax, %eax
	movslq	%eax, %rsi
.L814:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L813:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$15, (%rdi,%rdx)
	jmp	.L761
.L804:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L807
	testl	%eax, %eax
	je	.L830
	addl	%eax, %eax
	movslq	%eax, %rsi
.L808:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L807:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$12, (%rdi,%rdx)
	jmp	.L761
.L800:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L815
	testl	%eax, %eax
	je	.L834
	addl	%eax, %eax
	movslq	%eax, %rsi
.L816:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L815:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$16, (%rdi,%rdx)
	jmp	.L761
.L801:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L811
	testl	%eax, %eax
	je	.L832
	addl	%eax, %eax
	movslq	%eax, %rsi
.L812:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L811:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$14, (%rdi,%rdx)
	jmp	.L761
.L802:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L805
	testl	%eax, %eax
	je	.L829
	addl	%eax, %eax
	movslq	%eax, %rsi
.L806:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L805:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$11, (%rdi,%rdx)
	jmp	.L761
.L803:
	movslq	8(%rbx), %rdx
	movl	12(%rbx), %eax
	movq	(%rbx), %rdi
	cmpl	%eax, %edx
	jl	.L809
	testl	%eax, %eax
	je	.L831
	addl	%eax, %eax
	movslq	%eax, %rsi
.L810:
	movl	%eax, 12(%rbx)
	call	fe_realloc
	movslq	8(%rbx), %rdx
	movq	%rax, (%rbx)
	movq	%rax, %rdi
.L809:
	leal	1(%rdx), %eax
	movl	%eax, 8(%rbx)
	movb	$13, (%rdi,%rdx)
	jmp	.L761
	.p2align 4,,10
	.p2align 3
.L824:
	movl	$256, %esi
	movl	$32, %eax
	jmp	.L782
.L852:
	testq	%r13, %r13
	jne	.L845
	movl	$8, %esi
	movl	$64, %edi
	call	fe_calloc
	movq	%rax, 32(%rbx)
	movq	%rax, %r13
.L845:
	movq	16(%rbp), %r14
	jmp	.L789
.L830:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L808
.L834:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L816
.L832:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L812
.L829:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L806
.L831:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L810
.L833:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L814
.L835:
	movl	$256, %esi
	movl	$256, %eax
	jmp	.L819
.L857:
	leaq	.LC5(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	compile_expr, .-compile_expr
	.text

	# seed param names as locals 0..n-1

	# compile all fns → LYNBC002 file. rdi=out path
	.section	.rodata.str1.1
.LC105:
	.string	"\001n"
.LC106:
	.string	"Unit"
.LC107:
	.string	"Int"
.LC108:
	.string	"Str"
.LC109:
	.string	"Bool"
.LC110:
	.string	"Float"
.LC111:
	.string	"List"
.LC112:
	.string	"\001k"
	.text
	.p2align 4
	.type	parse_ty, @function
	.globl	parse_ty, parse_ty0, ty_in
	.pushsection .bss
	.balign	4
ty_in:	.skip	4				/* what the last type was a list of, 0 it was none */
	.popsection
parse_ty:
	subq	$8, %rsp
	call	rk_read				/* the type as it is written, for the checker: fe_surface.S */
	addq	$8, %rsp
	movq	rk_ty(%rip), %rax
	testq	%rax, %rax
	je	parse_ty0
	cmpl	$0, 36(%rax)
	je	parse_ty0
	pushq	(%rax)				/* f/id[U](x:U): it is the U of that function, and not the U of the language */
	call	parse_ty0
	popq	%rcx
	movl	$0, ty_in(%rip)
	testq	%rcx, %rcx
	movl	$6, %ecx
	cmove	%ecx, %eax
	ret
parse_ty0:
	movl	$0, ty_in(%rip)
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	movslq	tp(%rip), %rbp
	movq	toks(%rip), %r14
	movq	%rbp, %r13
	salq	$5, %rbp
	leaq	(%r14,%rbp), %rax
	movl	(%rax), %r12d
	cmpl	$1, %r12d
	jne	.L1004
	movq	8(%rax), %rbx
	leal	1(%r13), %eax
	movl	%eax, tp(%rip)
	movzbl	(%rbx), %r15d
	cmpl	$85, %r15d
	jne	.L964
	cmpb	$0, 1(%rbx)
	jne	.L964
.L966:
	xorl	%r12d, %r12d
	.L961:
	pushq	%r12
	call	surf_ty_args
	popq	%r12
	addq	$8, %rsp
	movl	%r12d, %eax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L964:
	leaq	.LC106(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L966
	cmpl	$73, %r15d
	jne	.L968
	cmpb	$0, 1(%rbx)
	je	.L961
.L968:
	leaq	.LC107(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L961
	cmpl	$83, %r15d
	jne	.L971
	cmpb	$0, 1(%rbx)
	je	.L972
.L971:
	leaq	.LC108(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L972
	cmpl	$66, %r15d
	jne	.L974
	cmpb	$0, 1(%rbx)
	je	.L975
.L974:
	leaq	.LC109(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L975
	cmpl	$70, %r15d
	jne	.L977
	cmpb	$0, 1(%rbx)
	jne	.L977
.L978:
	movl	$4, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L977:
	leaq	.LC110(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L978
	cmpl	$76, %r15d
	jne	.L984
	cmpb	$0, 1(%rbx)
	je	.L980
.L984:
	leaq	.LC111(%rip), %rsi
	movq	%rbx, %rdi
	movl	$6, %r12d
	call	qcmp
	testl	%eax, %eax
	jne	.L961
.L980:
	cmpl	$8, 32(%r14,%rbp)
	je	.L1005
.L981:
	movl	$5, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L972:
	movl	$2, %r12d
	jmp	.L961
	.p2align 4,,10
	.p2align 3
.L975:
	movl	$3, %r12d
	jmp	.L961
.L1005:
	addl	$2, %r13d
	movl	%r13d, tp(%rip)
	call	parse_ty0
	movl	%eax, ty_in(%rip)
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %r14
	movl	(%r14), %ecx
	cmpl	$9, %ecx
	jne	.L1006
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L981
.L1004:
	movl	24(%rax), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1006:
	movl	24(%r14), %esi
	movl	$9, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	parse_ty, .-parse_ty
	.section	.rodata.str1.1
.LC115:
	.string	"true"
.LC117:
	.string	"false"
.LC119:
	.string	"\001v"
	.text
	.p2align 4
	.globl	parse_primary
	.type	parse_primary, @function
parse_primary:
	subq	$56, %rsp
	movslq	tp(%rip), %rdx
	movq	%rbp, 24(%rsp)
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movq	%r12, 32(%rsp)
	leaq	0(%rbp,%rdx), %r12
	movq	%rbx, 16(%rsp)
	movl	(%r12), %ecx
	cmpl	$2, %ecx
	je	.L1008
	cmpl	$3, %ecx
	je	.L1042
	leaq	.LC115(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1043
	leaq	.LC117(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1044
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	leaq	0(%rbp,%rdx), %rsi
	movl	(%rsi), %eax
	cmpl	$8, %eax
	je	.L1045
	cmpl	$1, %eax
	je	.L1046
	cmpl	$4, %eax
	je	.L1047
	call	surf_primary_extra
	testq	%rax, %rax
	je	.Lsurf_prim_die
	movq	%rax, %rbx
	jmp	.L1007
.Lsurf_prim_die:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	24(%rdx), %esi
	leaq	.LC119(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	movq	%r15, 48(%rsp)
	call	die
	.p2align 4,,10
	.p2align 3
.L1043:
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	$0, 80(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 16(%rax)
	movups	%xmm0, 32(%rax)
	movups	%xmm0, 48(%rax)
	movups	%xmm0, 64(%rax)
	movabsq	$12884901896, %rax
	movq	%rax, (%rbx)
	movq	$1, 8(%rbx)
.L1007:
	movq	%rbx, %rdi
	call	surf_postfix
	movq	%rax, %rbx
	movq	%rbx, %rax
	movq	24(%rsp), %rbp
	movq	16(%rsp), %rbx
	movq	32(%rsp), %r12
	addq	$56, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1008:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$4294967296, %rax
	movq	%rax, (%rbx)
	movq	16(%r12), %rax
	movq	%rax, 8(%rbx)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1042:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$8589934593, %rax
	movq	%rax, (%rbx)
	movq	8(%r12), %rax
	movq	%rax, 16(%rbx)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1044:
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	%rax, %rbx
	movups	%xmm0, 8(%rax)
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$12884901896, %rax
	movq	%rax, (%rbx)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1045:
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rdx, 8(%rsp)
	movl	%ecx, tp(%rip)
	movl	%ecx, (%rsp)
	call	aalloc
	pxor	%xmm0, %xmm0
	movq	8(%rsp), %rdx
	movl	(%rsp), %ecx
	movups	%xmm0, 8(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 24(%rax)
	movups	%xmm0, 40(%rax)
	movups	%xmm0, 56(%rax)
	movups	%xmm0, 72(%rax)
	movabsq	$21474836487, %rax
	movq	%rax, (%rbx)
	cmpl	$9, 32(%rbp,%rdx)
	je	.L1048
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	movl	$32, %esi
	movl	$4, %r14d
	movq	%r15, 48(%rsp)
	xorl	%r15d, %r15d
.L1015:
	movq	%r12, %rdi
	call	fe_realloc
	movq	%rax, %r12
.L1021:
	leaq	(%r12,%r15,8), %rdx
	movq	%rdx, (%rsp)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %edx
	cmpl	$10, %edx
	je	.L1049
	cmpl	$9, %edx
	jne	.L1050
	leal	1(%r15), %edx
	movq	40(%rsp), %r14
	movq	48(%rsp), %r15
	movq	%rdx, %rbp
	salq	$3, %rdx
.L1016:
	addl	$1, %ecx
	movq	%rdx, %rdi
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rdx
	movq	%r12, %rsi
	movq	%rax, 72(%rbx)
	movq	%rax, %rdi
	call	memcpy@PLT
	movl	%ebp, 80(%rbx)
	movq	%r12, %rdi
	call	fe_free
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1046:
	movl	32(%rbp,%rdx), %eax
	leal	1(%rcx), %ebx
	movq	8(%rsi), %r12
	movl	%ebx, tp(%rip)
	cmpl	$13, %eax
	jne	.Lsurf_ident_rec
	movq	%rdx, 8(%rsp)
	call	surf_dot_is_call
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1051
	jmp	.Lsurf_ident_name
.Lsurf_ident_rec:
	cmpl	$6, %eax
	jne	.L1023
	movq	%r12, %rdi
	call	surf_record_lit
	testq	%rax, %rax
	je	.L1023
	movq	%rax, %rbx
	jmp	.L1007
.Lsurf_ident_name:
	movslq	tp(%rip), %rdx
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %eax
.L1023:
	cmpl	$4, %eax
	je	.L1052
	movl	$88, %edi
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 4(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 20(%rax)
	movl	$0, 84(%rax)
	movl	$2, (%rax)
	movq	%r12, 16(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1047:
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rax, %rbx
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rdx, %rbp
	movl	0(%rbp), %ecx
	cmpl	$5, %ecx
	jne	.L1053
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1048:
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	jmp	.L1016
	.p2align 4,,10
	.p2align 3
.L1051:
	movq	%r14, 40(%rsp)
	leaq	64(%rbp,%rdx), %r8
	movq	%r15, 48(%rsp)
.L1025:
	cmpl	$1, (%r8)
	jne	.L1054
	movq	%r12, %rdi
	addl	$2, %ebx
	movq	8(%r8), %r15
	movq	%r8, (%rsp)
	movl	%ebx, tp(%rip)
	call	strlen@PLT
	leaq	2(%rax), %rdi
	call	aalloc
	movq	%r12, %rsi
	movq	%rax, %rdi
	movq	%rax, %r14
	call	stpcpy@PLT
	movq	%r15, %rdi
	movq	%rax, %r12
	movl	$46, %eax
	movw	%ax, (%r12)
	subq	%r14, %r12
	call	strlen@PLT
	leaq	2(%r12,%rax), %rdi
	call	aalloc
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %r12
	call	stpcpy@PLT
	movq	%r15, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movq	(%rsp), %r8
	movl	32(%r8), %eax
	addq	$64, %r8
	cmpl	$13, %eax
	je	.L1025
	movq	40(%rsp), %r14
	movq	48(%rsp), %r15
	jmp	.L1023
	.p2align 4,,10
	.p2align 3
.L1052:
	leal	1(%rbx), %edx
	movl	$88, %edi
	movl	%edx, tp(%rip)
	movl	%edx, (%rsp)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 20(%rax)
	movq	%rax, %rbx
	movl	$0, 84(%rax)
	movl	$3, (%rax)
	movq	%r12, 24(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	movslq	(%rsp), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$5, 0(%rbp,%rax)
	je	.L1055
	movq	%r14, 40(%rsp)
	xorl	%r12d, %r12d
	xorl	%r14d, %r14d
	movl	$32, %esi
	movq	%r15, 48(%rsp)
	movl	$4, %r15d
.L1027:
	movq	%r12, %rdi
	call	fe_realloc
	movq	%rax, %r12
.L1031:
	leaq	(%r12,%r14,8), %rdx
	movq	%rdx, (%rsp)
	cmpl	$1, %r14d			/* json_read(x,Note): a type */
	jne	1f
	call	rk_argtype
	testq	%rax, %rax
	jne	2f
1:	call	parse_or
2:	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	(%rsp), %rdx
	movq	%rax, (%rdx)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbp, %rax
	movl	(%rax), %ecx
	cmpl	$10, %ecx
	je	.L1056
	cmpl	$5, %ecx
	jne	.L1057
	leal	1(%r14), %ebp
	movq	48(%rsp), %r15
	movq	40(%rsp), %r14
	movq	%rbp, %rcx
	salq	$3, %rbp
.L1028:
	addl	$1, %edx
	movq	%rbp, %rdi
	movl	%ecx, (%rsp)
	movl	%edx, tp(%rip)
	call	aalloc
	movq	%rbp, %rdx
	movq	%r12, %rsi
	movq	%rax, 32(%rbx)
	movq	%rax, %rdi
	call	memcpy@PLT
	movl	(%rsp), %ecx
	movq	%r12, %rdi
	movl	%ecx, 40(%rbx)
	call	fe_free
	jmp	.L1007
	.p2align 4,,10
	.p2align 3
.L1049:
	leaq	1(%r15), %rax
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	movq	%rax, %r15
	cmpl	%eax, %r14d
	jg	.L1021
	leal	(%r14,%r14), %esi
	movl	%esi, %r14d
	salq	$3, %rsi
	jmp	.L1015
	.p2align 4,,10
	.p2align 3
.L1056:
	leaq	1(%r14), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, %r14
	cmpl	%eax, %r15d
	jg	.L1031
	leal	(%r15,%r15), %esi
	movl	%esi, %r15d
	salq	$3, %rsi
	jmp	.L1027
.L1055:
	xorl	%ebp, %ebp
	xorl	%ecx, %ecx
	xorl	%r12d, %r12d
	jmp	.L1028
.L1053:
	movl	24(%rbp), %esi
	movl	$5, %edx
	xorl	%eax, %eax
	movq	%r14, 40(%rsp)
	leaq	.LC112(%rip), %rdi
	movq	%r15, 48(%rsp)
	call	die
.L1054:
	movl	24(%r8), %esi
	leal	1(%rbx), %edx
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	movl	%edx, tp(%rip)
	call	die
.L1050:
	movl	24(%rax), %esi
	movl	%edx, %ecx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	movl	$9, %edx
	call	die
.L1057:
	movl	24(%rax), %eax
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.size	parse_primary, .-parse_primary
	.p2align 4
	.type	parse_mul, @function
parse_mul:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call	parse_primary
	movq	toks(%rip), %rbp
	movq	%rax, %r12
	jmp	.L1059
	.p2align 4,,10
	.p2align 3
.L1065:
	cmpl	$33, %edx
	jne	.L1064
	movl	$47, %r13d
.L1060:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%r12, 48(%rax)
	movq	%rbx, %r12
	movl	$4, (%rax)
	movb	%r13b, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_primary
	movl	$1, 4(%rbx)
	movq	%rax, 56(%rbx)
.L1059:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$32, %edx
	jne	.L1065
	movl	$42, %r13d
	jmp	.L1060
	.p2align 4,,10
	.p2align 3
.L1064:
	addq	$8, %rsp
	movq	%r12, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.size	parse_mul, .-parse_mul
	.p2align 4
	.type	parse_add, @function
parse_add:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$8, %rsp
	call	parse_mul
	movq	toks(%rip), %rbp
	movq	%rax, %r12
	jmp	.L1067
	.p2align 4,,10
	.p2align 3
.L1073:
	cmpl	$31, %edx
	jne	.L1072
	movl	$45, %r13d
.L1068:
	addl	$1, %eax
	movl	$88, %edi
	movl	%eax, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%r12, 48(%rax)
	movq	%rbx, %r12
	movl	$4, (%rax)
	movb	%r13b, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_mul
	movl	$1, 4(%rbx)
	movq	%rax, 56(%rbx)
.L1067:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$30, %edx
	jne	.L1073
	movl	$43, %r13d
	jmp	.L1068
	.p2align 4,,10
	.p2align 3
.L1072:
	addq	$8, %rsp
	movq	%r12, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
	.size	parse_add, .-parse_add
	.p2align 4
	.type	parse_cmp0, @function
parse_cmp0:
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	call	parse_add
	movq	%rax, %rbp
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	toks(%rip), %rax
	movl	(%rax), %eax
	cmpl	$23, %eax
	je	.L1077
	cmpl	$24, %eax
	je	.L1078
	cmpl	$21, %eax
	je	.L1079
	cmpl	$20, %eax
	je	.L1080
	cmpl	$25, %eax
	je	.L1081
	movq	%rbp, %rbx
	movl	$71, %r12d
	cmpl	$26, %eax
	je	.L1075
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1077:
	movl	$61, %r12d
.L1075:
	addl	$1, %edx
	movl	$88, %edi
	movl	%edx, tp(%rip)
	call	aalloc
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movq	%rax, %rbx
	movb	%r12b, 64(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rbp, 48(%rax)
	movl	$5, (%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	call	parse_add
	movl	$3, 4(%rbx)
	movq	%rax, 56(%rbx)
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	ret
	.p2align 4,,10
	.p2align 3
.L1079:
	movl	$60, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1078:
	movl	$33, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1080:
	movl	$62, %r12d
	jmp	.L1075
	.p2align 4,,10
	.p2align 3
.L1081:
	movl	$76, %r12d
	jmp	.L1075
	.size	parse_cmp0, .-parse_cmp0
	.p2align 4
	.type	parse_and, @function
parse_and:
	subq	$24, %rsp
	call	parse_cmp
	movq	toks(%rip), %rsi
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$35, (%rsi,%rax)
	je	.L1085
	movq	%rdx, %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1085:
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rsi, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rcx, 48(%rax)
	movl	$5, (%rax)
	movb	$38, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	movq	%rax, (%rsp)
	call	parse_cmp
	movq	(%rsp), %rdx
	movq	8(%rsp), %rsi
	movq	%rax, 56(%rdx)
	movslq	tp(%rip), %rax
	movl	$3, 4(%rdx)
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$35, (%rsi,%rax)
	je	.L1085
	movq	%rdx, %rax
	addq	$24, %rsp
	ret
	.size	parse_and, .-parse_and
	.p2align 4
	.globl	parse_or
	.type	parse_or, @function
parse_or:
	subq	$24, %rsp
	call	parse_and
	movq	toks(%rip), %rsi
	movq	%rax, %rdx
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$36, (%rsi,%rax)
	je	.L1091
	movq	%rdx, %rax
	addq	$24, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1091:
	addl	$1, %ecx
	movl	$88, %edi
	movq	%rsi, 8(%rsp)
	movq	%rdx, (%rsp)
	movl	%ecx, tp(%rip)
	call	aalloc
	movq	(%rsp), %rcx
	pxor	%xmm0, %xmm0
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 36(%rax)
	movl	$0, 84(%rax)
	movq	%rcx, 48(%rax)
	movl	$5, (%rax)
	movb	$124, 64(%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 68(%rax)
	movq	%rax, (%rsp)
	call	parse_and
	movq	(%rsp), %rdx
	movq	8(%rsp), %rsi
	movq	%rax, 56(%rdx)
	movslq	tp(%rip), %rax
	movl	$3, 4(%rdx)
	movq	%rax, %rcx
	salq	$5, %rax
	cmpl	$36, (%rsi,%rax)
	je	.L1091
	movq	%rdx, %rax
	addq	$24, %rsp
	ret
	.size	parse_or, .-parse_or
	.section	.rodata.str1.1
.LC121:
	.string	"return"
.LC122:
	.string	"while"
.LC123:
	.string	"if"
.LC124:
	.string	"else"
.LC125:
	.string	"match"
.LC126:
	.string	"\001p"
.LC127:
	.string	"=>"
.LC128:
	.string	"\001a"
.LC129:
	.string	"for"
.LC130:
	.string	"in"
.LC131:
	.string	"let"
	.text
	.p2align 4
	.globl	parse_one_stmt
	.type	parse_one_stmt, @function
parse_one_stmt:
	subq	$424, %rsp
	pxor	%xmm0, %xmm0
	movq	%rbx, 376(%rsp)
	movq	$0, %rbx
	movq	%rbx, 360(%rsp)
	movq	%rdi, %rbx
	leaq	.LC121(%rip), %rdi
	movaps	%xmm0, 96(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movaps	%xmm0, 144(%rsp)
	movaps	%xmm0, 160(%rsp)
	movaps	%xmm0, 176(%rsp)
	movaps	%xmm0, 192(%rsp)
	movaps	%xmm0, 208(%rsp)
	call	stmt_leave			/* break, continue */
	testl	%eax, %eax
	je	.Lpos_other
	movl	%eax, 96(%rsp)
	movq	%rdx, 112(%rsp)
	jmp	.L1101
.Lpos_other:
	leaq	.LC121(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1097
	movslq	tp(%rip), %rdx
	movq	%rbp, 384(%rsp)
	movq	toks(%rip), %rbp
	movq	%rdx, %rax
	salq	$5, %rdx
	movl	0(%rbp,%rdx), %edx
	cmpl	$17, %edx
	je	.L1098
	cmpl	$14, %edx
	je	.L1173
	leaq	.LC122(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1102
	movslq	%eax, %rdx
	salq	$5, %rdx
	cmpl	$16, 0(%rbp,%rdx)
	je	.L1174
	leaq	.LC123(%rip), %rdi
	call	match_id
	testb	%al, %al
	movl	tp(%rip), %eax
	jne	.L1109
	movslq	%eax, %rdx
	movq	%r12, 392(%rsp)
	salq	$5, %rdx
	cmpl	$15, 0(%rbp,%rdx)
	je	.L1175
	leaq	.LC125(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1120
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
.L1119:
	call	parse_or
	movq	%rax, 72(%rsp)
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$6, %ecx
	jne	.L1176
	leaq	32(%rbp,%rax), %rsi
	addl	$1, %edx
	xorl	%r12d, %r12d
	movl	(%rsi), %eax
	movl	%edx, tp(%rip)
	cmpl	$7, %eax
	je	.L1177
	movl	$0, 48(%rsp)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
.L1122:
	testl	%eax, %eax
	je	.L1178
	cmpl	$2, %eax
	je	.L1179
	cmpl	$3, %eax			/* a text */
	jne	.Lpat_name
	movl	$88, %edi
	movq	%rsi, (%rsp)
	movl	%edx, 16(%rsp)
	call	aalloc
	movq	(%rsp), %rsi
	movl	16(%rsp), %edx
	movq	%rax, %rcx
	movl	$1, (%rcx)
	movl	$2, 4(%rcx)
	movq	8(%rsi), %rax
	movq	%rax, 16(%rcx)
	incl	%edx
	movl	%edx, tp(%rip)
	jmp	.L1125
.Lpat_name:
	cmpl	$1, %eax
	jne	.L1126
	movl	$88, %edi
	movq	%rsi, (%rsp)
	movl	%edx, 16(%rsp)
	call	aalloc
	movq	(%rsp), %rsi
	pxor	%xmm0, %xmm0
	movl	16(%rsp), %edx
	movl	$0, 84(%rax)
	movq	%rax, %rcx
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	cmpl	$1, (%rsi)
	movl	$2, (%rax)
	jne	.L1172
	movq	8(%rsi), %rax
	addl	$1, %edx
	movl	%edx, tp(%rip)
	movq	%rax, 16(%rcx)
.L1125:
	movq	%rcx, %rdi
	movl	%edx, 16(%rsp)
	call	surf_pat_record
	movq	%rax, %rdi
	call	surf_pat_ctor
	movq	%rax, %rcx
	movl	16(%rsp), %edx
	movl	tp(%rip), %edx
	movslq	%edx, %rax
	salq	$5, %rax
	movl	0(%rbp,%rax), %eax
	cmpl	$20, %eax
	je	.L1168
	cmpl	$29, %eax
	je	.L1168
	leaq	.LC127(%rip), %rdi
	movq	%rcx, (%rsp)
	call	match_id
	movl	tp(%rip), %edx
	movq	(%rsp), %rcx
	testb	%al, %al
	jne	.L1130
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	je	.L1168
	cmpl	$27, (%rax)
	jne	.Lsurf_arm_bad
	addl	$1, %edx
	movslq	%edx, %rax
	salq	$5, %rax
	addq	%rbp, %rax
	cmpl	$20, (%rax)
	jne	.Lsurf_arm_bad
	movl	%edx, tp(%rip)
	jmp	.L1168
.Lsurf_arm_bad:
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	%rbp, %rax
	movl	24(%rax), %esi
	leaq	.LC128(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1098:
	addl	$1, %eax
	movq	384(%rsp), %rbp
	movl	%eax, tp(%rip)
.L1097:
	call	parse_or
	movl	$3, 96(%rsp)
	movq	%rax, 112(%rsp)
.L1101:
	movdqa	96(%rsp), %xmm0
	movups	%xmm0, (%rbx)
	movdqa	112(%rsp), %xmm0
	movups	%xmm0, 16(%rbx)
	movdqa	128(%rsp), %xmm0
	movups	%xmm0, 32(%rbx)
	movdqa	144(%rsp), %xmm0
	movups	%xmm0, 48(%rbx)
	movdqa	160(%rsp), %xmm0
	movups	%xmm0, 64(%rbx)
	movdqa	176(%rsp), %xmm0
	movups	%xmm0, 80(%rbx)
	movdqa	192(%rsp), %xmm0
	movups	%xmm0, 96(%rbx)
	movdqa	208(%rsp), %xmm0
	movups	%xmm0, 112(%rbx)
	movq	360(%rsp), %rax
	subq	$0, %rax
	jne	.L1180
	movq	%rbx, %rdi
	call	mv_stmt
	movq	%rbx, %rax
	movq	376(%rsp), %rbx
	addq	$424, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1173:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1102:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1181
.Lsurf_while_u:
	call	parse_or
.L1107:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$5, 96(%rsp)
	call	parse_loop_into
	movq	384(%rsp), %rbp
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1181:
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.Lsurf_while_u
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1182
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1107
	.p2align 4,,10
	.p2align 3
.L1174:
	addl	$1, %eax
	movl	%eax, tp(%rip)
.L1109:
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, -32(%rcx,%rbp)
	je	.L1183
.Lsurf_if_u:
	movq	%r12, 392(%rsp)
	call	parse_or
.L1114:
	leaq	136(%rsp), %rsi
	leaq	128(%rsp), %rdi
	movq	%rax, 120(%rsp)
	movl	$4, 96(%rsp)
	call	parse_block_into
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$11, 0(%rbp,%rax)
	je	.L1184
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	leaq	.LC124(%rip), %rdi
	movq	120(%rsp), %rdx
	movq	192(%rsp), %r12
	movdqa	176(%rsp), %xmm1
	movl	200(%rsp), %ebp
	movl	%ecx, 56(%rsp)
	movdqa	208(%rsp), %xmm0
	movq	%rdx, 48(%rsp)
	movaps	%xmm2, 32(%rsp)
	movaps	%xmm1, 16(%rsp)
	movaps	%xmm0, (%rsp)
	call	match_id
	movdqa	(%rsp), %xmm0
	movq	48(%rsp), %rdx
	testb	%al, %al
	movdqa	16(%rsp), %xmm1
	movdqa	32(%rsp), %xmm2
	movl	56(%rsp), %ecx
	je	.L1117
.L1116:
	leaq	152(%rsp), %rsi
	leaq	144(%rsp), %rdi
	call	parse_block_into
	movl	96(%rsp), %ecx
	movdqu	104(%rsp), %xmm2
	movq	120(%rsp), %rdx
	movq	192(%rsp), %r12
	movdqa	176(%rsp), %xmm1
	movl	200(%rsp), %ebp
	movdqa	208(%rsp), %xmm0
.L1117:
	movq	%r12, 192(%rsp)
	movq	392(%rsp), %r12
	movl	%ebp, 200(%rsp)
	movq	384(%rsp), %rbp
	movl	%ecx, 96(%rsp)
	movq	%rdx, 120(%rsp)
	movups	%xmm2, 104(%rsp)
	movaps	%xmm1, 176(%rsp)
	movaps	%xmm0, 208(%rsp)
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1168:
	addl	$1, %edx
	movl	%edx, tp(%rip)
.L1130:
	movslq	%edx, %rdx
	movq	%rcx, (%rsp)
	salq	$5, %rdx
	cmpl	$6, 0(%rbp,%rdx)
	je	.L1185
	call	df_one
	movq	%rax, %rdx
	movl	%ecx, %r8d
	movq	(%rsp), %rcx
.L1133:
	movl	48(%rsp), %eax
	cmpl	%r12d, %eax
	jg	.L1134
	testl	%eax, %eax
	je	.L1157
	addl	%eax, %eax
	movl	%eax, 48(%rsp)
	cltq
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, (%rsp)
.L1135:
	movq	%r15, %rdi
	movl	%r8d, 68(%rsp)
	movq	%rcx, 56(%rsp)
	movq	%rdx, 32(%rsp)
	movq	%rsi, 16(%rsp)
	call	fe_realloc
	movq	16(%rsp), %rsi
	movq	%r14, %rdi
	movq	%rax, %r15
	call	fe_realloc
	movq	(%rsp), %rsi
	movq	%r13, %rdi
	movq	%rax, %r14
	call	fe_realloc
	movl	68(%rsp), %r8d
	movq	56(%rsp), %rcx
	movq	32(%rsp), %rdx
	movq	%rax, %r13
.L1134:
	movslq	tp(%rip), %rsi
	movq	%rdx, (%r14,%r12,8)
	movq	%rcx, (%r15,%r12,8)
	movq	%rsi, %rdx
	salq	$5, %rsi
	movl	%r8d, 0(%r13,%r12,4)
	addq	%rbp, %rsi
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	.L1136
	addq	$1, %r12
	jmp	.L1122
	.p2align 4,,10
	.p2align 3
.L1185:
	leaq	92(%rsp), %rsi
	leaq	224(%rsp), %rdi
	call	parse_block_into
	movl	92(%rsp), %r8d
	movq	(%rsp), %rcx
	movq	224(%rsp), %rdx
	jmp	.L1133
	.p2align 4,,10
	.p2align 3
.L1120:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	cmpl	$18, 0(%rbp,%rdx)
	je	.L1186
	leaq	.LC129(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1141
	movl	tp(%rip), %eax
.L1140:
	movslq	%eax, %rcx
	salq	$5, %rcx
	leaq	0(%rbp,%rcx), %rsi
	movl	(%rsi), %edi
	cmpl	$1, -32(%rbp,%rcx)
	je	.L1187
.Lsurf_for_u:
	cmpl	$1, %edi
	jne	.L1188
	leaq	32(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$19, %ecx
	jne	.Lsurf_for_in
	addl	$2, %eax
	movq	8(%rsi), %r12
	movl	%eax, tp(%rip)
	call	parse_or
	jmp	.L1146
.Lsurf_for_in:
	movq	8(%rsi), %r12
	addl	$1, %eax
	movl	%eax, tp(%rip)
	leaq	.LC130(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.Lsurf_for_inbad
	call	parse_or
	jmp	.L1146
.Lsurf_for_inbad:
	movslq	tp(%rip), %rax
	salq	$5, %rax
	addq	toks(%rip), %rax
	movq	%rax, %rdx
	jmp	.L1189
.L1146:
	leaq	168(%rsp), %rsi
	leaq	160(%rsp), %rdi
	movq	%r12, 208(%rsp)
	movl	$7, 96(%rsp)
	movq	%rax, 216(%rsp)
	call	parse_loop_into
	movq	384(%rsp), %rbp
	movq	392(%rsp), %r12
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1179:
	addl	$1, %edx
	movl	$88, %edi
	movq	%rsi, 16(%rsp)
	movl	%edx, tp(%rip)
	movl	%edx, (%rsp)
	call	aalloc
	movq	16(%rsp), %rsi
	pxor	%xmm0, %xmm0
	movl	(%rsp), %edx
	movl	$0, 84(%rax)
	movq	%rax, %rcx
	movl	$0, (%rax)
	movups	%xmm0, 4(%rax)
	movups	%xmm0, 20(%rax)
	movups	%xmm0, 36(%rax)
	movups	%xmm0, 52(%rax)
	movups	%xmm0, 68(%rax)
	movq	16(%rsi), %rax
	movq	%rax, 8(%rcx)
	jmp	.L1125
	.p2align 4,,10
	.p2align 3
.L1183:
	leaq	0(%rbp,%rcx), %rdx
	movl	(%rdx), %ecx
	cmpl	$4, %ecx
	jne	.Lsurf_if_u
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	movq	%r12, 392(%rsp)
	cmpl	$5, %esi
	jne	.L1171
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1114
	.p2align 4,,10
	.p2align 3
.L1157:
	movq	$16, (%rsp)
	movl	$32, %esi
	movl	$4, 48(%rsp)
	jmp	.L1135
	.p2align 4,,10
	.p2align 3
.L1141:
	leaq	.LC131(%rip), %rdi
	call	match_id
	movl	%eax, %esi
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	leaq	0(%rbp,%rax), %rcx
	movl	(%rcx), %r12d
	testb	%sil, %sil
	jne	.L1190
	cmpl	$1, %r12d
	jne	.L1152
	movl	32(%rbp,%rax), %eax
	leal	-27(%rax), %esi
	cmpl	$1, %esi
	jbe	.L1191
.L1152:
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	384(%rsp), %rbp
	movq	392(%rsp), %r12
	movq	%rax, 112(%rsp)
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1175:
	addl	$1, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	movl	%eax, tp(%rip)
	jmp	.L1119
	.p2align 4,,10
	.p2align 3
.L1184:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1116
	.p2align 4,,10
	.p2align 3
.L1136:
	leal	1(%r12), %eax
	movq	%rax, %r9
	leaq	0(,%rax,8), %rbp
	leaq	0(,%rax,4), %r12
.L1123:
	addl	$1, %edx
	movq	%rbp, %rdi
	movl	%r9d, 48(%rsp)
	movl	%edx, tp(%rip)
	call	aalloc
	movq	%rbp, %rdx
	movq	%r15, %rsi
	movq	%rax, %rdi
	movq	%rax, 16(%rsp)
	call	memcpy@PLT
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, (%rsp)
	call	memcpy@PLT
	movq	%r12, %rdi
	call	aalloc
	movq	%r12, %rdx
	movq	%r13, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	memcpy@PLT
	movq	%r15, %rdi
	call	fe_free
	movq	%r14, %rdi
	call	fe_free
	movq	%r13, %rdi
	call	fe_free
	movq	72(%rsp), %rax
	movq	16(%rsp), %r8
	movq	%rbp, 192(%rsp)
	movq	(%rsp), %rcx
	movl	48(%rsp), %r9d
	movl	$6, 96(%rsp)
	movq	%rax, 120(%rsp)
	movq	384(%rsp), %rbp
	movq	%r8, 176(%rsp)
	movq	392(%rsp), %r12
	movq	%rcx, 184(%rsp)
	movq	400(%rsp), %r13
	movl	%r9d, 200(%rsp)
	movq	408(%rsp), %r14
	movq	416(%rsp), %r15
	jmp	.L1101
	.p2align 4,,10
	.p2align 3
.L1186:
	addl	$1, %eax
	movl	%eax, tp(%rip)
	jmp	.L1140
	.p2align 4,,10
	.p2align 3
.L1187:
	cmpl	$4, %edi
	jne	.Lsurf_for_u
	leaq	32(%rbp,%rcx), %rdx
	cmpl	$1, (%rdx)
	jne	.L1193
	addl	$2, %eax
	leaq	.LC130(%rip), %rdi
	movq	8(%rdx), %r12
	movl	%eax, tp(%rip)
	call	match_id
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movslq	tp(%rip), %rdx
	movq	%rdx, %rcx
	salq	$5, %rdx
	addq	%rbp, %rdx
	movl	(%rdx), %esi
	cmpl	$5, %esi
	jne	.L1171
	addl	$1, %ecx
	movl	%ecx, tp(%rip)
	jmp	.L1146
.L1177:
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
	xorl	%r9d, %r9d
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	jmp	.L1123
.L1190:
	cmpl	$1, %r12d
	jne	.L1194
	leaq	32(%rbp,%rax), %rsi
	movl	(%rsi), %eax
	cmpl	$27, %eax
	jne	.L1195
	movq	8(%rcx), %rbp
	addl	$2, %edx
	movl	%edx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movq	%rbp, 104(%rsp)
	movq	392(%rsp), %r12
	movl	$1, 96(%rsp)
	movq	384(%rsp), %rbp
	movq	%rax, 112(%rsp)
	jmp	.L1101
.L1191:
	movq	8(%rcx), %rbp
	addl	$2, %edx
	cmpl	$28, %eax
	je	.L1154
	movl	$2, %r12d
.L1154:
	movl	%edx, tp(%rip)
	call	parse_or
	pushq	%rax
	call	surf_skip_ascribe
	popq	%rax
	movl	%r12d, 96(%rsp)
	movq	392(%rsp), %r12
	movq	%rbp, 104(%rsp)
	movq	384(%rsp), %rbp
	movq	%rax, 112(%rsp)
	jmp	.L1101
.L1180:
	movq	%rbp, 384(%rsp)
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	abort@PLT
.L1169:
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	movl	$4, %edx
	leaq	.LC112(%rip), %rdi
	movq	%r12, 392(%rsp)
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1188:
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
.L1172:
	movl	24(%rsi), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1182:
	movq	%r12, 392(%rsp)
.L1171:
	movl	24(%rdx), %eax
	movl	%esi, %ecx
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, %esi
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1126:
	movl	24(%rsi), %esi
	leaq	.LC126(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1178:
	movl	24(%rsi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
.L1195:
	addl	$1, %edx
	movl	24(%rsi), %esi
	movl	%eax, %ecx
	leaq	.LC112(%rip), %rdi
	movl	%edx, tp(%rip)
	xorl	%eax, %eax
	movl	$27, %edx
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1194:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1193:
	addl	$1, %eax
	movl	24(%rdx), %esi
	leaq	.LC105(%rip), %rdi
	movq	%r13, 400(%rsp)
	movl	%eax, tp(%rip)
	xorl	%eax, %eax
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1192:
	movl	24(%rsi), %esi
	movl	%edi, %ecx
	movl	$4, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1189:
	movl	24(%rdx), %esi
	movq	%rdx, %rax			/* which one it is */
	subq	toks(%rip), %rax
	shrq	$5, %rax
	leaq	.LC112(%rip), %rdi
	movl	$19, %edx
	movl	%eax, tp(%rip)
	xorl	%eax, %eax
	movq	%r13, 400(%rsp)
	movq	%r14, 408(%rsp)
	movq	%r15, 416(%rsp)
	call	die
.L1176:
	movl	24(%rsi), %esi
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	parse_one_stmt, .-parse_one_stmt
	.p2align 4
	.globl	parse_block_into
	.type	parse_block_into, @function
parse_block_into:
	subq	$88, %rsp
	movslq	tp(%rip), %rax
	movq	%r12, 56(%rsp)
	movq	toks(%rip), %r12
	movq	%r15, 80(%rsp)
	movq	%rdi, 8(%rsp)
	movq	$0, %r15
	movq	%r15, 24(%rsp)
	movq	%rsi, %r15
	movq	%rax, %rsi
	salq	$5, %rax
	leaq	(%r12,%rax), %rdx
	movl	(%rdx), %ecx
	movq	%rbx, 40(%rsp)
	movq	%rbp, 48(%rsp)
	movq	%r13, 64(%rsp)
	movl	df_n(%rip), %edi		/* the defers before this block: defer.S */
	movl	%edi, 16(%rsp)
	cmpl	$6, %ecx
	jne	.L1213
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	movl	(%rdi), %eax
	movl	%esi, tp(%rip)
	xorl	%ebx, %ebx
	cmpl	$7, %eax
	je	.L1199
	movq	%r14, 72(%rsp)
	testl	%eax, %eax
	je	.L1202
	xorl	%ebx, %ebx
	movl	$1024, %esi
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	movq	%rbx, %rdi
	movl	$8, %ebp
	call	fe_realloc
	movq	%rax, %rbx
.L1204:
	movq	%r14, %rdi
	salq	$7, %rdi
	addq	%rbx, %rdi
	movl	df_np(%rip), %eax
	movl	%eax, 32(%rsp)
	call	parse_stmt_at
	movl	32(%rsp), %ecx			/* some go before it */
	cmpl	df_np(%rip), %ecx
	je	0f
	movq	%rbx, %rdi
	movl	%r14d, %esi
	movl	%ebp, %edx
	call	df_spread
	movq	%rax, %rbx
	movl	%edx, %ebp
	addl	%ecx, %r14d
	movl	%r14d, %r13d
0:	movslq	tp(%rip), %rax
	movq	%rax, %rsi
	salq	$5, %rax
	leaq	(%r12,%rax), %rdi
	movl	(%rdi), %ecx
	cmpl	$12, %ecx
	je	.L1214
	cmpl	$7, %ecx
	je	.L1201
.L1215:
	testl	%ecx, %ecx
	je	.L1202
	addq	$1, %r14
	movl	%r14d, %r13d
	cmpl	%r14d, %ebp
	jg	.L1204
	leal	(%rbp,%rbp), %esi
	movq	%rbx, %rdi
	movq	%rsi, %rbp
	salq	$7, %rsi
	call	fe_realloc
	movq	%rax, %rbx
	jmp	.L1204
	.p2align 4,,10
	.p2align 3
.L1214:
	leaq	32(%r12,%rax), %rdi
	addl	$1, %esi
	movl	(%rdi), %ecx
	movl	%esi, tp(%rip)
	cmpl	$7, %ecx
	jne	.L1215
.L1201:
	movl	16(%rsp), %ecx
	cmpl	df_n(%rip), %ecx
	je	0f
	movq	%rbx, %rdi
	movl	%r13d, %esi
	movl	%ebp, %edx
	call	df_end
	movq	%rax, %rbx
	addl	%ecx, %r13d
	movslq	tp(%rip), %rsi
0:	leal	1(%r13), %ebp
	movq	72(%rsp), %r14
	movq	%rbp, %r13
	salq	$7, %rbp
.L1199:
	addl	$1, %esi
	movq	%rbp, %rdi
	movl	%esi, tp(%rip)
	call	aalloc
	movq	8(%rsp), %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, (%rdx)
	movq	%rbp, %rdx
	call	memcpy@PLT
	movl	%r13d, (%r15)
	movq	24(%rsp), %rax
	subq	$0, %rax
	jne	.L1216
	movq	48(%rsp), %rbp
	movq	64(%rsp), %r13
	movq	%rbx, %rdi
	movq	56(%rsp), %r12
	movq	40(%rsp), %rbx
	movq	80(%rsp), %r15
	addq	$88, %rsp
	jmp	fe_free
.L1213:
	movl	24(%rdx), %esi
	leaq	.LC112(%rip), %rdi
	movl	$6, %edx
	xorl	%eax, %eax
	movq	%r14, 72(%rsp)
	call	die
.L1216:
	movq	%r14, 72(%rsp)
	call	abort@PLT
.L1202:
	movl	24(%rdi), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
	.size	parse_block_into, .-parse_block_into
	.section	.rodata.str1.1
.LC132:
	.string	"net"
.LC133:
	.string	"post"
.LC134:
	.string	"fuel"
.LC135:
	.string	"line %d: @fuel{..} takes a number that is written there"
.LC136:
	.string	"line %d: bad contract: @pre{..} and @post{..} take one condition, and @fuel{..} one number"
.LC137:
	.string	"pre"
	.text
	.p2align 4
	.type	parse_fn, @function
parse_fn:
	pushq	%r15
	pxor	%xmm0, %xmm0
	pushq	%r14
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	pushq	%rbx
	subq	$184, %rsp
	movslq	tp(%rip), %rdx
	movq	toks(%rip), %r13
	movq	$0, %rax
	movq	%rax, 168(%rsp)
	xorl	%eax, %eax
	movq	cur_mod(%rip), %rax
	movaps	%xmm0, 80(%rsp)
	movaps	%xmm0, 96(%rsp)
	movq	%rax, 64(%rsp)
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	0(%r13,%rdx), %rcx
	movb	%dil, 80(%rsp)
	movaps	%xmm0, 112(%rsp)
	movaps	%xmm0, 128(%rsp)
	movaps	%xmm0, 144(%rsp)
	cmpl	$1, (%rcx)
	jne	.L1226
	movq	8(%rcx), %rcx
	leal	1(%rax), %esi
	movl	%esi, tp(%rip)
	leaq	32(%r13,%rdx), %rsi
	movq	%rcx, 72(%rsp)
	movq	%rcx, %rdi
	call	surf_fn_after_name
	movq	%rax, 72(%rsp)
	call	rk_head
	movslq	tp(%rip), %rax
	salq	$5, %rax
	leaq	(%r13,%rax), %rsi
	movl	(%rsi), %ecx
	cmpl	$4, %ecx
	jne	.L1273
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rdx
	leaq	32(%r13,%rdx), %rcx
	addl	$1, %eax
	movl	(%rcx), %edx
	movl	%eax, tp(%rip)
	cmpl	$5, %edx
	je	.L1255
	cmpl	$1, %edx
	jne	.L1226
	xorl	%r14d, %r14d
	xorl	%ebp, %ebp
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1221:
	leal	1(%rax), %edi
	movslq	%edi, %rdx
	salq	$5, %rdx
	addq	%r13, %rdx
	movl	(%rdx), %esi
	cmpl	$11, %esi
	jne	.L1274
	addl	$2, %eax
	movq	8(%rcx), %r12
	movl	%eax, tp(%rip)
	call	parse_ty
	movl	%eax, %r15d
	call	rk_decl
	movl	%r15d, %eax
	cmpl	%r14d, %ebp
	jg	.L1223
	testl	%ebp, %ebp
	je	.L1257
	leal	(%rbp,%rbp), %esi
	movq	%rsi, %rbp
	salq	$4, %rsi
.L1224:
	movq	%rbx, %rdi
	call	fe_realloc
	movq	%rax, %rbx
.L1223:
	movslq	tp(%rip), %rdx
	movq	%r14, %rax
	pxor	%xmm0, %xmm0
	salq	$4, %rax
	movups	%xmm0, (%rbx,%rax)
	movq	%r12, (%rbx,%rax)
	movl	%r15d, 8(%rbx,%rax)
	movl	ty_in(%rip), %ecx		/* of what, when it is a list: opt.S */
	movl	%ecx, 12(%rbx,%rax)
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	0(%r13,%rdx), %rsi
	movl	(%rsi), %ecx
	cmpl	$10, %ecx
	je	.L1275
	cmpl	$5, %ecx
	jne	.L1276
	leal	1(%r14), %ebp
	movq	%rbp, %r14
	salq	$4, %rbp
.L1220:
	leal	1(%rax), %r12d
	movslq	%r12d, %r15
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	cmpl	$20, %edx
	je	.L1228
	cmpl	$29, %edx
	je	.L1228
	movl	%r12d, tp(%rip)
.L1229:
	subl	$33, %edx
	cmpl	$1, %edx
	jbe	.L1277
.L1230:
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	movq	%rbx, %rsi
	movq	%rax, %rdi
	movq	%rax, 88(%rsp)
	call	memcpy@PLT
	movq	%rbx, %rdi
	movl	%r14d, 96(%rsp)
	call	fe_free
	movq	$1000000, 128(%rsp)
	cmpl	$14, (%r15)
	je	.L1238
.L1239:
	leaq	144(%rsp), %rdi
	leaq	152(%rsp), %rsi
	call	parse_fn_into
	movl	fn_cap(%rip), %eax
	movq	88(%rsp), %r8
	movslq	nfns(%rip), %rdx
	movdqa	64(%rsp), %xmm1
	movzbl	80(%rsp), %r9d
	movzwl	104(%rsp), %r15d
	movzbl	106(%rsp), %r14d
	movq	96(%rsp), %rcx
	movdqa	112(%rsp), %xmm0
	movq	128(%rsp), %r13
	movzbl	136(%rsp), %r12d
	movq	144(%rsp), %rbp
	movl	152(%rsp), %ebx
	movq	fns(%rip), %rdi
	cmpl	%eax, %edx
	jl	.L1252
	testl	%eax, %eax
	je	.L1258
	addl	%eax, %eax
	movslq	%eax, %rsi
	leaq	(%rsi,%rsi,2), %rsi
	salq	$5, %rsi
.L1253:
	movl	%edx, 44(%rsp)
	movq	%rcx, 32(%rsp)
	movb	%r9b, 43(%rsp)
	movq	%r8, 8(%rsp)
	movaps	%xmm0, 48(%rsp)
	movaps	%xmm1, 16(%rsp)
	movl	%eax, fn_cap(%rip)
	call	fe_realloc
	movdqa	48(%rsp), %xmm0
	movslq	44(%rsp), %rdx
	movq	%rax, fns(%rip)
	movdqa	16(%rsp), %xmm1
	movq	%rax, %rdi
	movq	32(%rsp), %rcx
	movzbl	43(%rsp), %r9d
	movq	8(%rsp), %r8
.L1252:
	/* F-HOT-01: replace stmts of existing fn by name when hot_fn_replace≠0 */
	cmpl	$0, hot_fn_replace(%rip)
	je	.L1252_append
	subq	$48, %rsp
	movaps	%xmm1, (%rsp)
	movq	%r8, 16(%rsp)
	movq	%rcx, 24(%rsp)
	movl	%r9d, 32(%rsp)
	movq	(%rsp), %rdi			/* the one of that module, with that name */
	movq	8(%rsp), %rsi
	call	mod_hot_at
	movl	32(%rsp), %r9d
	movq	24(%rsp), %rcx
	movq	16(%rsp), %r8
	movdqa	(%rsp), %xmm1
	movdqa	112+48(%rsp), %xmm0
	addq	$48, %rsp
	movq	fns(%rip), %rdi
	movslq	nfns(%rip), %rdx
	testl	%eax, %eax
	js	.L1252_append
	movslq	%eax, %rdx
	leaq	(%rdx,%rdx,2), %rdx
	salq	$5, %rdx
	jmp	.L1252_there
.L1252_append:
	leal	1(%rdx), %eax
	leaq	(%rdx,%rdx,2), %rdx
	salq	$5, %rdx
	movl	%eax, nfns(%rip)
.L1252_there:
	movb	%r9b, 16(%rdi,%rdx)
	movq	%r8, 24(%rdi,%rdx)
	movq	%rcx, 32(%rdi,%rdx)
	movw	%r15w, 40(%rdi,%rdx)
	movb	%r14b, 42(%rdi,%rdx)
	movzbl	107(%rsp), %eax
	movb	%al, 43(%rdi,%rdx)
	movzbl	108(%rsp), %eax
	movb	%al, 44(%rdi,%rdx)
	movzbl	109(%rsp), %eax
	movb	%al, 45(%rdi,%rdx)
	movq	%r13, 64(%rdi,%rdx)
	movb	%r12b, 72(%rdi,%rdx)
	movq	%rbp, 80(%rdi,%rdx)
	movl	%ebx, 88(%rdi,%rdx)
	movups	%xmm1, (%rdi,%rdx)
	movups	%xmm0, 48(%rdi,%rdx)
.L1252_done:
	call	rk_fn_end
	movq	168(%rsp), %rax
	subq	$0, %rax
	jne	.L1278
	addq	$184, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1275:
	addl	$1, %eax
	leaq	32(%r13,%rdx), %rcx
	addq	$1, %r14
	movl	%eax, tp(%rip)
	cmpl	$1, (%rcx)
	je	.L1221
.L1226:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1257:
	movl	$64, %esi
	movl	$4, %ebp
	jmp	.L1224
	.p2align 4,,10
	.p2align 3
.L1279:
	leaq	.LC133(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1243
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1269
	movl	%eax, 160(%rsp)
	call	parse_or
	movq	%rax, %rdx
	movl	160(%rsp), %edi
	movq	%rdx, 144(%rsp)
	call	surf_contract_close
	movq	144(%rsp), %rdx
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	movq	%rdx, 120(%rsp)
.L1242:
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	cmpl	$14, 0(%r13,%rax)
	jne	.L1239
.L1238:
	addl	$1, %r12d
	leaq	.LC137(%rip), %rdi
	movl	%r12d, tp(%rip)
	call	match_id
	testb	%al, %al
	je	.L1279
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%r13, %rax
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1269
	movl	%eax, 160(%rsp)
	call	parse_or
	movq	%rax, %rdx
	movl	160(%rsp), %edi
	movq	%rdx, 152(%rsp)
	call	surf_contract_close
	movq	152(%rsp), %rdx
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	movq	%rdx, 112(%rsp)
	jmp	.L1242
	.p2align 4,,10
	.p2align 3
.L1277:
	addl	$1, %r12d
	movslq	%r12d, %rax
	movl	%r12d, tp(%rip)
	salq	$5, %rax
	leaq	0(%r13,%rax), %r15
	cmpl	$1, (%r15)
	jne	.L1230
	movq	8(%r15), %rdi
	leaq	64(%r13,%rax), %rdx
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	jne	.L1232
	.p2align 4
	.p2align 3
.L1280:
	cmpb	$111, 1(%rdi)
	jne	.L1232
	cmpb	$0, 2(%rdi)
	jne	.L1232
	movb	$1, 104(%rsp)
.L1233:
	movq	%rdx, %r15
	cmpl	$10, -32(%rdx)
	je	.L1236
	addl	$1, %r12d
	subq	$32, %r15
	movl	%r12d, tp(%rip)
	jmp	.L1230
	.p2align 4,,10
	.p2align 3
.L1236:
	addl	$2, %r12d
	addq	$64, %rdx
	movl	%r12d, tp(%rip)
	cmpl	$1, -64(%rdx)
	jne	.L1230
	movq	8(%r15), %rdi
	movzbl	(%rdi), %eax
	cmpl	$105, %eax
	je	.L1280
.L1232:
	cmpl	$102, %eax
	jne	.L1235
	cmpb	$115, 1(%rdi)
	jne	.L1235
	cmpb	$0, 2(%rdi)
	jne	.L1235
	movb	$1, 105(%rsp)
	jmp	.L1233
	.p2align 4,,10
	.p2align 3
.L1235:
	leaq	.LC132(%rip), %rsi
	movq	%rdi, (%rsp)
	movq	%rdx, 8(%rsp)
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1235b
	movb	$1, 106(%rsp)
	jmp	.L1233
.L1235b:
	movq	(%rsp), %rdi
	leaq	.LCxc_eff(%rip), %rsi
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1235c
	movb	$1, 107(%rsp)
	jmp	.L1233
.L1235c:
	movq	(%rsp), %rdi
	leaq	.LCtui_eff(%rip), %rsi
	call	qcmp
	movq	8(%rsp), %rdx
	testl	%eax, %eax
	jne	.L1235d
	movb	$1, 108(%rsp)
	jmp	.L1233
.L1235d:
	movq	(%rsp), %rdi			/* one that a function only says, or no effect */
	movl	-40(%rdx), %esi
	call	surf_effect
	movq	8(%rsp), %rdx
	orb	%al, 109(%rsp)			/* 1 it was ffi */
	jmp	.L1233
	.p2align 4,,10
	.p2align 3
.L1228:
	addl	$2, %eax
	movl	%eax, tp(%rip)
	call	parse_ty
	movslq	tp(%rip), %r15
	movl	%eax, 100(%rsp)
	movq	rk_ty(%rip), %rax		/* what it gives */
	movq	%rax, rk_give(%rip)
	movq	%r15, %r12
	salq	$5, %r15
	addq	%r13, %r15
	movl	(%r15), %edx
	jmp	.L1229
	.p2align 4,,10
	.p2align 3
.L1255:
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	jmp	.L1220
	.p2align 4,,10
	.p2align 3
.L1258:
	movl	$3072, %esi
	movl	$32, %eax
	jmp	.L1253
	.p2align 4,,10
	.p2align 3
.L1243:
	leaq	.LC134(%rip), %rdi
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %r12
	salq	$5, %rax
	leaq	0(%r13,%rax), %rdx
	testb	%cl, %cl
	je	.L1246
	call	surf_contract_open
	testl	%eax, %eax
	je	.L1281
	movl	%eax, 160(%rsp)
	call	surf_tok
	cmpl	$2, (%rax)
	jne	.L1282
	movq	16(%rax), %rdx
	movb	$1, 136(%rsp)
	movq	%rdx, 128(%rsp)
	addl	$1, tp(%rip)
	movl	160(%rsp), %edi
	call	surf_contract_close
	testl	%eax, %eax
	je	.L1271
	movslq	tp(%rip), %r12
	jmp	.L1242
.L1274:
	movl	24(%rdx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC112(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1276:
	movl	24(%rsi), %esi
	movl	$5, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1273:
	movl	24(%rsi), %esi
	movl	$4, %edx
	leaq	.LC112(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1278:
	call	abort@PLT
.L1246:
.L1281:
.L1269:						/* no { after @pre, @post or @fuel, or its } is not there */
.L1271:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.LC136(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1282:
	call	surf_tok
	movl	24(%rax), %esi
	leaq	.LC135(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	parse_fn, .-parse_fn
	.section	.rodata.str1.1
.LC138:
	.string	""
.LC139:
	.string	"_"
.LC140:
	.string	"m"
.LC141:
	.string	"module"
.LC142:
	.string	"i"
.LC143:
	.string	"import"
.LC144:
	.string	"r"
.LC145:
	.string	"record"
.LC146:
	.string	"e"
.LC147:
	.string	"enum"
.LC148:
	.string	"f"
.LC149:
	.string	"pub"
.LC150:
	.string	"\001f"
.LC151:
	.string	"fn"
	.section	.rodata.str1.8
	.align 8
.LC152:
	.string	"\001t"
	.section	.rodata
.Lcg_drop:	.string	"\001d"
.Lcg_slash:	.string	"\001s"
.Lcg_w0:	.string	"module"
.Lcg_w1:	.string	"fn"
.Lcg_w2:	.string	"import"
.Lcg_w4:	.string	"record"
.Lcg_w5:	.string	"enum"
.Lcg_w6:	.string	"let"
.Lcg_w7:	.string	"if"
.Lcg_w8:	.string	"else"
.Lcg_w9:	.string	"while"
.Lcg_w10:	.string	"match"
.Lcg_w11:	.string	"for"
.Lcg_w12:	.string	"return"
.Lcg_w13:	.string	"Unit"
.Lcg_w14:	.string	"Int"
.Lcg_w15:	.string	"Str"
.Lcg_w16:	.string	"Bool"
.Lcg_w17:	.string	"Float"
.Lcg_w18:	.string	"List"
.Lcg_m:	.string	"m"
.Lcg_f:	.string	"f"
.Lcg_i:	.string	"i"
.Lcg_r:	.string	"r"
.Lcg_e:	.string	"e"
	.align 8
.Lcg_words:
	.quad	.Lcg_w0, .Lcg_w1, .Lcg_w2, .Lcg_w4, .Lcg_w5
	.quad	.Lcg_w6, .Lcg_w7, .Lcg_w8, .Lcg_w9, .Lcg_w10, .Lcg_w11
	.quad	.Lcg_w12, .Lcg_w13, .Lcg_w14, .Lcg_w15, .Lcg_w16, .Lcg_w17
	.quad	.Lcg_w18, 0
	.text
/* the letters that begin those words > cg_bits */
	.local	cg_bits
	.comm	cg_bits, 4, 4
.Lcg_first:
	leaq	.Lcg_words(%rip), %r8
	xorl	%r10d, %r10d
1:	movq	(%r8), %rsi
	addq	$8, %r8
	testq	%rsi, %rsi
	je	2f
	movzbl	(%rsi), %eax
	btsl	%eax, %r10d
	jmp	1b
2:	movl	%r10d, cg_bits(%rip)
	ret
	.type	compact_only_gate, @function
compact_only_gate:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	toks(%rip), %r12
	movl	tok_n(%rip), %r13d
	call	.Lcg_first
	xorl	%ebx, %ebx
.Lcg:
	cmpl	%r13d, %ebx
	jge	.Lcg_done
	movslq	%ebx, %rax
	salq	$5, %rax
	leaq	(%r12,%rax), %r14
	movl	(%r14), %edx
	cmpl	$29, %edx
	je	.Lcg_bad
	cmpl	$34, %edx
	je	.Lcg_bad
	cmpl	$27, %edx
	jne	.Lcg_id
	leal	1(%ebx), %eax
	cmpl	%r13d, %eax
	jge	.Lcg_next
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$20, (%r12,%rcx)
	je	.Lcg_bad
	jmp	.Lcg_next
.Lcg_id:
	cmpl	$1, %edx
	jne	.Lcg_next
	movq	8(%r14), %rdi
	testq	%rdi, %rdi
	je	.Lcg_next
	movzbl	(%rdi), %eax
	movl	cg_bits(%rip), %ecx
	btl	%eax, %ecx			/* a letter that begins none of them: nearly always (the low five bits of it) */
	jnc	.Lcg_item
	leaq	.Lcg_words(%rip), %r8
.Lcg_w:
	movq	(%r8), %rsi
	testq	%rsi, %rsi
	je	.Lcg_item
	addq	$8, %r8
	cmpb	(%rsi), %al			/* nearly always the first letter tells */
	jne	.Lcg_w
	subq	$8, %r8
	pushq	%r8
	call	qcmp
	popq	%r8
	testl	%eax, %eax
	je	.Lcg_bad
	movq	8(%r14), %rdi
	addq	$8, %r8
	movzbl	(%rdi), %eax
	jmp	.Lcg_w
.Lcg_item:
	cmpb	$0, 1(%rdi)			/* the names of items have one letter */
	jne	.Lcg_next
	movq	8(%r14), %rdi
	leaq	.Lcg_m(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_need
	movq	8(%r14), %rdi
	leaq	.Lcg_i(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_need
	movq	8(%r14), %rdi
	leaq	.Lcg_f(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_pub
	movq	8(%r14), %rdi
	leaq	.Lcg_r(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	jne	.Lcg_pub
	movq	8(%r14), %rdi
	leaq	.Lcg_e(%rip), %rsi
	call	.Lcg_eq
	testl	%eax, %eax
	je	.Lcg_next
.Lcg_pub:
	testl	%ebx, %ebx
	je	.Lcg_need
	leal	-1(%ebx), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$13, (%r12,%rcx)
	je	.Lcg_need
	# bare f/r/e still an item keyword in this dialect
	jmp	.Lcg_need
.Lcg_need:
	/* #533: an item keyword is first on its line (or follows the `.` of a private item);
	   a variable named i / m / f / r / e at the end of a line must not swallow the next line */
	testl	%ebx, %ebx
	je	.Lcg_need2
	leal	-1(%ebx), %eax
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$13, (%r12,%rcx)
	jne	1f
	testq	%rcx, %rcx			/* the dot is the first on its line, or it is a field: p.f */
	je	.Lcg_need2
	movl	24-32(%r12,%rcx), %eax
	cmpl	24(%r12,%rcx), %eax
	jge	.Lcg_next
	jmp	.Lcg_need2
1:	movl	24(%r12,%rcx), %eax
	cmpl	24(%r14), %eax
	jge	.Lcg_next
.Lcg_need2:
	leal	1(%ebx), %eax
	cmpl	%r13d, %eax
	jge	.Lcg_next
	movslq	%eax, %rcx
	salq	$5, %rcx
	cmpl	$1, (%r12,%rcx)
	jne	.Lcg_next
	movl	%ebx, tp(%rip)
	movl	24(%r14), %esi
	leaq	.Lcg_slash(%rip), %rdi
	call	mist_word
	jmp	.Lcg_next
.Lcg_bad:
	movl	%ebx, tp(%rip)
	movl	24(%r14), %esi
	leaq	.Lcg_drop(%rip), %rdi
	call	mist_word
.Lcg_next:
	addl	$1, %ebx
	jmp	.Lcg
.Lcg_done:
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	compact_only_gate, .-compact_only_gate

	.type	.Lcg_eq, @function
.Lcg_eq:
	subq	$8, %rsp
	call	qcmp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	addq	$8, %rsp
	ret

	.p2align 4
/* rdi the text of a file > eax 1 when it is in the easy form (docs/EASY.md): its first line of code does not begin with m/ i/ f/ .f/ v/ r/ or e/, as is() of
 * std/from_easy.lyn says. rdi stays */
	.globl	easy_is
	.type	easy_is, @function
easy_is:
	movq	%rdi, %r8
1:	movzbl	(%r8), %ecx
	incq	%r8
	testb	%cl, %cl
	je	.Lei_no
	cmpb	$32, %cl
	jbe	1b
	movzbl	(%r8), %edx
	cmpb	$'#', %cl
	jne	2f
	cmpb	$'!', %dl
	je	3f
2:	cmpb	$'/', %cl
	jne	4f
	cmpb	$'/', %dl
	jne	.Lei_yes
3:	movzbl	(%r8), %ecx
	testb	%cl, %cl
	je	.Lei_no
	incq	%r8
	cmpb	$10, %cl
	jne	3b
	jmp	1b
4:	cmpb	$'.', %cl
	jne	5f
	movl	%edx, %ecx
	incq	%r8
	movzbl	(%r8), %edx
5:	cmpb	$'/', %dl
	jne	.Lei_yes
	leaq	ei_marks(%rip), %rsi
6:	movzbl	(%rsi), %edx
	incq	%rsi
	cmpb	%cl, %dl
	je	.Lei_no
	testb	%dl, %dl
	jne	6b
.Lei_yes:
	movl	$1, %eax
	ret
.Lei_no:
	xorl	%eax, %eax
	ret
	.size	easy_is, .-easy_is
/* rdi the text of a file > rax the same, or, when it is easy, the compact one, which tools/cmd/compact.lyn makes of it. A mistake was told there already */
	.type	easy_in, @function
easy_in:
	movl	$0, easy_on(%rip)
	call	easy_is
	testl	%eax, %eax
	jne	.Lei_easy
	movq	%rdi, %rax
	ret
.Lei_easy:
	pushq	%rbx
	subq	$32, %rsp
	movq	%rdi, %rbx
	leaq	ei_tool(%rip), %rax
	movq	%rax, (%rsp)
	leaq	ei_how(%rip), %rax
	movq	%rax, 8(%rsp)
	movq	cur_src_path(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
	call	tx_mem
	movq	%rbx, %rsi
	movl	%eax, %ebx
	movl	%eax, %edi
	call	tx_feed
	movq	%rsp, %rdi
	movl	%ebx, %esi
	movl	$-1, %edx
	call	tx_run
	testq	%rax, %rax
	je	7f
	testl	%ecx, %ecx
	jne	7f
	movq	%rax, (%rsp)			/* where the texts of the files are: an image has to find it */
	movq	%rdx, 8(%rsp)
	leaq	8(%rdx), %rdi
	call	fe_malloc
	movq	%rax, %rbx
	movq	%rax, %rdi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	incq	%rdx
	call	memcpy@PLT
	movq	(%rsp), %rdi
	call	free@PLT
	movq	cmd_path(%rip), %rdi		/* a command, or what --aot makes: prune.S looks at this text and not at the file */
	testq	%rdi, %rdi
	je	1f
	movq	cur_src_path(%rip), %rsi
	call	mod_path
	testl	%eax, %eax
	jne	1f
	movq	%rbx, pr_easy(%rip)
1:	movq	%rbx, %rax
	movl	$1, easy_on(%rip)
	addq	$32, %rsp
	popq	%rbx
	ret
7:	movl	$1, %edi
	call	exit@PLT
	.size	easy_in, .-easy_in
	.section	.rodata.str1.1
ei_marks:
	.string	"mifrev"
ei_tool:
	.string	"\001tools/cmd/compact.lyn"
ei_how:
	.string	"--lines"
	.local	easy_on
	.comm	easy_on,4,4
	.text

	.p2align 4
	.type	parse_file_buf.isra.0, @function
parse_file_buf.isra.0:
	subq	$88, %rsp
	call	easy_in
	movq	%rax, %rdi
	movq	%rdi, src(%rip)
	cmpw	$0x2123, (%rdi)			/* "#!", the line that makes a file a program, */
	jne	.Lno_hashbang
	movw	$0x2f2f, (%rdi)			/* is a comment for us */
.Lno_hashbang:
	movq	%rbx, 40(%rsp)
	movq	%rbp, 48(%rsp)
	movq	%r12, 56(%rsp)
	movq	%r13, 64(%rsp)
	movq	%r14, 72(%rsp)
	movq	%r15, 80(%rsp)
	leaq	.L1360(%rip), %rax		/* its pieces are not known: nothing more of this file */
	movq	%rax, mist_go(%rip)
	movq	%rsp, mist_syn(%rip)
	movq	$0, mist_words(%rip)
	movl	$-1, mist_item(%rip)
	call	strlen@PLT
	movq	$0, src_i(%rip)
	movq	%rax, src_n(%rip)
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movl	$0, tp(%rip)
	call	lex_all
	call	syn_text
	call	words_all
	call	compact_only_gate
	call	surf_deep
	call	mv_all				/* v/name:I=0: values.S */
	movl	$0, tp(%rip)
	leaq	.LC139(%rip), %rax
	leaq	.LC140(%rip), %rdi
	movq	%rax, cur_mod(%rip)
	call	match_id
	movq	toks(%rip), %rbx
	testb	%al, %al
	jne	.L1284
	leaq	.LC141(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1285
.L1284:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1355
.L1286:
	cmpl	$1, %esi
	jne	.L1356
	movq	8(%rcx), %rdi
	addl	$1, %eax
	movl	%eax, tp(%rip)
	call	mod_new				/* its name, or another one when somebody has it */
	movq	%rax, cur_mod(%rip)
	movslq	tp(%rip), %rax
.L1288:
	cltq
	salq	$5, %rax
	movl	(%rbx,%rax), %edx
	testl	%edx, %edx
	je	.L1360
	jmp	.L1335
	.p2align 4,,10
	.p2align 3
.L1290:
	leaq	.LC144(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1298
	leaq	.LC145(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1298
	leaq	.LC146(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1311
	leaq	.LC147(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1311
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$13, (%rbx,%rax)
	je	.L1357
	leaq	.LC149(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1358
	leaq	.LC148(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1331
	leaq	.LC151(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1332
.L1331:
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1359
.L1333:
	xorl	%edi, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	.p2align 4
	.p2align 3
.L1294:
	movq	toks(%rip), %rbx
	movslq	%r15d, %rax
	salq	$5, %rax
	movl	(%rbx,%rax), %eax
	testl	%eax, %eax
	je	.L1360
.L1335:
	leaq	.Lsyn_go(%rip), %rax
	movq	%rax, mist_go(%rip)
	movq	%rsp, mist_syn(%rip)
	movl	tp(%rip), %eax
	movl	%eax, 32(%rsp)
	movl	%eax, mist_item(%rip)
	leaq	.LC142(%rip), %rdi
	call	match_id
	testb	%al, %al
	jne	.L1289
	leaq	.LC143(%rip), %rdi
	call	match_id
	testb	%al, %al
	je	.L1290
.L1289:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1361
.L1291:
	cmpl	$1, %esi
	jne	.L1351
	leal	1(%rax), %esi
	movslq	%esi, %rdx
	salq	$5, %rdx
	cmpl	$13, (%rbx,%rdx)
	jne	.Lsurf_imp_plain
	movl	%eax, %edi
	movq	%rcx, 8(%rsp)
	movl	%esi, 16(%rsp)
	call	surf_import_item
	movq	8(%rsp), %rcx
	movl	16(%rsp), %esi
	testl	%eax, %eax
	je	.L1293
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1297
.Lsurf_imp_plain:
	movl	%esi, tp(%rip)
	movq	8(%rcx), %rdi
.L1297:
	call	import_module
	movl	tp(%rip), %r15d
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1298:
	movslq	tp(%rip), %rdx
	movq	%rdx, %rax
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$33, %esi
	je	.L1362
.L1300:
	call	surf_ty_args
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rcx
	movl	(%rcx), %esi
	cmpl	$1, %esi
	jne	.L1351
	movq	%rcx, 8(%rsp)
	leal	1(%rax), %r8d
	movl	%r8d, tp(%rip)
	call	surf_ty_args
	call	rk_head
	movq	8(%rsp), %rcx
	movq	toks(%rip), %rbx
	movslq	tp(%rip), %rdx
	movq	%rdx, %r8
	salq	$5, %rdx
	leaq	(%rbx,%rdx), %rdi
	movl	(%rdi), %esi
	cmpl	$6, %esi
	jne	.L1363
	movslq	tp(%rip), %rax
	subl	$1, %eax
	leaq	32(%rbx,%rdx), %rdx
	movq	8(%rcx), %rdi
	addl	$2, %eax
	movl	(%rdx), %ecx
	movl	%eax, tp(%rip)
	movq	%rdi, 24(%rsp)
	cmpl	$7, %ecx
	je	.L1364
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	jmp	.L1303
	.p2align 4,,10
	.p2align 3
.L1367:
	addl	%r13d, %r13d
	movslq	%r13d, %rax
	leaq	0(,%rax,8), %rsi
	salq	$2, %rax
	movq	%rax, 8(%rsp)
.L1308:
	movq	%r12, %rdi
	movl	%edx, 16(%rsp)
	call	fe_realloc
	movq	8(%rsp), %rsi
	movq	%rbp, %rdi
	movq	%rax, %r12
	call	fe_realloc
	movl	16(%rsp), %edx
	movq	%rax, %rbp
.L1307:
	movl	%edx, 0(%rbp,%r15,4)
	movslq	tp(%rip), %rdx
	movq	%r14, (%r12,%r15,8)
	movq	%rdx, %rax
	salq	$5, %rdx
	addq	%rbx, %rdx
	movl	(%rdx), %ecx
	cmpl	$7, %ecx
	je	.L1365
	addq	$1, %r15
.L1303:
	testl	%ecx, %ecx
	je	.L1347
	cmpl	$1, %ecx
	jne	.L1353
	leal	1(%rax), %edi
	movslq	%edi, %rcx
	salq	$5, %rcx
	addq	%rbx, %rcx
	movl	(%rcx), %esi
	cmpl	$11, %esi
	jne	.L1366
	addl	$2, %eax
	movq	8(%rdx), %r14
	movl	%eax, tp(%rip)
	call	parse_ty
	call	rk_decl
	movl	%eax, %edx
	cmpl	%r15d, %r13d
	jg	.L1307
	testl	%r13d, %r13d
	jne	.L1367
	movq	$16, 8(%rsp)
	movl	$32, %esi
	movl	$4, %r13d
	jmp	.L1308
	.p2align 4,,10
	.p2align 3
.L1365:
	leal	1(%r15), %ecx
	leaq	0(,%rcx,4), %rdi
	movq	%rcx, %rbx
	leaq	0(,%rcx,8), %rdx
	movq	%rdi, 8(%rsp)
.L1304:
	movq	%rdx, %rdi
	leal	1(%rax), %r15d
	movq	%rdx, 16(%rsp)
	movl	%r15d, tp(%rip)
	call	aalloc
	movq	8(%rsp), %rdi
	movq	%rax, %r14
	call	aalloc
	movq	16(%rsp), %rdx
	movq	%r12, %rsi
	movq	%r14, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	8(%rsp), %rdx
	movq	%rbp, %rsi
	movq	%r13, %rdi
	call	memcpy@PLT
	movq	%r12, %rdi
	call	fe_free
	movq	%rbp, %rdi
	call	fe_free
	movl	nrecs(%rip), %eax
	movq	recs(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$5, %rbp
	movq	%rbp, %rsi
	call	fe_realloc
	movq	24(%rsp), %rsi
	movl	%r12d, nrecs(%rip)
	movq	%rax, recs(%rip)
	movq	%rsi, -32(%rax,%rbp)
	movq	%r14, -24(%rax,%rbp)
	movq	%r13, -16(%rax,%rbp)
	movl	%ebx, -8(%rax,%rbp)
	call	rk_rec_end
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1311:
	movslq	tp(%rip), %rax
	movq	%rax, %rcx
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$33, %esi
	je	.L1368
.L1313:
	call	surf_ty_args
	call	rk_enum_head
	movslq	tp(%rip), %rcx
	movq	%rcx, %rax
	salq	$5, %rax
	leaq	(%rbx,%rax), %rdx
	movl	(%rdx), %esi
	cmpl	$1, %esi
	jne	.L1353
	leal	1(%rcx), %r8d
	movslq	%r8d, %rsi
	salq	$5, %rsi
	leaq	(%rbx,%rsi), %rdi
	movl	(%rdi), %eax
	cmpl	$6, %eax
	jne	.L1369
	movq	8(%rdx), %rax
	leaq	32(%rbx,%rsi), %rdx
	leal	2(%rcx), %ebp
	movl	%ebp, tp(%rip)
	movq	%rax, 24(%rsp)
	movl	(%rdx), %eax
	cmpl	$7, %eax
	je	.L1370
	leaq	32(%rbx,%rsi), %r13
	xorl	%r14d, %r14d
	xorl	%ebx, %ebx
	xorl	%r15d, %r15d
	leal	3(%rcx), %r12d
	jmp	.L1321
	.p2align 4,,10
	.p2align 3
.L1372:
	addl	%r15d, %r15d
	movslq	%r15d, %rsi
	salq	$3, %rsi
.L1320:
	movq	%r14, %rdi
	movl	%r8d, 16(%rsp)
	movq	%rdx, 8(%rsp)
	call	fe_realloc
	movl	16(%rsp), %r8d
	movq	8(%rsp), %rdx
	movq	%rax, %r14
.L1319:
	movl	0(%r13), %eax
	movq	%rdx, (%r14,%rbx,8)
	movq	%r13, %rdx
	addq	$1, %rbx
	addq	$32, %r13
	cmpl	$7, %eax
	je	.L1371
.L1321:
	movq	%r13, %rax
	subq	toks(%rip), %rax
	sarq	$5, %rax
	movl	%eax, tp(%rip)
	call	surf_skip_payload
	movslq	tp(%rip), %rax
	movq	toks(%rip), %rdx
	salq	$5, %rax
	addq	%rax, %rdx
	movq	%rdx, %r13
	movl	(%rdx), %eax
	testl	%eax, %eax
	je	.L1347
	cmpl	$7, %eax
	jne	.Lsurf_var_ident
	movl	%ebx, %r8d
	subl	$1, %r8d
	movl	tp(%rip), %ebp
	jmp	.L1371
.Lsurf_var_ident:
	cmpl	$1, %eax
	jne	.L1353
	leal	(%r12,%rbx), %ebp
	movq	8(%rdx), %rdx
	movl	%ebx, %r8d
	movl	%ebp, tp(%rip)
	cmpl	%ebx, %r15d
	jg	.L1319
	testl	%r15d, %r15d
	jne	.L1372
	movl	$32, %esi
	movl	$4, %r15d
	jmp	.L1320
	.p2align 4,,10
	.p2align 3
.L1293:
	addl	$3, %eax
	leaq	32(%rbx,%rdx), %rdx
	cltq
.L1296:
	movq	%rdx, %rcx
	cmpl	$1, (%rdx)
	jne	.L1373
	addq	$64, %rdx
	cmpl	$13, 32(%rcx)
	je	.L1337
	movl	%eax, tp(%rip)
	movq	8(%rcx), %rdi
	jmp	.L1297
	.p2align 4,,10
	.p2align 3
.L1361:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1291
	.p2align 4,,10
	.p2align 3
.L1358:
	leaq	.LC151(%rip), %rdi
	call	match_id
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	cmpl	$33, (%rbx,%rax)
	je	.L1354
.L1330:
	movl	$1, %edi
	call	parse_fn
	movl	tp(%rip), %r15d
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1357:
	addl	$1, %edx
	leaq	.LC148(%rip), %rdi
	movl	%edx, tp(%rip)
	call	match_id
	movl	%eax, %ecx
	movslq	tp(%rip), %rax
	movq	%rax, %rdx
	salq	$5, %rax
	addq	%rbx, %rax
	testb	%cl, %cl
	je	.L1374
	cmpl	$33, (%rax)
	jne	.L1330
.L1354:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1330
	.p2align 4,,10
	.p2align 3
.L1371:
	leal	1(%r8), %ebx
	movq	%rbx, %r12
	salq	$3, %rbx
.L1317:
	movq	%rbx, %rdi
	leal	1(%rbp), %r15d
	movl	%r15d, tp(%rip)
	call	aalloc
	movq	%rbx, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	movq	%r14, %rdi
	call	fe_free
	movl	nenums(%rip), %eax
	movq	enums(%rip), %rdi
	leal	1(%rax), %ebp
	movslq	%ebp, %rax
	leaq	(%rax,%rax,2), %rbx
	leaq	0(,%rbx,8), %rsi
	call	fe_realloc
	movl	%ebp, nenums(%rip)
	movq	%rax, enums(%rip)
	leaq	-24(%rax,%rbx,8), %rax
	movq	24(%rsp), %rbx
	movq	%r13, 8(%rax)
	movq	%rbx, (%rax)
	movl	%r12d, 16(%rax)
	call	rk_enum_end
	jmp	.L1294
	.p2align 4,,10
	.p2align 3
.L1362:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1300
	.p2align 4,,10
	.p2align 3
.Lsyn_go:					/* there was a mistake in this one */
	call	syn_back
	movl	32(%rsp), %edi
	call	mist_line
	movl	%eax, tp(%rip)
	movl	%eax, %r15d
	jmp	.L1294
.L1360:
	movq	48(%rsp), %rbp
	movq	56(%rsp), %r12
	movq	64(%rsp), %r13
	movq	72(%rsp), %r14
	movq	80(%rsp), %r15
.L1283:
	movq	40(%rsp), %rbx
	addq	$88, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1359:
	addl	$1, %edx
	movl	%edx, tp(%rip)
	jmp	.L1333
	.p2align 4,,10
	.p2align 3
.L1368:
	addl	$1, %ecx
	leaq	32(%rbx,%rax), %rdx
	movl	%ecx, tp(%rip)
	movl	(%rdx), %esi
	jmp	.L1313
.L1337:
	addq	$2, %rax
	jmp	.L1296
.L1285:
	movl	tp(%rip), %eax
	jmp	.L1288
.L1364:
	movq	$0, 8(%rsp)
	xorl	%edx, %edx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	jmp	.L1304
.L1370:
	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r12d, %r12d
	jmp	.L1317
.L1355:
	addl	$1, %eax
	leaq	32(%rbx,%rdx), %rcx
	movl	%eax, tp(%rip)
	movl	(%rcx), %esi
	jmp	.L1286
.L1353:
	movl	24(%rdx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1366:
	movl	24(%rcx), %eax
	movl	%edi, tp(%rip)
	movl	%esi, %ecx
	movl	$11, %edx
	leaq	.LC112(%rip), %rdi
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1347:
	movl	24(%rdx), %esi
	xorl	%ecx, %ecx
	movl	$7, %edx
	xorl	%eax, %eax
	leaq	.LC112(%rip), %rdi
	call	die
.L1351:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1363:
	movl	24(%rdi), %eax
	movl	%esi, %ecx
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	movl	%r8d, tp(%rip)
	movl	%eax, %esi
	xorl	%eax, %eax
	call	die
.L1373:
	subl	$1, %eax
	leaq	.LC105(%rip), %rdi
	movl	%eax, tp(%rip)
	movl	24(%rdx), %esi
	xorl	%eax, %eax
	call	die
.L1369:
	movl	24(%rdi), %esi
	movl	%eax, %ecx
	xorl	%eax, %eax
	movl	$6, %edx
	leaq	.LC112(%rip), %rdi
	movl	%r8d, tp(%rip)
	call	die
.L1374:
	movl	24(%rax), %esi
	leaq	.LC150(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1356:
	movl	24(%rcx), %esi
	leaq	.LC105(%rip), %rdi
	xorl	%eax, %eax
	movq	%rbp, 48(%rsp)
	movq	%r12, 56(%rsp)
	movq	%r13, 64(%rsp)
	movq	%r14, 72(%rsp)
	movq	%r15, 80(%rsp)
	call	die
.L1332:
	movslq	tp(%rip), %rax
	leaq	.LC138(%rip), %rsi
	leaq	.LC152(%rip), %rdi
	salq	$5, %rax
	addq	%rbx, %rax
	movq	8(%rax), %rdx
	movl	(%rax), %ecx
	cmpl	$1, %ecx			/* only names carry text: anything else crashed %s */
	cmovne	%rsi, %rdx
	testq	%rdx, %rdx
	cmove	%rsi, %rdx
	movl	24(%rax), %esi
	xorl	%eax, %eax
	call	die
	.size	parse_file_buf.isra.0, .-parse_file_buf.isra.0
	.section	.rodata.str1.1
.LC153:
	.string	"check: missing main"
	.text
	.p2align 4
	.globl	load_pipeline
	.type	load_pipeline, @function
/* rdi(rsi, rdx, rcx), by itself when --check says all that is wrong > eax 1 something was */
ck_try:
	cmpl	$0, mist_on(%rip)
	jne	mist_try
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	subq	$8, %rsp
	call	*%rax
	addq	$8, %rsp
	xorl	%eax, %eax
	ret
/* the function rdi, that is the number esi */
ck_types:
	movl	%esi, %edx
	movq	%rdi, %rsi
	leaq	rk_check(%rip), %rdi
	jmp	ck_try
/* the expression rdi, of the function rsi, when it had no mistake before */
ck_one:	testq	%rdi, %rdi
	je	9f
	call	mist_is
	testl	%eax, %eax
	jne	9f
	pushq	%rdi
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	check_expr(%rip), %rdi
	call	ck_try
	popq	%rdi
	testl	%eax, %eax
	jne	mist_bad
9:	ret
/* the types of the function rdi */
ck_fn:	pushq	%rbx
	movq	%rdi, %rbx
	call	ty_bind_fn
	movq	48(%rbx), %rdi
	movq	%rbx, %rsi
	call	ck_one
	cmpq	$0, 56(%rbx)
	je	1f
	leaq	.LCret(%rip), %rdi
	movl	36(%rbx), %esi
	call	ty_push
	movq	56(%rbx), %rdi
	movq	%rbx, %rsi
	call	ck_one
	subl	$1, chk_n(%rip)
1:	movl	88(%rbx), %esi
	movq	80(%rbx), %rdi
	movq	%rbx, %rdx
	call	check_stmts
	movslq	88(%rbx), %rdi
	decq	%rdi
	js	9f
	salq	$7, %rdi
	addq	80(%rbx), %rdi
	cmpl	$0, (%rdi)
	jne	9f
	call	mist_is
	testl	%eax, %eax
	jne	9f
	movq	16(%rdi), %rax
	testq	%rax, %rax
	je	9f
	movl	4(%rax), %edi
	movl	36(%rbx), %esi
	testl	%esi, %esi			/* U: a final call is a statement, its value is dropped */
	jne	2f
	cmpl	$3, (%rax)
	je	9f
2:	call	ty_ok
	testl	%eax, %eax
	jne	9f
	leaq	ty_die(%rip), %rdi
	call	ck_try
9:	popq	%rbx
	ret
load_pipeline:
	pushq	%r13
	pushq	%r12
	pushq	%rbp
	movq	%rdi, %rbp
	movq	%rdi, cur_src_path(%rip)
	movq	%rdi, mod_prog(%rip)
	movl	$0, mod_n(%rip)
	movq	$0, mod_root(%rip)
	movl	$0, gc_on(%rip)
	pushq	%rbx
	subq	$8, %rsp
	call	rk_end
	movq	toks(%rip), %rdi
	movq	$0, arena(%rip)
	movq	$0, arena_cap(%rip)
	movq	$0, arena_n(%rip)
	call	lit_end				/* the intern table held pointers into the arena just discarded */
	call	fe_free
	leaq	.LC139(%rip), %rax
	movq	%rbp, %rdi
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movq	$0, fns(%rip)
	movl	$0, fn_cap(%rip)
	movl	$0, nfns(%rip)
	movl	$0, fi_n(%rip)
	movl	$0, ucb_n(%rip)
	movl	$0, env_n(%rip)
	movq	$0, loaded(%rip)
	movl	$0, nloaded(%rip)
	movq	%rax, cur_mod(%rip)
	movq	$0, recs(%rip)
	movl	$0, nrecs(%rip)
	movq	$0, enums(%rip)
	movl	$0, nenums(%rip)
	movq	$0, offers(%rip)
	movl	$0, noffers(%rip)
	call	read_file
	movq	loaded(%rip), %rdi
	movq	%rax, %r12
	movl	nloaded(%rip), %eax
	leal	1(%rax), %r13d
	movslq	%r13d, %rbx
	leaq	0(,%rbx,8), %rsi
	call	fe_realloc
	movq	%rbp, %rdi
	movl	%r13d, nloaded(%rip)
	movq	%rax, loaded(%rip)
	leaq	-8(%rax,%rbx,8), %r13
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	%rbx, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	%r12, %rdi
	movq	%rax, 0(%r13)
	call	parse_file_buf.isra.0
	movq	$0, mist_syn(%rip)
	call	rk_file_end
	call	mist_end			/* what cannot be read has no types */
	cmpl	$0, fm_only(%rip)		/* --fmt only wants to know that it can be read (fmt.S) */
	jne	.Lcheck_nomain
	movq	mod_hot(%rip), %rdi		/* --hot-patch: and what changes in it */
	testq	%rdi, %rdi
	je	1f
	call	merge_patch_pipeline
1:	call	rk_all
	cmpl	$0, mist_stop(%rip)
	jne	mist_end
	movl	nfns(%rip), %eax
	testl	%eax, %eax
	jle	.L1376
	movq	fns(%rip), %rbx
	xorl	%ebp, %ebp
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1377:
	leaq	0(%rbp,%rbp,2), %r12
	salq	$5, %r12
	leaq	(%rbx,%r12), %rdx
	movq	%rdx, (%rsp)
	movl	$0, chk_n(%rip)
	movq	0(%rdx), %rax
	movq	%rax, chk_mod(%rip)
	movq	%rdx, chk_fn(%rip)
	movq	%rdx, %rdi
	movl	%ebp, %esi
	call	ck_types			/* its records and lists, and the 1 that is an F: fe_surface.S */
	cmpq	$0, cmd_path(%rip)		/* the rest of our own commands was checked by the tests: `lyn --check tools/cmd/...` */
	jne	.Ltyfn
	movq	(%rsp), %rdi
	call	ck_fn
.Ltyfn:
	cmpq	$0, cmd_path(%rip)
	jne	1f
	movq	(%rsp), %rsi
	movl	%ebp, %edx
	leaq	rk_result(%rip), %rdi		/* does it always give what it says? */
	call	ck_try
1:	movl	$0, chk_n(%rip)
	movq	fns(%rip), %rbx
	leaq	.LC85(%rip), %rsi
	movq	8(%rbx,%r12), %rdi
	call	qcmp
	testl	%eax, %eax
	sete	%al
	addq	$1, %rbp
	orl	%eax, %r13d
	cmpl	%ebp, nfns(%rip)
	jg	.L1377
	cmpl	$0, mist_n(%rip)		/* what is wrong is not run without its values. Its names are looked at, and that is all */
	jne	.Lck_many
	call	mk_run				/* what comes from outside, and where it gets to: marks.S */
	movq	$0, chk_mod(%rip)
	movq	$0, chk_fn(%rip)
	cmpl	$0, mist_n(%rip)
	je	1f
.Lck_many:
	call	vn_run				/* it does not come back */
1:	call	rk_end
	testb	%r13b, %r13b
	je	.L1376
	cmpq	$0, img_at(%rip)
	jne	2f
	cmpl	$16384, tok_cap(%rip)		/* the pieces of the text of a big program are not needed any more: 32 bytes each */
	jl	1f
2:	movq	toks(%rip), %rdi
	call	fe_free
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	xorl	%edi, %edi
	call	malloc_trim@PLT
1:	movl	$1, gc_on(%rip)
.Lcheck_nomain:
	addq	$8, %rsp
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	ret
.L1376:
	cmpl	$0, nat_checks(%rip)		/* a module on its own is right too */
	jne	.Lcheck_nomain
	leaq	.LC153(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	load_pipeline, .-load_pipeline

/* F-HOT-01: re-parse patch file into same arena; replace fn bodies by name */
	.globl	merge_patch_pipeline
	.type	merge_patch_pipeline, @function
merge_patch_pipeline:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	toks(%rip), %rdi
	call	fe_free
	movq	$0, toks(%rip)
	movl	$0, tok_cap(%rip)
	movl	$0, tok_n(%rip)
	movl	nloaded(%rip), %r12d		/* its lines are of its file */
	leal	1(%r12), %esi
	shlq	$3, %rsi
	movq	loaded(%rip), %rdi
	call	fe_realloc
	movq	%rax, loaded(%rip)
	movq	%rbx, (%rax,%r12,8)
	incl	nloaded(%rip)
	movq	%rbx, %rdi
	movq	%rbx, cur_src_path(%rip)
	call	read_file
	movq	%rax, %r12
	movl	$1, hot_fn_replace(%rip)
	movq	%r12, %rdi
	call	parse_file_buf.isra.0
	movl	$0, hot_fn_replace(%rip)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	merge_patch_pipeline, .-merge_patch_pipeline

	.section	.rodata.str1.1
.LC162:
	.string	"import: cannot open %s"
	.section	.rodata.str1.8
	.align 8
.LC300:
	.string	"E300: module `%s` has no member `%s`"
	.text
	.p2align 4
	.type	import_module, @function
	.section .rodata
.Limp_alone: .string "\001/."			/* a file that is in no folder */
.Limp_only: .string "import: cannot open %s: there is only this same file with that name"
	.text
import_module:
	subq	$1128, %rsp
	movq	%rbx, 1080(%rsp)
	movq	%r12, 1096(%rsp)
	movq	$0, %rbx
	movq	%rbx, 1064(%rsp)
	movq	%rdi, %rbx
	movq	%rbp, 1088(%rsp)
	movq	%rbx, %rdi
	leaq	32(%rsp), %rsi
	call	mod_find			/* where it is, for who imports it: fe_surface.S */
	movq	%rax, %r12
	testq	%rax, %rax
	je	.Limp_die
	movq	cur_src_path(%rip), %rdi	/* pack.lyn with i/pack: a file does not import itself. It looks as somebody who has nothing beside */
	testq	%rdi, %rdi
	je	.L1394
	leaq	32(%rsp), %rsi
	call	mod_path
	testl	%eax, %eax
	jne	.L1394
	movq	%r12, %rdi
	call	fclose@PLT
	leaq	32(%rsp), %r12			/* tests/greet.lyn with i/greet: the src/greet.lyn of its project, when it is another file */
	call	mod_proj
	testq	%rax, %rax
	je	.Limp_noproj
	movq	%rax, %r12
	movq	cur_src_path(%rip), %rdi
	leaq	32(%rsp), %rsi
	call	mod_path
	testl	%eax, %eax
	jne	.L1394
	movq	%r12, %rdi
	call	fclose@PLT
.Limp_noproj:
	movq	cur_src_path(%rip), %r12
	leaq	.Limp_alone(%rip), %rax
	movq	%rax, cur_src_path(%rip)
	movq	%rbx, %rdi
	leaq	32(%rsp), %rsi
	call	mod_find
	movq	%r12, cur_src_path(%rip)
	movq	%rax, %r12
	testq	%rax, %rax
	je	.Limp_self
	movq	cur_src_path(%rip), %rdi
	leaq	32(%rsp), %rsi
	call	mod_path
	testl	%eax, %eax
	je	.Limp_self
.L1394:
	movl	nloaded(%rip), %eax
	testl	%eax, %eax
	jle	.L1395
	movq	loaded(%rip), %rbx
	leaq	(%rbx,%rax,8), %rbp
	jmp	.L1397
	.p2align 4,,10
	.p2align 3
.L1405:
	addq	$8, %rbx
	cmpq	%rbp, %rbx
	je	.L1395
.L1397:
	movq	(%rbx), %rdi
	leaq	32(%rsp), %rsi
	call	mod_path			/* a.lyn is ./a.lyn too */
	testl	%eax, %eax
	jne	.L1405
	movq	%r12, %rdi
	call	fclose@PLT
	leaq	32(%rsp), %rdi
	movq	(%rbx), %rsi
	call	strcpy@PLT
	jmp	.L1393
	.p2align 4,,10
	.p2align 3
.L1395:
	movq	%r12, %rdi
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	call	fread_raw
	movq	%rax, %rbx
	movq	%rdx, %rbp
	movq	%r12, %rdi
	call	fclose@PLT
	movq	%rbx, %rdi			/* a command: only what it uses of the module */
	movq	%rbp, %rsi
	leaq	32(%rsp), %rdx
	call	prune
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdi
	leal	1(%rax), %r12d
	movslq	%r12d, %rbp
	salq	$3, %rbp
	movq	%rbp, %rsi
	call	fe_realloc
	leaq	32(%rsp), %rdi
	movl	%r12d, nloaded(%rip)
	movq	%rax, loaded(%rip)
	leaq	-8(%rax,%rbp), %r12
	call	strlen@PLT
	leaq	1(%rax), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rbp, %rdx
	leaq	32(%rsp), %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movq	toks(%rip), %rsi
	movl	tok_n(%rip), %ecx
	movq	%rbx, %rdi
	movq	%rax, (%r12)
	movl	tok_cap(%rip), %edx
	movl	tp(%rip), %eax
	movq	%rsi, 24(%rsp)
	movl	%ecx, 20(%rsp)
	movl	line_no(%rip), %r15d
	movl	%edx, 16(%rsp)
	movq	src(%rip), %r14
	movl	%eax, 12(%rsp)
	movq	src_n(%rip), %r13
	movq	cur_mod(%rip), %rbp
	movq	src_i(%rip), %r12
	/* nested imports resolve beside THIS module: cur_src_path := its path */
	movl	nloaded(%rip), %eax
	movq	loaded(%rip), %rdx
	movq	-8(%rdx,%rax,8), %rdx
	movq	cur_src_path(%rip), %rcx
	movq	%rcx, (%rsp)
	movq	%rdx, cur_src_path(%rip)
	pushq	mist_syn(%rip)
	pushq	mist_go(%rip)
	pushq	mist_words(%rip)
	pushq	mist_words(%rip)
	call	parse_file_buf.isra.0
	popq	mist_words(%rip)
	popq	mist_words(%rip)
	popq	mist_go(%rip)
	popq	mist_syn(%rip)
	call	rk_file_end
	movq	(%rsp), %rcx
	movq	%rcx, cur_src_path(%rip)
	movq	%rbx, %rdi
	call	fe_free
	movq	toks(%rip), %rdi		/* those of the module */
	call	fe_free
	movq	24(%rsp), %rsi
	movl	20(%rsp), %ecx
	movq	%r12, src_i(%rip)
	movl	16(%rsp), %edx
	movl	12(%rsp), %eax
	movq	%rbp, cur_mod(%rip)
	movq	%rsi, toks(%rip)
	movl	%ecx, tok_n(%rip)
	movl	%edx, tok_cap(%rip)
	movl	%eax, tp(%rip)
	movl	%r15d, line_no(%rip)
	movq	1120(%rsp), %r15
	movq	%r14, src(%rip)
	movq	1112(%rsp), %r14
	movq	%r13, src_n(%rip)
	movq	1104(%rsp), %r13
.L1393:
	leaq	32(%rsp), %rdi
	call	rk_import
	leaq	32(%rsp), %rdi
	call	mod_say
	movq	1064(%rsp), %rax
	subq	$0, %rax
	jne	.L1406
	movq	1088(%rsp), %rbp
	movq	1080(%rsp), %rbx
	movq	1096(%rsp), %r12
	addq	$1128, %rsp
	ret
.Limp_self:
	movq	%rbx, %rsi
	leaq	.Limp_only(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Limp_die:
	movq	%rbx, %rsi
	leaq	.LC162(%rip), %rdi
	xorl	%eax, %eax
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	call	die
.L1406:
	movq	%r13, 1104(%rsp)
	movq	%r14, 1112(%rsp)
	movq	%r15, 1120(%rsp)
	call	abort@PLT
	.size	import_module, .-import_module
	.section	.rodata.str1.1
.LC163:
	.string	"/tmp/lyn_wire_inbox.jsonl"
.LC165:
	.string	", "
.LC166:
	.string	"%lld"
.LC167:
	.string	"%s"
.LC168:
	.string	"]"
.LC169:
	.string	"clamp"
.LC170:
	.string	"speak_k_sum"
.LC171:
	.string	"speak_k_r_sum"
.LC172:
	.string	"speak_k_ok"
.LC173:
	.string	"speak_k_ping"
.LC174:
	.string	"speak_k_pong"
.LC175:
	.string	"speak_k_goal"
.LC176:
	.string	"speak_k_step"
.LC177:
	.string	"speak_r_I"
.LC178:
	.string	"speak_r_S"
.LC179:
	.string	"speak_r_U"
.LC180:
	.string	"speak_b_none"
.LC181:
	.string	"join3"
.LC182:
	.string	"read_file path"
.LC183:
	.string	"E_FS: open %s"
.LC184:
	.string	"wb"
.LC185:
	.string	"E_FS: write %s"
.LC186:
	.string	"\"k\""
.LC187:
	.string	"?"
.LC188:
	.string	"Tn|"
.LC189:
	.string	"V|"
.LC190:
	.string	"Inf|"
.LC191:
	.string	"-"
.LC192:
	.string	"Tn"
.LC193:
	.string	"V"
.LC194:
	.string	"Inf"
.LC195:
	.string	"http_get url"
.LC196:
	.string	"E_NET: bad url"
	.section	.rodata.str1.8
	.align 8
	.section	.rodata.str1.1
http_tool: .string	"tools/fetch.lyn"
.LC200:
	.string	"LYN_WIRE_INBOX"
.LC201:
	.string	"LYN_ZAP_INBOX"
.LC202:
	.string	"ab"
.LC203:
	.string	"E_FS: inbox %s"
.LC204:
	.string	"h.offer"
.LC205:
	.string	"h.claim"
.LC206:
	.string	"eval: unknown %s"
.LCev_ss:
	.string	"str_slice"
.LCev_sc:
	.string	"str_contains"
.LCev_ssb:
	.string	"str_slice: need (Str, Int, Int)"
.LCev_scb:
	.string	"str_contains: need (Str, Str)"
	.text
	.p2align 4
	.globl	kit_core
	.type	kit_core, @function
kit_core:
	pushq	%r15
	pushq	%r14
	pushq	%r13
	pushq	%r12
	movq	%rdx, %r12
	pushq	%rbp
	movq	%rsi, %rbp
	leaq	.LC17(%rip), %rsi
	pushq	%rbx
	movq	%rdi, %rbx
	movq	%rbp, %rdi
	subq	$2056, %rsp
	movq	$0, %r15
	movq	%r15, 2048(%rsp)
	movl	%ecx, %r15d
	movl	ec_user(%rip), %eax		/* known to be a user function (kits.S) */
	testl	%eax, %eax
	jne	.Lec_user
	call	qcmp
	testl	%eax, %eax
	je	.L1607
	leaq	.LCev_ss(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lev_str_slice
	leaq	.LCev_sc(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lev_str_contains
	leaq	.LC27(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1608
	leaq	.LC35(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1609
	leaq	.LC36(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1610
	leaq	.LC169(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1611
	leaq	.LC37(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1612
	leaq	.LC44(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1613
	leaq	.LC170(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1614
	leaq	.LC171(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1615
	leaq	.LC172(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1616
	leaq	.LC173(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1617
	leaq	.LC174(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1618
	leaq	.LC175(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1619
	leaq	.LC176(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1620
	leaq	.LC177(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1621
	leaq	.LC178(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1622
	leaq	.LC179(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1623
	leaq	.LC180(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1624
	leaq	.LC181(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1625
	leaq	.LC21(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1443
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1443
	leaq	.LC22(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1626
	leaq	.LC28(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1627
	leaq	.LC29(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1628
	leaq	.LC31(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1629
	leaq	.LC45(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1630
	leaq	.LC33(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1631
	leaq	.LC34(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1632
	leaq	.LC32(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1633
	leaq	.LC25(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1634
	leaq	.LC19(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1496
	leaq	.LC30(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1496
	leaq	.LC38(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1511
	leaq	.LC40(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1511
	leaq	.LC39(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1519
	leaq	.LC41(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1519
	leaq	.LC42(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1530
	leaq	.LC43(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1530
	leaq	.LC18(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1635
	jmp	.Lec_find
.Lec_user:
	movl	$0, ec_user(%rip)
.Lec_find:
	movq	%rbp, %rdi
	call	find_fn
	movq	%rax, %r13
	testq	%rax, %rax
	je	.L1636
.L1537:
	movslq	%r15d, %rdi
	xorl	%ebp, %ebp
	imulq	$40, %rdi, %rdi
	call	aalloc
	leaq	32(%rsp), %rdx
	movq	%rax, %r8
	jmp	.L1544
.L1545:
	movq	(%r12,%rbp,8), %rsi
	movq	%rdx, %rdi
	movq	%r8, 8(%rsp)
	addq	$1, %rbp
	movq	%rax, (%rsp)
	call	val_of
	movq	(%rsp), %rax
	leaq	32(%rsp), %rdx
	movl	$10, %ecx
	movq	%rdx, %rsi
	movq	8(%rsp), %r8
	movq	%rax, %rdi
	addq	$40, %rax
	rep movsl
.L1544:
	cmpl	%ebp, %r15d
	jg	.L1545
	cmpl	32(%r13), %r15d
	jne	nat_badarity
	movq	%r8, %rdx
	movq	%r13, %rsi
	movq	%rbx, %rdi
	call	fn_call
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1607:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	val_of
	movl	272(%rsp), %eax
	movl	(%rsp), %edx
	cmpl	$2, %eax
	je	.L1637
	movq	280(%rsp), %rsi
	cmpl	$1, %eax
	je	.L1638
	cmpl	$3, %eax
	je	.L1639
	leaq	272(%rsp), %rdi
	call	surf_print
	testl	%eax, %eax
	jne	.L1601
	leaq	.LC138(%rip), %rdi
	call	puts@PLT
.L1601:
	movl	$0, (%rbx)
	pxor	%xmm0, %xmm0
	movq	$0, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
.L1407:
	movq	2048(%rsp), %rax
	subq	$0, %rax
	jne	.L1641
	addq	$2056, %rsp
	movq	%rbx, %rax
	popq	%rbx
	popq	%rbp
	popq	%r12
	popq	%r13
	popq	%r14
	popq	%r15
	ret
	.p2align 4,,10
	.p2align 3
.L1610:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movq	280(%rsp), %rdx
	movq	%rdx, %rax
	negq	%rax
	cmovs	%rdx, %rax
.L1602:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
.Lev_str_slice:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 176(%rsp)
	jne	.Lev_ss_bad
	cmpl	$1, 224(%rsp)
	jne	.Lev_ss_bad
	cmpl	$1, 272(%rsp)
	jne	.Lev_ss_bad
	movq	192(%rsp), %rdi
	testq	%rdi, %rdi
	je	.Lev_ss_bad
	call	tlen				/* the length it keeps of a long text, not all of it again at each slice (#1131) */
	movq	%rax, %r13
	movq	232(%rsp), %rcx
	movq	280(%rsp), %rdx
	xorl	%esi, %esi
	testq	%rcx, %rcx
	cmovs	%rsi, %rcx
	cmpq	%r13, %rcx
	cmovg	%r13, %rcx
	testq	%rdx, %rdx
	cmovs	%rsi, %rdx
	cmpq	%r13, %rdx
	cmovg	%r13, %rdx
	cmpq	%rcx, %rdx
	cmovl	%rcx, %rdx
	movq	%rcx, %rbp
	subq	%rcx, %rdx
	movq	%rdx, %r14
	leaq	1(%rdx), %rdi
	call	aalloc
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	192(%rsp), %rsi
	addq	%rbp, %rsi
	movq	%r14, %rdx
	call	memcpy@PLT
	movb	$0, (%r13,%r14)
	movq	%r13, %rbp
	jmp	.L1466
.Lev_ss_bad:
	leaq	.LCev_ssb(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Lev_str_contains:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	cmpl	$2, 176(%rsp)
	jne	.Lev_sc_bad
	cmpl	$2, 224(%rsp)
	jne	.Lev_sc_bad
	movq	192(%rsp), %rdi
	movq	240(%rsp), %rsi
	testq	%rdi, %rdi
	je	.Lev_sc_bad
	testq	%rsi, %rsi
	je	.Lev_sc_bad
	call	strstr@PLT
	testq	%rax, %rax
	setne	%al
	movzbl	%al, %eax
	jmp	.L1468
.Lev_sc_bad:
	leaq	.LCev_scb(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1608:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movq	240(%rsp), %rsi
	movq	288(%rsp), %r12
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
.L1466:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rbp, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1609:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movq	288(%rsp), %rdi
	call	strlen@PLT
	jmp	.L1602
	.p2align 4,,10
	.p2align 3
.L1611:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	movq	232(%rsp), %rbp
	call	val_of
	pxor	%xmm0, %xmm0
	movq	184(%rsp), %rax
	movl	$1, (%rbx)
	movl	$0, 32(%rbx)
	cmpq	%rax, %rbp
	movups	%xmm0, 16(%rbx)
	cmovl	%rax, %rbp
	movq	280(%rsp), %rax
	cmpq	%rax, %rbp
	cmovg	%rax, %rbp
	movq	%rbp, 8(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1612:					/* list_sum */
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	xorl	%edx, %edx
	movl	304(%rsp), %r13d
	movq	296(%rsp), %r12
	testl	%r13d, %r13d
	jle	.L1426
.L1427:
	cmpl	$1, (%r12)
	jne	.Lls_any
	addq	8(%r12), %rdx
	jo	.Lls_ovf
	addq	$40, %r12
	decl	%r13d
	jne	.L1427
	jmp	.L1426
.Lls_ovf:
	jmp	nat_ovf
.Lls_any:					/* Floats too, or numbers that carry a derivative: as `+` does it */
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
1:	movq	%rbx, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movl	$'+', %ecx
	call	nat_bin
	addq	$40, %r12
	decl	%r13d
	jne	1b
	jmp	.L1407
.L1426:
	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rdx, 8(%rbx)
	movl	$0, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1613:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movslq	304(%rsp), %rax
	movq	%rax, %r12
	leaq	(%rax,%rax,4), %rax
	leaq	0(,%rax,8), %rbp
	movq	%rbp, %rdi
	call	aalloc
	movq	%rax, %rdi
	testl	%r12d, %r12d
	jle	.L1429
	movq	296(%rsp), %rax
	movq	%rdi, %rdx
	leaq	-40(%rax), %rsi
	leaq	(%rsi,%rbp), %rax
	.p2align 6
	.p2align 4
	.p2align 3
.L1430:
	movdqu	(%rax), %xmm0
	subq	$40, %rax
	addq	$40, %rdx
	movups	%xmm0, -40(%rdx)
	movdqu	56(%rax), %xmm0
	movups	%xmm0, -24(%rdx)
	movq	72(%rax), %rcx
	movq	%rcx, -8(%rdx)
	cmpq	%rsi, %rax
	jne	.L1430
.L1429:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rdi, 24(%rbx)
	movl	%r12d, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1614:
	movl	$6, %edi
	call	aalloc
	movl	$109, %ecx
	movl	$1970482804, (%rax)
	movw	%cx, 4(%rax)
.L1529:
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1407
	.p2align 4,,10
	.p2align 3
.L1637:
	movq	288(%rsp), %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1620:
	movl	$7, %edi
	call	aalloc
	movl	$1953705584, (%rax)
	movl	$7366004, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1639:
	testq	%rsi, %rsi
	leaq	.LC117(%rip), %rdi
	leaq	.LC115(%rip), %rax
	cmovne	%rax, %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1615:
	movl	$6, %edi
	call	aalloc
	movl	$109, %edx
	movl	$1970482802, (%rax)
	movw	%dx, 4(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1638:
	leaq	.LC14(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
	.p2align 4,,10
	.p2align 3
.L1415:
	leaq	.LC168(%rip), %rdi
	call	puts@PLT
	jmp	.L1601
	.p2align 4,,10
	.p2align 3
.L1616:
	movl	$5, %edi
	call	aalloc
	movl	$1802448481, (%rax)
	movb	$0, 4(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1617:
	movl	$7, %edi
	call	aalloc
	movl	$1768959607, (%rax)
	movl	$6778473, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1618:
	movl	$7, %edi
	call	aalloc
	movl	$1869622903, (%rax)
	movl	$6778479, 3(%rax)
	jmp	.L1529
	.p2align 4,,10
	.p2align 3
.L1619:
	movl	$7, %edi
	call	aalloc
	movl	$1869033072, (%rax)
	movl	$7102831, 3(%rax)
	jmp	.L1529
.L1443:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1644
	movq	288(%rsp), %rdi
	leaq	.LC10(%rip), %rsi
	movq	288(%rsp), %r14
	call	fopen_text
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1645
	movq	%rax, %rdi
	call	fread_all
	movq	%rax, %rbp
	movq	%rdx, 272(%rsp)
	movq	%r12, %rdi
	call	fclose@PLT
	movq	%rbp, %rdi
	xorl	%esi, %esi
	movq	272(%rsp), %rdx
	call	memchr@PLT
	testq	%rax, %rax
	je	.L1466
	movq	%rax, %rdx			/* #1126: what comes after it would be lost, and nobody would know */
	subq	%rbp, %rdx
	movq	%r14, %rsi
	leaq	.LC_nul(%rip), %rdi
	xorl	%eax, %eax
	call	die
.LC_nul: .string "E_FS: %s has a byte 0 at %lld: a text ends there, and the rest would be lost. read_bytes reads such a file"
.L1621:
	movl	$2, %edi
	movl	$73, %r15d
	call	aalloc
	movw	%r15w, (%rax)
	jmp	.L1529
.L1548:
	xorl	%edx, %edx
	jmp	.L1426
.L1622:
	movl	$2, %edi
	movl	$83, %r14d
	call	aalloc
	movw	%r14w, (%rax)
	jmp	.L1529
.L1623:
	movl	$2, %edi
	movl	$85, %r13d
	call	aalloc
	movw	%r13w, (%rax)
	jmp	.L1529
.L1624:
	movl	$2, %edi
	movl	$45, %r12d
	call	aalloc
	movw	%r12w, (%rax)
	jmp	.L1529
.L1625:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movq	192(%rsp), %rsi
	movq	240(%rsp), %r12
	movq	288(%rsp), %r14
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, %rbp
	call	strlen@PLT
	leaq	1(%rbp,%rax), %rdi
	call	aalloc
	movq	(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	stpcpy@PLT
	movq	%r12, %rsi
	movq	%rax, %rdi
	call	stpcpy@PLT
	movq	%r14, %rdi
	movq	%rax, %r12
	call	strlen@PLT
	subq	%rbp, %r12
	leaq	1(%r12,%rax), %rdi
	call	aalloc
	movq	%rbp, %rsi
	movq	%rax, %rdi
	movq	%rax, %r12
	call	stpcpy@PLT
	movq	%r14, %rsi
	movq	%rax, %rdi
	call	strcpy@PLT
	movl	$2, (%rbx)
	movq	$0, 8(%rbx)
	movq	%r12, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	jmp	.L1407
.L1626:
	movq	(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	240(%rsp), %r14
	movq	8(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	movq	%r14, %rdi
	movq	288(%rsp), %rsi
	call	kit_write
	testl	%eax, %eax
	js	.L1646
	leaq	.LC138(%rip), %rbp		/* --check says that it gives a text: an empty one */
	jmp	.L1466
.L1627:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1647
	movq	288(%rsp), %rdi
	call	getenv@PLT
	leaq	.LC138(%rip), %rdx
	testq	%rax, %rax
	cmovne	%rax, %rdx
	movq	%rdx, %rdi
	movq	%rdx, %rbp
	call	strlen@PLT
	leaq	1(%rax), %r12
	movq	%r12, %rdi
	call	aalloc
	movq	%r12, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	jmp	.L1529
.L1628:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1648
	movq	288(%rsp), %rdi
	leaq	.LC186(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1458
	leaq	3(%rax), %rdi
	movl	$58, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1458
	movabsq	$288230380446679552, %rcx
	jmp	.L1459
.L1650:
	btq	%rdx, %rcx
	jnc	.L1649
	addq	$1, %rax
.L1459:
	movzbl	(%rax), %edx
	cmpb	$58, %dl
	jbe	.L1650
.L1458:
	leaq	.LC138(%rip), %rdi
	call	astr
	movq	%rax, %rcx
.L1457:
	xorl	%r10d, %r10d
	xorl	%r11d, %r11d
	xorl	%ebp, %ebp
	movl	$2, (%rbx)
	movq	%r10, 8(%rbx)
	movq	%rcx, 16(%rbx)
	movq	%r11, 24(%rbx)
	movl	%ebp, 32(%rbx)
	jmp	.L1407
.L1629:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1629i
	movq	288(%rsp), %rbp
.L1463:
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1466
	movq	%rbp, %rsi
	leaq	.LC188(%rip), %rdi
	call	acat
	movq	%rax, %rbp
	jmp	.L1466
.L1641:
	call	abort@PLT
.L1649:
	cmpb	$34, %dl
	jne	.L1458
	leaq	1(%rax), %rbp
	movl	$34, %esi
	movq	%rbp, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	.L1458
	subq	%rbp, %rax
	leaq	1(%rax), %rdi
	movq	%rax, %r12
	call	aalloc
	movq	%r12, %rdx
	movq	%rbp, %rsi
	movq	%rax, %rdi
	call	memcpy@PLT
	movb	$0, (%rax,%r12)
	movq	%rax, %rcx
	jmp	.L1457
.L1631:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1606
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1651
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1652
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	.L1606
	leaq	.LC194(%rip), %rdi
	call	astr
	jmp	.L1529
.L1630:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	movl	%eax, (%rsp)
	call	val_of
	cmpl	$2, 272(%rsp)
	movl	(%rsp), %eax
	jne	.L1468
	movq	288(%rsp), %rdi
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
.L1468:
	pxor	%xmm0, %xmm0
	xorl	%r9d, %r9d
	movl	$3, (%rbx)
	movq	%rax, 8(%rbx)
	movl	%r9d, 32(%rbx)
	movups	%xmm0, 16(%rbx)
	jmp	.L1407
.L1462:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1463
.L1629i:
	cmpl	$1, 272(%rsp)
	jne	.L1462
	movq	280(%rsp), %rcx
	leaq	ta_iobuf(%rip), %rdi
	movl	$32, %esi
	leaq	.LCta(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	ta_iobuf(%rip), %rbp
	jmp	.L1463
ta_parse_int:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	movq	%rdi, %rbp
	movq	$0, %r12
.Ltpi_v:
	movzbl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	.Ltpi_y
	cmpl	$48, %ecx
	jl	.Ltpi_n
	cmpl	$57, %ecx
	jg	.Ltpi_n
	subl	$48, %ecx
	imulq	$10, %r12
	addq	%rcx, %r12
	addq	$1, %rbx
	jmp	.Ltpi_v
.Ltpi_n:
	xorl	%eax, %eax
	jmp	.Ltpi_d
.Ltpi_y:
	cmpq	%rbp, %rbx
	je	.Ltpi_n
	movq	%r12, ta_pval(%rip)
	movl	$1, %eax
.Ltpi_d:
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.L1632:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1653
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1654
	movl	$2, %edx
	leaq	.LC189(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1655
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1656
.L1604:
	movl	$10, %ecx
	movq	%rbx, %rdi
	leaq	272(%rsp), %rsi
	rep movsl
	jmp	.L1407
.L1633:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1657
	movq	288(%rsp), %rbp
	movl	$3, %edx
	leaq	.LC188(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1658
	movl	$4, %edx
	leaq	.LC190(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1659
	leaq	.LC189(%rip), %r12
	movl	$2, %edx
	movq	%rbp, %rdi
	movq	%r12, %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L1604
.L1484:
	movq	%rbp, %rsi
	movq	%r12, %rdi
	call	acat
	jmp	.L1529
.L1606:
	leaq	.LC191(%rip), %rdi
	call	astr
	jmp	.L1529
.L1496:
	leaq	.LC200(%rip), %rdi
	call	getenv@PLT
	movq	%rax, %r14
	testq	%rax, %rax
	je	.L1498
	cmpb	$0, (%rax)
	jne	.L1499
.L1498:
	leaq	.LC201(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.L1551
	cmpb	$0, (%rax)
	leaq	.LC163(%rip), %rdx
	cmovne	%rax, %rdx
	movq	%rdx, %r14
.L1499:
	leaq	.LC19(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1500
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1660
	leaq	.LC202(%rip), %rsi
	movq	%r14, %rdi
	movq	288(%rsp), %r12
	call	fopen@PLT
	movq	%rax, %rbp
	testq	%rax, %rax
	je	.L1661
	movq	%rax, %rsi
	movq	%r12, %rdi
	call	fputs@PLT
	cmpb	$0, (%r12)
	je	.L1503
	movq	%r12, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%r12,%rax)
	je	.L1503
	movq	%rbp, %rsi
	movl	$10, %edi
	call	fputc@PLT
.L1503:
	movq	%rbp, %rdi
	call	fclose@PLT
	movq	%r14, %rdi
	call	astr
	jmp	.L1529
.L1634:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1488
	movq	288(%rsp), %rcx
	movzbl	(%rcx), %eax
	movq	%rcx, %rdx
	testb	%al, %al
	jne	.L1489
	jmp	.L1490
.L1663:
	cmpb	$9, %al
	jg	.L1662
.L1492:
	movzbl	1(%rdx), %eax
	addq	$1, %rdx
	testb	%al, %al
	je	.L1490
.L1489:
	cmpb	$59, %al
	jle	.L1663
	cmpb	$96, %al
	je	.L1493
	cmpb	$124, %al
	jne	.L1492
.L1493:
	leaq	.LC196(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1490:
	leaq	http_tool(%rip), %rdi
	pushq	%rcx
	pushq	%rcx
	call	self_need
	popq	%rcx
	popq	%rcx
	movq	%rcx, %rdi
	call	kit_fetch
	jmp	.L1529
.L1488:
	leaq	.LC195(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1662:
	movabsq	$576461645656622080, %rsi
	btq	%rax, %rsi
	jnc	.L1492
	jmp	.L1493
.L1661:
	movq	%r14, %rsi
	leaq	.LC203(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1551:
	leaq	.LC163(%rip), %r14
	jmp	.L1499
.L1660:
	leaq	.LC19(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1500:
	leaq	.LC10(%rip), %rsi
	movq	%r14, %rdi
	call	fopen_text
	movq	%rax, %r12
	testq	%rax, %rax
	je	.L1605
	movl	$2, %edx
	xorl	%esi, %esi
	movq	%rax, %rdi
	call	fseek@PLT
	movq	%r12, %rdi
	call	ftell@PLT
	xorl	%edx, %edx
	xorl	%esi, %esi
	movq	%r12, %rdi
	movq	%rax, %r14
	call	fseek@PLT
	leaq	1(%r14), %rdi
	call	aalloc
	movq	%r12, %rcx
	movq	%r14, %rdx
	movl	$1, %esi
	movq	%rax, %rbp
	movq	%rax, %rdi
	call	fread@PLT
	movb	$0, 0(%rbp,%r14)
	movq	%r12, %rdi
	movq	%rbp, %r12
	call	fclose@PLT
	testq	%r14, %r14
	je	.L1605
.L1505:
	movzbl	0(%rbp), %eax
	testb	%al, %al
	je	.L1666
	addq	$1, %rbp
	cmpb	$10, %al
	jne	.L1505
	cmpb	$0, 0(%rbp)
	cmovne	%rbp, %r12
	jmp	.L1505
.L1666:
	movq	%r12, %rdi
	call	strlen@PLT
	addq	%r12, %rax
	jmp	.L1508
.L1667:
	movzbl	-1(%rax), %edx
	cmpb	$10, %dl
	je	.L1510
	cmpb	$13, %dl
	jne	.L1509
.L1510:
	movb	$0, -1(%rax)
	subq	$1, %rax
.L1508:
	cmpq	%r12, %rax
	jne	.L1667
.L1509:
	movq	%r12, %rdi
	call	astr
	jmp	.L1529
.L1605:
	leaq	.LC138(%rip), %rdi
	call	astr
	jmp	.L1529
.L1656:
	leaq	4(%rbp), %rdi
	jmp	.Lta1660
.L1655:
	leaq	2(%rbp), %rdi
	jmp	.Lta1660
.L1654:
	leaq	3(%rbp), %rdi
.Lta1660:
	subq	$16, %rsp
	movq	%rdi, (%rsp)
	call	ta_parse_int
	testl	%eax, %eax
	je	.Lta1661
	movl	$1, (%rbx)
	movq	ta_pval(%rip), %rax
	movq	%rax, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	addq	$16, %rsp
	jmp	.L1407
.Lta1661:
	movq	(%rsp), %rdi
	addq	$16, %rsp
	call	astr
	jmp	.L1529
.L1653:
	leaq	.LC34(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1635:
	movq	(%r12), %rsi
	leaq	80(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	movq	96(%rsp), %r14
	leaq	128(%rsp), %rdi
	call	val_of
	movq	16(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	24(%r12), %rsi
	leaq	224(%rsp), %rdi
	movq	192(%rsp), %r15
	call	val_of
	movq	240(%rsp), %rax
	movq	32(%r12), %rsi
	leaq	272(%rsp), %rdi
	movq	%rax, (%rsp)
	call	val_of
	cmpl	$2, 128(%rsp)
	jne	.L1533
	movq	144(%rsp), %rbp
.L1534:
	cmpl	$2, 272(%rsp)
	jne	.L1535
	movq	288(%rsp), %r12
.L1536:
	movq	%r14, %rdi
	movq	%r14, %r13
	call	strlen@PLT
	movq	%rbp, %rdi
	movq	%rax, 8(%rsp)
	call	strlen@PLT
	movq	%r15, %rdi
	movq	%rax, 16(%rsp)
	call	strlen@PLT
	movq	(%rsp), %r14
	movq	%rax, 24(%rsp)
	movq	%r14, %rdi
	call	strlen@PLT
	movq	%r12, %rdi
	movq	%rax, (%rsp)
	call	strlen@PLT
	movq	8(%rsp), %rcx
	movq	16(%rsp), %rdx
	leaq	64(%rcx,%rdx), %rsi
	addq	24(%rsp), %rsi
	addq	(%rsp), %rsi
	addq	%rax, %rsi
	movq	%rsi, %rdi
	movq	%rsi, (%rsp)
	call	aalloc
	pushq	%r12
	movq	%r13, %rcx
	movq	%r15, %r9
	pushq	%r14
	movq	16(%rsp), %rsi
	movq	%rax, %rdi
	movq	%rbp, %r8
	leaq	.LC95(%rip), %rdx
	movq	%rax, 16(%rsp)
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	16(%rsp), %rdi
	xorl	%eax, %eax
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	movl	$2, (%rbx)
	movq	%rax, 8(%rbx)
	movq	%rdi, 16(%rbx)
	movq	%rdx, 24(%rbx)
	movl	%ecx, 32(%rbx)
	popq	%rsi
	popq	%rdi
	jmp	.L1407
.L1530:
	xorl	%r8d, %r8d
	movl	%r8d, noffers(%rip)
	jmp	.L1601
.L1535:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1536
.L1533:
	movq	136(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1534
.L1519:
	movq	(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 272(%rsp)
	jne	.L1521
	movq	288(%rsp), %r14
.L1522:
	movsd	.LC164(%rip), %xmm2
	xorl	%r12d, %r12d
	movl	$-1, %ebp
	movsd	%xmm2, (%rsp)
	jmp	.L1523
.L1527:
	imulq	$24, %r12, %rdx
	addq	offers(%rip), %rdx
	movq	%r14, %rsi
	movq	(%rdx), %rdi
	movq	%rdx, 8(%rsp)
	call	qcmp
	testl	%eax, %eax
	jne	.L1526
	movq	8(%rsp), %rdx
	xorl	%esi, %esi
	movq	8(%rdx), %rdi
	call	strtod@PLT
	movsd	(%rsp), %xmm1
	comisd	%xmm1, %xmm0
	maxsd	%xmm1, %xmm0
	cmova	%r12d, %ebp
	movsd	%xmm0, (%rsp)
.L1526:
	addq	$1, %r12
.L1523:
	cmpl	%r12d, noffers(%rip)
	jg	.L1527
	cmpl	$-1, %ebp
	je	.L1606
	movl	%ebp, %eax
	leaq	.LC205(%rip), %rdi
	imulq	$24, %rax, %rax
	addq	offers(%rip), %rax
	movq	16(%rax), %rcx
	movq	8(%rax), %rsi
	movq	(%rax), %rdx
.L1603:
	call	mk_wire.constprop.0
	jmp	.L1529
.L1521:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1522
.L1511:
	movq	(%r12), %rsi
	leaq	176(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	224(%rsp), %rdi
	call	val_of
	movq	16(%r12), %rsi
	leaq	272(%rsp), %rdi
	call	val_of
	cmpl	$2, 176(%rsp)
	jne	.L1513
	movq	192(%rsp), %r14
.L1514:
	cmpl	$2, 224(%rsp)
	jne	.L1515
	movq	240(%rsp), %rbp
.L1516:
	cmpl	$2, 272(%rsp)
	jne	.L1517
	movq	288(%rsp), %r12
.L1518:
	movl	noffers(%rip), %eax
	movq	offers(%rip), %rdi
	leal	1(%rax), %ecx
	movslq	%ecx, %rdx
	movl	%ecx, 8(%rsp)
	imulq	$24, %rdx, %rdx
	movq	%rdx, %rsi
	movq	%rdx, (%rsp)
	call	fe_realloc
	movq	(%rsp), %rdx
	movl	8(%rsp), %ecx
	movq	%r14, %rdi
	movq	%rax, offers(%rip)
	leaq	-24(%rax,%rdx), %rdx
	movl	%ecx, noffers(%rip)
	movq	%rdx, (%rsp)
	call	astr
	movq	%rbp, %rdi
	movq	%rax, %r15
	call	astr
	movq	%r12, %rdi
	movq	%rax, %r13
	call	astr
	movq	(%rsp), %rdx
	movq	%r12, %rcx
	movq	%rbp, %rsi
	leaq	.LC204(%rip), %rdi
	movq	%r15, (%rdx)
	movq	%r13, 8(%rdx)
	movq	%rax, 16(%rdx)
	movq	%r14, %rdx
	jmp	.L1603
.L1645:
	leaq	.LC23(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1447
	leaq	.LC138(%rip), %rdi
	call	astr
	movq	%rax, %rbp
	jmp	.L1466
.L1644:
	leaq	.LC182(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1447:
	movq	%r14, %rsi
	leaq	.LC183(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1636:
	movl	$46, %esi
	movq	%rbp, %rdi
	call	strrchr@PLT
	testq	%rax, %rax
	je	.L1538
	movq	%rax, %rdx
	movl	$127, %ecx
	leaq	320(%rsp), %rdi
	movq	%rbp, %rsi
	subq	%rbp, %rdx
	cmpq	%rcx, %rdx
	cmova	%rcx, %rdx
	xorl	%r14d, %r14d
	movl	%edx, %ecx
	rep movsb
	movb	$0, 320(%rsp,%rdx)
	leaq	1(%rax), %rcx
	leaq	.LC167(%rip), %rdx
	movl	$128, %esi
	leaq	1856(%rsp), %rdi
	xorl	%eax, %eax
	call	snprintf@PLT
	movl	nfns(%rip), %eax
	movq	fns(%rip), %rdx
	movl	%eax, (%rsp)
	jmp	.L1539
.L1542:
	movq	(%rdx), %rdi
	leaq	320(%rsp), %rsi
	movq	%rdx, 8(%rsp)
	movq	%rdx, %r13
	call	qcmp
	movq	%r13, %rdx
	testl	%eax, %eax
	jne	.L1540
	movq	8(%r13), %rdi
	leaq	1856(%rsp), %rsi
	call	qcmp
	movq	%r13, %rdx
	testl	%eax, %eax
	je	.L1537
.L1540:
	addl	$1, %r14d
	addq	$96, %rdx
.L1539:
	cmpl	(%rsp), %r14d
	jl	.L1542
.L1538:
	leaq	.LCrange(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1538d
	cmpl	$2, %r15d
	jne	.L1538d
	movq	(%r12), %rsi
	leaq	192(%rsp), %rdi
	call	val_of
	movq	8(%r12), %rsi
	leaq	240(%rsp), %rdi
	call	val_of
	cmpl	$1, 192(%rsp)
	jne	.L1538d
	cmpl	$1, 240(%rsp)
	jne	.L1538d
	movq	200(%rsp), %r13
	movq	248(%rsp), %r14
	xorl	%ebp, %ebp
	cmpq	%r14, %r13
	jge	.Lrng0
	movq	%r14, %rbp
	subq	%r13, %rbp
.Lrng0:
	leaq	(%rbp,%rbp,4), %rdi
	salq	$3, %rdi
	call	aalloc
	movq	%rax, %r12
	xorl	%ecx, %ecx
.Lrng1:
	cmpl	%ebp, %ecx
	jge	.Lrng2
	movslq	%ecx, %rdx
	leaq	(%rdx,%rdx,4), %rdx
	movl	$1, (%r12,%rdx,8)
	movq	%r13, 8(%r12,%rdx,8)
	movq	$0, 16(%r12,%rdx,8)
	movq	$0, 24(%r12,%rdx,8)
	movl	$0, 32(%r12,%rdx,8)
	addq	$1, %r13
	addl	$1, %ecx
	jmp	.Lrng1
.Lrng2:
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%r12, 24(%rbx)
	movl	%ebp, 32(%rbx)
	jmp	.L1407
.L1538d:
	/* loan(x) — identity (F-SAFE-04); checker tracks loan separately */
	leaq	.LCloan(%rip), %rsi
	movq	%rbp, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1538e
	cmpl	$1, %r15d
	jne	.L1538e
	movq	(%r12), %rsi
	movq	%rbx, %rdi
	call	val_of
	jmp	.L1407
.L1538e:
	/* E300: check if callee is "mod.member" — emit specific error */
	movq	%rbp, %rdi
	movl	$46, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Leval_unknown
	/* dot found at %rax — split into module (rbp..rax) and member (rax+1) */
	leaq	1(%rax), %rdx		/* member name */
	movq	%rbp, %rsi		/* full "mod.member" — but we need just mod */
	movb	$0, (%rax)		/* NUL-terminate module name in place */
	leaq	.LC300(%rip), %rdi
	xorl	%eax, %eax
	call	die
.Leval_unknown:
	movq	%rbp, %rsi
	leaq	.LC206(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1517:
	movq	280(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	1856(%rsp), %rdi
	leaq	1856(%rsp), %r12
	call	snprintf@PLT
	jmp	.L1518
.L1515:
	movq	232(%rsp), %rcx
	movl	$32, %esi
	xorl	%eax, %eax
	leaq	.LC166(%rip), %rdx
	leaq	320(%rsp), %rdi
	leaq	320(%rsp), %rbp
	call	snprintf@PLT
	jmp	.L1516
.L1513:
	leaq	.LC187(%rip), %rdi
	call	astr
	movq	%rax, %r14
	jmp	.L1514
.L1652:
	leaq	.LC193(%rip), %rdi
	call	astr
	jmp	.L1529
.L1646:
	movq	%r14, %rsi
	leaq	.LC185(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1647:
	leaq	.LC28(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1648:
	leaq	.LC29(%rip), %rdi
	xorl	%eax, %eax
	call	die
.L1651:
	leaq	.LC192(%rip), %rdi
	call	astr
	jmp	.L1529
.L1659:
	addq	$4, %rbp
	leaq	.LC189(%rip), %r12
	jmp	.L1484
.L1658:
	addq	$3, %rbp
	leaq	.LC189(%rip), %r12
	jmp	.L1484
.L1657:
	leaq	.LC32(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.size	kit_core, .-kit_core
	.section .rodata
.Le506s: .string "E506: recursion limit"
.Le505s: .string "E505: quota exhausted"
	.text
	.globl	nat_e505, nat_e506, nat_e507
nat_e506: leaq	.Le506s(%rip), %rdi
	jmp	1f
nat_e505: leaq	.Le505s(%rip), %rdi
	jmp	1f
nat_e507: leaq	.Lenv_ovf(%rip), %rdi
1:	xorl	%eax, %eax
	call	die
	.section	.rodata.str1.1
.LC215:
	.string	"--version"
.LC217:
	.string	"--fmt"
.Lfmt_compact:
	.string	"--compact"
.Lfmt_exe:
	.string	"/proc/self/exe"
.Lfmt_cmd:
	.string	"fmt"
.Lfmt_easy:
	.string	"easy"
.LC218:
	.string	"m %s\n\n"
.LC219:
	.string	"r %s {\n"
.LC220:
	.string	"  %s: I\n"
.LC221:
	.string	"}\n"
.LC222:
	.string	"e %s {\n"
.LC223:
	.string	"  %s\n"
.LC224:
	.string	".f "
.LC225:
	.string	"f "
.LC226:
	.string	"%s("
.LC227:
	.string	"%s: I"
.LC228:
	.string	") > U / io {\n  /* body */\n}\n"
.LC229:
	.string	"harness"
.LC230:
	.string	"li "
.LC231:
	.string	"\n#"
	.section	.rodata.str1.8
	.align 8
.LC232:
	.string	"E540: prose/markdown is not wire\n"
	.section	.rodata.str1.1
.LC233:
	.string	"E542:need-kind\n"
.LC234:
	.string	"\"li\""
.LC235:
	.string	"lyn_intent"
	.section	.rodata.str1.8
	.align 8
.LC236:
	.string	"E540: not a lyn_intent envelope\n"
	.section	.rodata.str1.1
.LC237:
	.string	"\"c\""
.LC238:
	.string	"\"r\""
.LC239:
	.string	"\"b\""
.LC240:
	.string	"\"f\""
.LC241:
	.string	"E542:need-kind-or-fields\n"
.LC242:
	.string	"b "
	.section	.rodata.str1.8
	.align 8
.LC243:
	.byte	123,34,108,105,34,58,49,44,34,107,34,58,34,37,115,34,44,34,99,34,58,37,115,44,34,114,34,58,34,37,115,34,44,34,98,34,58,34,37,115,34,44,34,102,34,58,37,115,125,10,0
	.section	.rodata.str1.1
.LC247:
	.string	"compile: no main"
.LC248:
	.string	"write"
.LC255:
	.string	"--check"
.LC256:
	.string	"--safe-check"
.LC257:
	.string	"check ok"
	.section	.rodata
key_sk:	.string	"sk-"
key_akia: .string	"AKIA"
key_pw:	.string	"password"
key_ok:	.string	"// key-ok:"
key_fmt: .string	"lyn: notice: a text looks like a key at %s:%d\n"
	.comm	key_path,8,8
	.text
/* rdi text, rsi length > eax 1 when a piece looks like a key. The text itself is not printed. */
	.type	key_looks, @function
key_looks:
	xorl	%ecx, %ecx
1:	cmpq	%rsi, %rcx
	jae	8f
	leaq	(%rdi,%rcx), %r8
	movq	%rsi, %r9
	subq	%rcx, %r9
	cmpq	$23, %r9
	jb	2f
	testq	%rcx, %rcx
	je	11f
	movzbl	-1(%r8), %eax
	call	key_inside
	testl	%eax, %eax
	jne	2f
11:	cmpb	$'s', (%r8)
	jne	2f
	cmpb	$'k', 1(%r8)
	jne	2f
	cmpb	$'-', 2(%r8)
	jne	2f
	movl	$3, %r10d
	call	key_token
	cmpl	$23, %eax
	jl	2f
	movl	$1, %eax
	ret
2:	cmpq	$20, %r9
	jb	3f
	testq	%rcx, %rcx
	je	12f
	movzbl	-1(%r8), %eax
	call	key_inside
	testl	%eax, %eax
	jne	3f
12:	cmpb	$'A', (%r8)
	jne	3f
	cmpb	$'K', 1(%r8)
	jne	3f
	cmpb	$'I', 2(%r8)
	jne	3f
	cmpb	$'A', 3(%r8)
	jne	3f
	movl	$4, %r10d
	call	key_token
	cmpl	$20, %eax
	jl	3f
	movl	$1, %eax
	ret
3:	incq	%rcx
	jmp	1b
8:	xorl	%eax, %eax
	ret

/* r8 text, r9 length, r10d start. eax = token length while letters, digits, _ or - continue. */
	.type	key_token, @function
key_token:
	movl	%r10d, %eax
1:	cmpl	%r9d, %eax
	jge	9f
	movzbl	(%r8,%rax), %r11d
	cmpl	$'0', %r11d
	jb	2f
	cmpl	$'9', %r11d
	jbe	3f
2:	cmpl	$'A', %r11d
	jb	4f
	cmpl	$'Z', %r11d
	jbe	3f
4:	cmpl	$'a', %r11d
	jb	5f
	cmpl	$'z', %r11d
	jbe	3f
5:	cmpl	$'_', %r11d
	je	3f
	cmpl	$'-', %r11d
	jne	9f
3:	incl	%eax
	jmp	1b
9:	ret
	.size	key_token, .-key_token

/* eax a byte. eax 1 when that byte can sit inside a key token. */
	.type	key_inside, @function
key_inside:
	cmpl	$'0', %eax
	jb	1f
	cmpl	$'9', %eax
	jbe	8f
1:	cmpl	$'A', %eax
	jb	2f
	cmpl	$'Z', %eax
	jbe	8f
2:	cmpl	$'a', %eax
	jb	3f
	cmpl	$'z', %eax
	jbe	8f
3:	cmpl	$'_', %eax
	je	8f
	cmpl	$'-', %eax
	je	8f
	xorl	%eax, %eax
	ret
8:	movl	$1, %eax
	ret
	.size	key_inside, .-key_inside

/* rdi line start. eax 1 when password is followed by = or : and a value of 6 or more. */
	.type	key_pwline, @function
key_pwline:
	pushq	%rbx
	movq	%rdi, %rbx
1:	cmpb	$0, (%rbx)
	je	8f
	cmpb	$10, (%rbx)
	je	8f
	movq	%rbx, %rdi
	leaq	key_pw(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	je	8f
	/* the word is on this line */
	cmpq	%rbx, %rax
	je	20f
	movzbl	-1(%rax), %edx
	cmpl	$'0', %edx
	jb	21f
	cmpl	$'9', %edx
	jbe	22f
21:	cmpl	$'A', %edx
	jb	23f
	cmpl	$'Z', %edx
	jbe	22f
23:	cmpl	$'a', %edx
	jb	20f
	cmpl	$'z', %edx
	ja	20f
22:	leaq	1(%rax), %rbx
	jmp	1b
20:	movq	%rax, %rcx
2:	cmpb	$0, (%rcx)
	je	8f
	cmpb	$10, (%rcx)
	je	8f
	cmpq	%rbx, %rcx
	jb	8f
	/* stay on the line: strstr may have found a later line */
	movq	%rbx, %rdx
3:	cmpb	$10, (%rdx)
	je	4f
	cmpb	$0, (%rdx)
	je	4f
	cmpq	%rax, %rdx
	je	5f
	incq	%rdx
	jmp	3b
4:	jmp	8f
5:	leaq	8(%rax), %rcx			/* after password */
6:	cmpb	$32, (%rcx)
	je	7f
	cmpb	$'=', (%rcx)
	je	9f
	cmpb	$':', (%rcx)
	je	9f
	/* another password later on the line */
	leaq	1(%rax), %rbx
	jmp	1b
7:	incq	%rcx
	jmp	6b
9:	incq	%rcx
10:	cmpb	$32, (%rcx)
	je	11f
	cmpb	$'=', (%rcx)
	je	11f
	cmpb	$'"', (%rcx)
	je	11f
	cmpb	$'\'', (%rcx)
	jne	12f
11:	incq	%rcx
	jmp	10b
12:	xorl	%edx, %edx
13:	movzbl	(%rcx,%rdx), %eax
	testb	%al, %al
	je	14f
	cmpb	$10, %al
	je	14f
	cmpb	$32, %al
	je	14f
	cmpb	$'"', %al
	je	14f
	cmpb	$'\'', %al
	je	14f
	cmpb	$',', %al
	je	14f
	incq	%rdx
	jmp	13b
14:	cmpq	$6, %rdx
	jb	15f
	movl	$1, %eax
	popq	%rbx
	ret
15:	leaq	1(%rcx), %rbx
	jmp	1b
8:	xorl	%eax, %eax
	popq	%rbx
	ret

/* the checked file: a text that looks like a key is said, and the key is not */
	.type	key_notice, @function
key_notice:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	key_path(%rip), %rdi
	testq	%rdi, %rdi
	je	9f
	call	read_file
	movq	%rax, %rbx
	movl	$1, %r12d			/* line */
	movq	%rbx, %r13			/* line start */
1:	cmpb	$0, (%rbx)
	je	9f
	cmpb	$10, (%rbx)
	jne	2f
	incq	%rbx
	movq	%rbx, %r13
	incl	%r12d
	jmp	1b
2:	cmpq	%r13, %rbx
	je	3f
	incq	%rbx
	jmp	1b
	/* a line that says // key-ok: and a reason is left alone */
3:	movq	%r13, %r14
4:	cmpb	$0, (%r14)
	je	5f
	cmpb	$10, (%r14)
	je	5f
	cmpb	$'/', (%r14)
	jne	6f
	cmpb	$'/', 1(%r14)
	jne	6f
	cmpb	$' ', 2(%r14)
	jne	6f
	cmpb	$'k', 3(%r14)
	jne	6f
	cmpb	$'e', 4(%r14)
	jne	6f
	cmpb	$'y', 5(%r14)
	jne	6f
	cmpb	$'-', 6(%r14)
	jne	6f
	cmpb	$'o', 7(%r14)
	jne	6f
	cmpb	$'k', 8(%r14)
	jne	6f
	cmpb	$':', 9(%r14)
	jne	6f
	xorl	%eax, %eax
	movzbl	10(%r14), %eax
	cmpb	$0, %al
	je	5f
	cmpb	$10, %al
	je	5f
	cmpb	$32, %al
	je	7f
	jmp	8f				/* a reason is there: skip this line */
7:	incq	%r14
	cmpb	$32, (%r14)
	je	7b
	cmpb	$0, (%r14)
	je	5f
	cmpb	$10, (%r14)
	je	5f
	jmp	8f
6:	incq	%r14
	jmp	4b
8:	/* skip to the end of the line */
	cmpb	$0, (%rbx)
	je	9f
	cmpb	$10, (%rbx)
	je	1b
	incq	%rbx
	jmp	8b
5:	movq	%r13, %rdi
	movq	%rbx, %rsi
	subq	%r13, %rsi
	/* length of the line */
	xorl	%esi, %esi
	movq	%r13, %rcx
16:	cmpb	$0, (%rcx)
	je	17f
	cmpb	$10, (%rcx)
	je	17f
	incq	%rcx
	incq	%rsi
	jmp	16b
17:	movq	%r13, %rdi
	call	key_looks
	testl	%eax, %eax
	jne	13f
	movq	%r13, %rdi
	call	key_pwline
	testl	%eax, %eax
	je	14f
13:	leaq	key_fmt(%rip), %rdi
	movq	key_path(%rip), %rsi
	movl	%r12d, %edx
	xorl	%eax, %eax
	call	printf@PLT
14:	/* to the next line */
	cmpb	$0, (%rbx)
	je	9f
	cmpb	$10, (%rbx)
	je	1b
	incq	%rbx
	jmp	14b
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.LChp_ok:
	.string	"hot-patch ok: %d functions change, %d are new\n"
.LCsc_ok:
	.string	"safe-check ok"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	subq	$216, %rsp
	/* #551: line-buffer stdout so output survives a crash / reads well in pipes */
	movq	%rdi, 8(%rsp)
	movq	%rsi, 16(%rsp)
	movq	stdout(%rip), %rdi
	xorl	%esi, %esi
	movl	$1, %edx
	xorl	%ecx, %ecx
	call	setvbuf@PLT
	movq	8(%rsp), %rdi
	movq	16(%rsp), %rsi
	movq	$0, %rax
	movq	%rax, 152(%rsp)
	xorl	%eax, %eax
	movq	%rbx, 168(%rsp)
	cmpl	$1, %edi
	jg	.Lmain_go
	cmpq	$0, self_off(%rip)		/* a program made by --alone */
	jne	.Lmain_go
	testl	%edi, %edi
	je	.L2067
	movq	(%rsi), %rax
	cmpb	$1, (%rax)			/* one of our tools (native_try) */
	jne	.L2067
.Lmain_go:
	movq	8(%rsi), %rbx
	movq	%r12, 184(%rsp)
	movq	%rsi, %r12
	movq	%r13, 192(%rsp)
	movl	%edi, %r13d
	call	native_try
	testl	%eax, %eax
	je	.L1902
	leaq	.LC215(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L2068
	leaq	.LC217(%rip), %rsi
	movq	%rbx, %rdi
	movq	%rbp, 176(%rsp)
	call	qcmp
	movl	%eax, %ebp
	testl	%eax, %eax
	jne	.L1903
	cmpl	$2, %r13d
	je	.L2064
	movq	%r14, 200(%rsp)			/* fmt.S */
	cmpl	$3, %r13d
	jl	.Lfmt_go
	movq	16(%r12), %rdi
	leaq	.LC255(%rip), %rsi		/* --fmt --check: tools/cmd/fmt.lyn, walking in Lyn */
	call	qcmp
	testl	%eax, %eax
	jne	.Lfmt_go
	call	fmt_check_exec
.Lfmt_go:
	movq	16(%r12), %rdi
	xorl	%r14d, %r14d
	leaq	.Lfmt_compact(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$4, %r13d
	jl	.L2064
	incl	%r14d
1:	movslq	%r14d, %rax
	movq	16(%r12,%rax,8), %rdi
	movl	%r14d, %esi
	pushq	%rdi
	pushq	%rsi
	call	opendir@PLT
	testq	%rax, %rax
	je	2f
	movq	%rax, %rdi
	call	closedir@PLT
	popq	%rsi
	popq	%rdi
	call	fmt_check_exec
2:	popq	%rsi
	popq	%rdi
	call	fmt_file
	jmp	.L1905fmt
	movq	cur_mod(%rip), %rsi
	xorl	%eax, %eax
	leaq	.LC218(%rip), %rdi
	call	printf@PLT
	cmpl	$0, nrecs(%rip)
	jle	.L1905
	xorl	%r14d, %r14d
	leaq	.LC221(%rip), %r12
	.p2align 4
	.p2align 3
.L1908:
	movq	recs(%rip), %rax
	movq	%r14, %r13
	leaq	.LC219(%rip), %rdi
	salq	$5, %r13
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	movl	24(%rax), %esi
	testl	%esi, %esi
	jle	.L1906
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1907:
	movq	8(%rax), %rax
	leaq	.LC220(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	recs(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 24(%rax)
	jg	.L1907
.L1906:
	movq	%r12, %rdi
	addq	$1, %r14
	call	puts@PLT
	cmpl	%r14d, nrecs(%rip)
	jg	.L1908
.L1905:
	cmpl	$0, nenums(%rip)
	jle	.L1909
	xorl	%r14d, %r14d
	xorl	%r13d, %r13d
	leaq	.LC221(%rip), %r12
	.p2align 4
	.p2align 3
.L1912:
	movq	enums(%rip), %rax
	leaq	.LC222(%rip), %rdi
	movq	(%rax,%r13), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	movl	16(%rax), %ecx
	testl	%ecx, %ecx
	jle	.L1910
	xorl	%ebx, %ebx
	.p2align 4
	.p2align 3
.L1911:
	movq	8(%rax), %rax
	leaq	.LC223(%rip), %rdi
	movq	(%rax,%rbx,8), %rsi
	xorl	%eax, %eax
	addq	$1, %rbx
	call	printf@PLT
	movq	enums(%rip), %rax
	addq	%r13, %rax
	cmpl	%ebx, 16(%rax)
	jg	.L1911
.L1910:
	movq	%r12, %rdi
	addl	$1, %r14d
	addq	$24, %r13
	call	puts@PLT
	cmpl	nenums(%rip), %r14d
	jl	.L1912
.L1909:
	cmpl	$0, nfns(%rip)
	jle	.L2053
	xorl	%r13d, %r13d
	.p2align 4
	.p2align 3
.L1918:
	movq	fns(%rip), %r12
	addq	%r13, %r12
	cmpb	$0, 16(%r12)
	je	.L1913
	leaq	.LC224(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
.L1914:
	movq	8(%r12), %rsi
	leaq	.LC226(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movl	32(%r12), %edx
	testl	%edx, %edx
	jle	.L1915
	xorl	%ebx, %ebx
	jmp	.L1917
	.p2align 4,,10
	.p2align 3
.L1916:
	movq	%rbx, %rax
	leaq	.LC227(%rip), %rdi
	addq	$1, %rbx
	salq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rsi
	xorl	%eax, %eax
	call	printf@PLT
	cmpl	%ebx, 32(%r12)
	jle	.L1915
.L1917:
	testq	%rbx, %rbx
	je	.L1916
	leaq	.LC165(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1916
.L1903:
	leaq	.LCquantum(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnotquantum
	movq	stdout(%rip), %rsi
	leaq	.LCqstatus(%rip), %rdi
	call	fputs@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lnotquantum:
	leaq	.LClayered(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnotlayered
	movq	stdout(%rip), %rsi
	leaq	.LClayers(%rip), %rdi
	call	fputs@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lnotlayered:
	leaq	.LC229(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	jne	.L1919
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	leaq	.LC191(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lharnessfile
	call	read_stdin
	jmp	.Lharnessgot
.Lharnessfile:
	movq	16(%r12), %rdi
	call	read_file
.Lharnessgot:
	movl	$8388627, %edx
	movq	%rax, %rbx
	movq	%rax, %rbp
	jmp	.L1920
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L1922:
	addq	$1, %rbp
.L1920:
	movzbl	0(%rbp), %r12d
	leal	-9(%r12), %eax
	cmpb	$23, %al
	ja	.L1921
	btq	%rax, %rdx
	jc	.L1922
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1974
.L1933:
	movq	%rbx, %r12
	testq	%rbx, %rbx
	jne	.L1925
	jmp	.L2069
	.p2align 4,,10
	.p2align 3
.L1934:
	movb	$0, (%rax)
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1935
	leaq	1(%r13), %r12
.L1925:
	cmpb	$0, (%r12)
	je	.L1929
	movl	$10, %esi
	movq	%r12, %rdi
	call	strchr@PLT
	movq	%rax, %r13
	testq	%rax, %rax
	jne	.L1934
	movq	%r12, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1935
.L1929:
	cmpb	$123, 0(%rbp)
	je	.L1927
.L2055:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	testq	%rbx, %rbx
	je	.L1932
	xorl	%eax, %eax
	xorl	%r13d, %r13d
	xorl	%r12d, %r12d
	xorl	%ebp, %ebp
	movq	%rax, 24(%rsp)
	movq	%rax, 16(%rsp)
	jmp	.L1931
	.p2align 4,,10
	.p2align 3
.L2070:
	cmpb	$32, 1(%rbx)
	jne	.L1942
	leaq	2(%rbx), %r14
	movq	%r14, %rdi
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	%rbx, %rdx
	movq	%r14, %rsi
	movq	%rax, %rdi
	movq	%rax, %rbp
	call	memcpy@PLT
.L1943:
	testq	%r15, %r15
	je	.L1951
	movb	$10, (%r15)
	leaq	1(%r15), %rbx
.L1931:
	cmpb	$0, (%rbx)
	je	.L1951
	movl	$10, %esi
	movq	%rbx, %rdi
	call	strchr@PLT
	movq	%rax, %r15
	testq	%rax, %rax
	je	.L1940
	movb	$0, (%rax)
.L1940:
	movzbl	(%rbx), %eax
	cmpl	$107, %eax
	je	.L2070
.L1942:
	cmpl	$99, %eax
	jne	.L1945
	cmpb	$32, 1(%rbx)
	jne	.L1945
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r12
	call	memcpy@PLT
	jmp	.L1943
	.p2align 4,,10
	.p2align 3
.L1915:
	leaq	.LC228(%rip), %rdi
	addl	$1, %ebp
	addq	$96, %r13
	call	puts@PLT
	cmpl	nfns(%rip), %ebp
	jl	.L1918
.L2053:
.L1905fmt:
	movq	176(%rsp), %rbp
	movq	200(%rsp), %r14
.L1902:
	movq	152(%rsp), %rax
	subq	$0, %rax
	jne	.L2071
	movq	168(%rsp), %rbx
	movq	184(%rsp), %r12
	xorl	%eax, %eax
	movq	192(%rsp), %r13
	addq	$216, %rsp
	ret
	.p2align 4,,10
	.p2align 3
.L1913:
	leaq	.LC225(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	jmp	.L1914
.L2068:
	leaq	lyn_version(%rip), %rdi
	call	puts@PLT
	jmp	.L1902
.L1919:
	jmp	.L1964
.Lvmopen:
	leaq	.LC12(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.p2align 4,,10
	.p2align 3
.L1945:
	cmpl	$114, %eax
	jne	.L1947
	cmpb	$32, 1(%rbx)
	jne	.L1947
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, %r13
	call	memcpy@PLT
	jmp	.L1943
.L1947:
	movl	$2, %edx
	leaq	.LC242(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2072
	movl	$2, %edx
	leaq	.LC225(%rip), %rsi
	movq	%rbx, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2073
	movzbl	(%rbx), %eax
	testb	%al, %al
	je	.L1943
	cmpb	$108, %al
	je	.L1943
	movq	%rbx, %rdi
	call	is_prose_line
	testl	%eax, %eax
	je	.L1943
.L2066:
	movq	stderr(%rip), %rcx
	movl	$33, %edx
	movl	$1, %esi
	leaq	.LC232(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2072:
	leaq	2(%rbx), %rsi
	movq	%rsi, %rdi
	movq	%rsi, 8(%rsp)
	call	strlen@PLT
	leaq	1(%rax), %rbx
	movq	%rbx, %rdi
	call	aalloc
	movq	8(%rsp), %rsi
	movq	%rbx, %rdx
	movq	%rax, %rdi
	movq	%rax, 16(%rsp)
	call	memcpy@PLT
	jmp	.L1943
.L1951:
	testq	%rbp, %rbp
	je	.L1932
	testq	%r12, %r12
	je	.L1932
	movq	16(%rsp), %r8
	testq	%r13, %r13
	sete	%al
	testq	%r8, %r8
	sete	%dl
	orb	%dl, %al
	jne	.L1932
	movq	24(%rsp), %rax
	testq	%rax, %rax
	je	.L1932
	movq	%rax, %r9
	movq	%rbp, %rsi
	movq	%r13, %rcx
	movq	%r12, %rdx
	leaq	.LC243(%rip), %rdi
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	movq	200(%rsp), %r14
	movq	208(%rsp), %r15
	jmp	.L1902
.L2073:
	leaq	2(%rbx), %rdi
	call	astr
	movq	%rax, 24(%rsp)
	jmp	.L1943
.L1921:
	movq	%rbp, %rdi
	call	is_prose_line
	testl	%eax, %eax
	jne	.L1933
	testb	%r12b, %r12b
	je	.L1929
	cmpb	$123, %r12b
	je	.L1929
.L1974:
	movl	$3, %edx
	leaq	.LC230(%rip), %rsi
	movq	%rbp, %rdi
	call	strncmp@PLT
	testl	%eax, %eax
	je	.L2055
	leaq	.LC231(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1933
	jmp	.L2055
.L1927:
	leaq	.LC234(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L2075
.L1937:
	leaq	.LC186(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1937k
	leaq	.LCkind(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCconf(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCreply(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCbody(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LCfuel(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L2076
	movq	176(%rsp), %rbp
	jmp	.L1902
.L1937k:
	leaq	.LC237(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC238(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC239(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	leaq	.LC240(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	je	.L1938
	movq	stdout(%rip), %rsi
	movq	%rbp, %rdi
	call	fputs@PLT
	movq	%rbp, %rdi
	call	strlen@PLT
	cmpb	$10, -1(%rbp,%rax)
	jne	.L2076
	movq	176(%rsp), %rbp
	jmp	.L1902
.L2076:
	movq	stdout(%rip), %rsi
	movl	$10, %edi
	call	fputc@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.L2075:
	leaq	.LC235(%rip), %rsi
	movq	%rbp, %rdi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.L1937
	movq	stderr(%rip), %rcx
	movl	$32, %edx
	leaq	.LC236(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1964:
	leaq	.LC255(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.L1968
	leaq	.LC256(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsafe_check
	leaq	.LCprof(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lprof
	leaq	.LCcover(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcover
	leaq	.LCcode(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lcode
	leaq	.LCdebug(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Ldebug
	leaq	.LCsafe_own(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lsafe_own
	leaq	.LChot_patch(%rip), %rsi
	movq	%rbx, %rdi
	call	qcmp
	testl	%eax, %eax
	je	.Lhot_patch
	jmp	.L2064
.Lhot_patch:
	/* lyn --hot-patch base.lyn patch.lyn: does the program stand with the functions of the patch in it? It is looked at and not run */
	cmpl	$4, %r13d
	jl	.L2064
	movq	24(%r12), %rax
	movq	%rax, mod_hot(%rip)
	movq	16(%r12), %rdi
	movl	$1, nat_checks(%rip)
	call	load_pipeline
	leaq	32(%rsp), %rdi
	call	vn_run
	leaq	.LChp_ok(%rip), %rdi
	movl	mod_hots(%rip), %esi
	movl	mod_hots+4(%rip), %edx
	xorl	%eax, %eax
	call	printf@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lcover:
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	call	cover_start
	movl	$3, %ebp
	call	own_args
	jmp	.Lsafe_own
.Lcode:
	cmpl	$3, %r13d
	jle	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	movq	24(%r12), %rdi
	call	code_show
	jmp	.L1902
.Lprof:
	cmpl	$2, %r13d
	je	.L2064
	movq	$0, prof_only(%rip)
	cmpl	$3, %r13d
	jl	1f
	movq	16(%r12), %rdi
	leaq	.Lprof_only(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	cmpl	$4, %r13d
	jl	.L2064
	movq	24(%r12), %rax
	movq	%rax, prof_only(%rip)
	movl	$2, %eax
2:	movq	16(%r12,%rax,8), %rdx
	movq	%rdx, (%r12,%rax,8)
	incl	%eax
	cmpl	%r13d, %eax
	jl	2b
	subl	$2, %r13d
1:	cmpl	$2, %r13d
	je	.L2064
	movl	$1, prof_on(%rip)
	movl	$3, %ebp			/* what follows the file is for the program */
	call	own_args
	jmp	.Lsafe_own
.Ldebug:
	/* debug FILE [LINE|FN ...]: stop at the first statement, or at the breakpoints */
	cmpl	$2, %r13d
	je	.L2064
	movl	$1, dbg_on(%rip)
	movl	$1, dbg_mode(%rip)
	movq	%rbp, 176(%rsp)
	movl	$3, %ebp
.Ldebug_a:
	cmpl	%r13d, %ebp
	jge	.Lsafe_own
	movl	$0, dbg_mode(%rip)
	movq	(%r12,%rbp,8), %rdi
	cmpw	$0x2d2d, (%rdi)			/* -- : from here on they are for the program */
	jne	1f
	cmpb	$0, 2(%rdi)
	jne	1f
	incl	%ebp
	call	own_args
	cmpl	$4, %ebp			/* none before it: stop at the first statement */
	jne	.Lsafe_own
	movl	$1, dbg_mode(%rip)
	jmp	.Lsafe_own
1:	call	dbg_add_bp
	incl	%ebp
	jmp	.Ldebug_a
.Lsafe_own:
	/* --safe-own FILE: ownership seals (E570-E572) on every fn, then run (#553) */
	cmpl	$0, dbg_on(%rip)
	jne	.Lsow_sv
	movq	%rbp, 176(%rsp)
.Lsow_sv:
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	call	load_pipeline
	xorl	%ebx, %ebx
	xorl	%ebp, %ebp
	xorl	%r12d, %r12d
.Lsow_l:
	cmpl	nfns(%rip), %ebp
	jge	.Lsow_run
	movslq	%ebp, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	%rax, %r12
	movq	8(%rax), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%r12, %rbx
	movl	dbg_on(%rip), %eax
	orl	prof_on(%rip), %eax
	orl	cover_on(%rip), %eax
	jne	.Lsow_n
	movq	%r12, %rdi
	call	safe_own_scan
.Lsow_n:
	incl	%ebp
	jmp	.Lsow_l
.Lsow_run:
	testq	%rbx, %rbx
	je	.L2079
	cmpl	$0, dbg_on(%rip)
	je	1f
	call	prof_dbg_begin
1:	cmpl	$0, prof_on(%rip)
	je	1f
	call	prof_start
1:
	leaq	32(%rsp), %rdi
	xorl	%edx, %edx
	movq	%rbx, %rsi
	call	fn_call
	movq	176(%rsp), %rbp
	jmp	.L1902
.Lsafe_check:					/* all that --check looks at, and who has each value (E570 to E572). Nothing runs */
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	movl	$1, nat_checks(%rip)
	movl	$1, mist_on(%rip)
	call	load_pipeline
	leaq	32(%rsp), %rdi
	call	vn_run
	movq	16(%r12), %rdi
	call	check_after
	testl	%eax, %eax
	je	.Lsc_after
	movl	$1, %edi
	call	exit@PLT
.Lsc_after:
	movl	nfns(%rip), %r13d
	movq	fns(%rip), %rbp
	xorl	%r12d, %r12d
	xorl	%ebx, %ebx
	jmp	.Lsc_find
.Lsc_next:
	movq	8(%rbp), %rdi
	leaq	.LC85(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	cmove	%rbp, %rbx
	addl	$1, %r12d
	addq	$96, %rbp
.Lsc_find:
	cmpl	%r12d, %r13d
	jg	.Lsc_next
	testq	%rbx, %rbx
	je	.Lsc_ok
	movq	%rbx, %rdi
	call	safe_own_scan
.Lsc_ok:
	leaq	.LCsc_ok(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.L1968:
	cmpl	$2, %r13d
	je	.L2064
	movq	16(%r12), %rdi
	movq	%rdi, pv_file(%rip)
	movl	$1, pv_want(%rip)
	movq	%rdi, key_path(%rip)
	movl	$1, nat_checks(%rip)
	movl	$1, mist_on(%rip)
	call	load_pipeline
	/* all of its functions are made: names that are nobody's are seen there */
	leaq	32(%rsp), %rdi
	call	vn_run
	movq	16(%r12), %rdi
	call	check_after
	testl	%eax, %eax
	je	.Lchk_ok
	movq	16(%r12), %rdi
	call	prove_after
	movl	$1, %edi
	call	exit@PLT
.Lchk_ok:
	call	key_notice
	movq	16(%r12), %rdi
	call	prove_after
	movq	16(%r12), %rdi
	call	less_api
	leaq	.LC257(%rip), %rdi
	call	puts@PLT
	movq	176(%rsp), %rbp
	jmp	.L1902
.L2069:
	cmpb	$123, 0(%rbp)
	je	.L1927
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
.L1932:
	movq	stderr(%rip), %rcx
	movl	$15, %edx
	movl	$1, %esi
	leaq	.LC233(%rip), %rdi
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L1935:
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	jmp	.L2066
.L2067:
	movq	%rbp, 176(%rsp)
	movq	%r12, 184(%rsp)
	movq	%r13, 192(%rsp)
	movq	%r15, 208(%rsp)
.L1904:
	movq	%r14, 200(%rsp)
	call	usage
.L2064:
	movq	%r15, 208(%rsp)
	jmp	.L1904
.L2071:
	movq	%rbp, 176(%rsp)
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	call	abort@PLT
.L1938:
	movq	stderr(%rip), %rcx
	movl	$25, %edx
	leaq	.LC241(%rip), %rdi
	movl	$1, %esi
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	call	fwrite@PLT
	movl	$1, %edi
	call	exit@PLT
.L2079:
	leaq	.LC86(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	movq	%r15, 208(%rsp)
	call	die
.L2078:
	leaq	.LC248(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	call	die
.L2077:
	leaq	.LC247(%rip), %rdi
	xorl	%eax, %eax
	movq	%r14, 200(%rsp)
	call	die
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.type	CSWTCH.368, @object
	.size	CSWTCH.368, 4
CSWTCH.368:
	.byte	5
	.byte	3
	.byte	6
	.byte	4
	.section	.data.rel.ro.local,"aw"
	.align 32
	.set	reg.1,reg.0

	.local	AOT_NL
	.comm	AOT_NL,4,4
	.local	AOT_LOCS
	.comm	AOT_LOCS,512,32
	.local	AOT_NS
	.comm	AOT_NS,4,4
	.local	AOT_STRS
	.pushsection .bss.z,"aw",@nobits
	.balign	32
	.popsection
	.comm	env_cap,4,4
	.globl	env_n
	.comm	env_n,4,4
	.comm	call_depth,4,4
	.comm	chk_n,4,4
	.local	chk_nm
	.comm	chk_nm,1024,8
	.local	chk_ty
	.comm	chk_ty,512,4
	.pushsection .bss.zz,"aw",@nobits
	.balign	32
	.popsection
	.globl	env
	.comm	env,8,8
	.local	noffers
	.comm	noffers,4,4
	.local	offers
	.comm	offers,8,8
	.comm	nloaded,4,4
	.comm	loaded,8,8
	.section	.data.rel.local,"aw"
	.align 8
	.globl	cur_mod
	.type	cur_mod, @object
	.size	cur_mod, 8
cur_mod:
	.quad	.LC139
	.local	vm_keep
	.comm	vm_keep,4,4
	.local	vm_c_op
	.comm	vm_c_op,4,4
	.local	vm_c_i
	.comm	vm_c_i,4,4
	.local	vm_c_fn
	.comm	vm_c_fn,8,8
	.local	vm_p0
	.comm	vm_p0,64,8
	.local	fn_cap
	.comm	fn_cap,4,4
	.globl	nfns
	.comm	nfns,4,4
	.globl	fns
	.comm	fns,8,8
	.comm	hot_fn_replace,4,4
	.globl	nenums
	.comm	nenums,4,4
	.globl	enums
	.comm	enums,8,8
	.globl	nrecs
	.comm	nrecs,4,4
	.globl	recs
	.comm	recs,8,8
	.globl	tp
	.comm	tp,4,4
	.comm	tok_cap,4,4
	.comm	tok_n,4,4
	.globl	toks
	.comm	toks,8,8
	.data
	.align 4
	.type	line_no, @object
	.size	line_no, 4
line_no:
	.long	1
	.comm	src_i,8,8
	.comm	src_n,8,8
	.comm	src,8,8
	.local	arena_cap
	.comm	arena_cap,8,8
	.globl	arena_n
	.comm	arena_n,8,8
	.globl	arena
	.comm	arena,8,8
	.local	ta_iobuf
	.comm	ta_iobuf,32,1
	.local	ta_pval
	.comm	ta_pval,8,8
	.globl	cur_src_path
	.comm	cur_src_path,8,8
	.local	fmt_av
	.comm	fmt_av,512,8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC164:
	.long	0
	.long	-1074790400
	.ident	"GCC: (GNU) 16.2.1 20260810"
	.section	.note.GNU-stack,"",@progbits

/* used by jit.S */
	.globl	env_push, env, env_n, env_cap, fns, nfns, chk_mod, chk_fn, call_depth, die, find_fn
	.globl	run_mod_arr, run_fn_arr, run_loc_arr, run_env_arr, aalloc
	.globl	ty_find
	.globl	toks, tok_n, tp, parse_cmp0
	.comm	chk_loops, 4, 4
	.text
.Lck_noloop:
	leaq	wo_break(%rip), %rsi
	leaq	wo_cont(%rip), %rax
	cmpl	$8, (%rbx)
	cmovne	%rax, %rsi
	leaq	.Lck_nl(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
.Lck_nl: .string "E304: `%s` outside of a loop"
	.text
/* lyn --fmt --check ... becomes lyn fmt --check ... so the walk is tools/cmd/fmt.lyn */
	.type	fmt_check_exec, @function
fmt_check_exec:
	pushq	%rbx
	leaq	fmt_av(%rip), %rbx
	leaq	.Lfmt_exe(%rip), %rax
	movq	%rax, (%rbx)
	leaq	.Lfmt_cmd(%rip), %rax
	movq	%rax, 8(%rbx)
	movl	$2, %ecx
1:	cmpl	%r13d, %ecx
	jge	2f
	movslq	%ecx, %rax
	movq	(%r12,%rax,8), %rdx
	movq	%rdx, (%rbx,%rax,8)
	incl	%ecx
	cmpl	$62, %ecx
	jl	1b
2:	movslq	%ecx, %rax
	movq	$0, (%rbx,%rax,8)
	leaq	.Lfmt_exe(%rip), %rdi
	movq	%rbx, %rsi
	call	execv@PLT
	movl	$2, %edi
	call	exit@PLT
	.size	fmt_check_exec, .-fmt_check_exec
	/* lyn easy FILE, rdi: the layout of the easy form is written in Lyn */
	.globl	fmt_easy_exec
	.type	fmt_easy_exec, @function
fmt_easy_exec:
	leaq	fmt_av(%rip), %rbx
	movq	%rdi, 16(%rbx)
	leaq	.Lfmt_exe(%rip), %rax
	movq	%rax, (%rbx)
	leaq	.Lfmt_easy(%rip), %rax
	movq	%rax, 8(%rbx)
	movl	$3, %ecx
	jmp	2b
	.size	fmt_easy_exec, .-fmt_easy_exec

	/* the arguments from number ebp on, of r13d at r12, are the ones that args() gives */
	.type	own_args, @function
own_args:
	leaq	(%r12,%rbp,8), %rax
	movq	%rax, tx_argv(%rip)
	movl	%r13d, %eax
	subl	%ebp, %eax
	jns	1f
	xorl	%eax, %eax
1:	movl	%eax, tx_argc(%rip)
	ret

	.section .rodata
	.balign	8
	.short	0				/* one before: what comes before the text */
	.short	0, 0, 0
lx_kinds:				/* each byte: 8 letter or digit, 1024 letter, 2048 digit */
	.fill	48, 2, 0
	.fill	10, 2, 2056
	.fill	7, 2, 0
	.fill	26, 2, 1032
	.fill	6, 2, 0
	.fill	26, 2, 1032
	.fill	133, 2, 0
	.text

/* lyn --check FILE: after the types, run tools/aftercheck.lyn.
   The compiler already has every loaded path in `loaded`.
   --check is the compiler, not a --alone program: aftercheck.lyn is read from LYN_ROOT, as tools/cmd is.
   It is not one of im_tools (fetch, markup, gui). If it is not on disk, --check fails. */
	.section	.rodata.str1.1
.Lck_r:		.string	"r"
.Lck_cap:	.string	"/// @capsule "
.Lck_cnf:	.string	"/// @conf "
.Lck_tool:	.string	"/tools/aftercheck.lyn"
.Lck_steps:	.string	"LYN_STEPS"
.Lck_mem:	.string	"LYN_MEM_LIMIT"
.Lck_bin:	.string	"/aftercheck"
.Lck_sys:	.string	"/std/sys.lyn"
.Lck_proc:	.string	"/std/proc.lyn"
.Lck_aot:	.string	"--aot"
.Lck_o:	.string	"-o"
.Lck_guard:	.string	"LYN_CA_BUILD"
.Lck_one:	.string	"1"
.Lck_tmp:	.string	"%s.%d"
.Lck_null:	.string	"/dev/null"
.Lck_lock:	.string	".lock"
.Lck_exe:	.string	"/proc/self/exe"
.Lck_miss:	.string	"lyn: --check: cannot start tools/aftercheck.lyn\n"
.Lck_fork:	.string	"lyn: --check: cannot start the check of capsules and configuration\n"
	.text
	.type	check_file_has, @function
/* rdi=path > eax 1 when the file has a capsule or conf marker */
check_file_has:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	leaq	.Lck_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lcfh_yes
	movq	%rax, %rbx
	movq	%rbx, %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	fseek@PLT
	movq	%rbx, %rdi
	call	ftell@PLT
	movq	%rax, %r13
	cmpq	$0, %r13
	jle	.Lcfh_close0
	cmpq	$16777216, %r13
	jg	.Lcfh_close1
	movq	%rbx, %rdi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	fseek@PLT
	leaq	1(%r13), %rdi
	call	malloc@PLT
	testq	%rax, %rax
	je	.Lcfh_close1
	movq	%rax, %r12
	movq	%r12, %rdi
	movq	%r13, %rsi
	movl	$1, %edx
	movq	%rbx, %rcx
	call	fread@PLT
	movb	$0, (%r12,%r13)
	movq	%rbx, %rdi
	call	fclose@PLT
	movq	%r12, %rdi
	leaq	.Lck_cap(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.Lcfh_free1
	movq	%r12, %rdi
	leaq	.Lck_cnf(%rip), %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jne	.Lcfh_free1
	movq	%r12, %rdi
	call	free@PLT
	xorl	%eax, %eax
	jmp	.Lcfh_out
.Lcfh_free1:
	movq	%r12, %rdi
	call	free@PLT
	movl	$1, %eax
	jmp	.Lcfh_out
.Lcfh_close0:
	movq	%rbx, %rdi
	call	fclose@PLT
	xorl	%eax, %eax
	jmp	.Lcfh_out
.Lcfh_close1:
	movq	%rbx, %rdi
	call	fclose@PLT
.Lcfh_yes:
	movl	$1, %eax
.Lcfh_out:
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	check_file_has, .-check_file_has

	.type	check_need, @function
/* > eax 1: aftercheck always runs, for an unused import, a loop that never runs, and a value nobody looks at */
check_need:
	movl	$1, %eax
	ret
	.size	check_need, .-check_need

	.globl	check_after
	.type	check_after, @function
/* rdi=FILE > eax 0 go on, 1 stop */
check_after:
	pushq	%rbx
	pushq	%r12
	subq	$16896, %rsp
	movq	%rdi, %r12
	movl	$0, 16856(%rsp)		/* 1 when the saved aftercheck can run */
	call	check_need
	testl	%eax, %eax
	je	.Lca_ok
	leaq	.Lck_exe(%rip), %rdi
	movq	%rsp, %rsi
	movl	$4095, %edx
	call	readlink@PLT
	cmpq	$0, %rax
	jle	.Lca_fail_miss
	movb	$0, (%rsp,%rax)
	call	lyn_root
	movq	%rax, %rsi
	leaq	4096(%rsp), %rdi
	call	strcpy@PLT
	leaq	4096(%rsp), %rdi
	leaq	.Lck_tool(%rip), %rsi
	call	strcat@PLT
	leaq	4096(%rsp), %rdi
	leaq	.Lck_r(%rip), %rsi
	call	fopen@PLT
	testq	%rax, %rax
	je	.Lca_fail_miss
	movq	%rax, %rdi
	call	fclose@PLT
	leaq	.Lck_guard(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	jne	.Lca_ready			/* this process is the build of the saved aftercheck: read the text */
	/* the saved aftercheck, beside this binary: built once, and again when aftercheck.lyn, sys, proc or this binary is newer */
	leaq	8192(%rsp), %rdi
	movq	%rsp, %rsi
	call	strcpy@PLT
	leaq	8192(%rsp), %rdi
	call	strlen@PLT
	leaq	8192(%rsp), %rdi
	addq	%rax, %rdi
1:	cmpq	%rsp, %rdi
	jbe	2f
	cmpb	$'/', -1(%rdi)
	je	2f
	decq	%rdi
	jmp	1b
2:	movb	$0, -1(%rdi)			/* drop the slash: the directory, then /aftercheck */
	leaq	8192(%rsp), %rdi
	leaq	.Lck_bin(%rip), %rsi
	call	strcat@PLT
	leaq	8192(%rsp), %rdi
	leaq	12288(%rsp), %rsi
	call	stat@PLT
	testl	%eax, %eax
	jne	.Lca_build
.Lca_have:
	movq	12376(%rsp), %rbx		/* cache mtime */
	leaq	4096(%rsp), %rdi
	call	.Lca_newer
	testl	%eax, %eax
	jne	.Lca_build
	movq	%rsp, %rdi
	call	.Lca_newer
	testl	%eax, %eax
	jne	.Lca_build
	call	lyn_root
	movq	%rax, %rsi
	leaq	12432(%rsp), %rdi
	call	strcpy@PLT
	leaq	12432(%rsp), %rdi
	leaq	.Lck_sys(%rip), %rsi
	call	strcat@PLT
	leaq	12432(%rsp), %rdi
	call	.Lca_newer
	testl	%eax, %eax
	jne	.Lca_build
	call	lyn_root
	movq	%rax, %rsi
	leaq	12432(%rsp), %rdi
	call	strcpy@PLT
	leaq	12432(%rsp), %rdi
	leaq	.Lck_proc(%rip), %rsi
	call	strcat@PLT
	leaq	12432(%rsp), %rdi
	call	.Lca_newer
	testl	%eax, %eax
	jne	.Lca_build
	movl	$1, 16856(%rsp)
	jmp	.Lca_ready
.Lca_build:
	/* one build at a time: a second --check waits, then uses the saved checker */
	leaq	12432(%rsp), %rdi
	leaq	8192(%rsp), %rsi
	call	strcpy@PLT
	leaq	12432(%rsp), %rdi
	leaq	.Lck_lock(%rip), %rsi
	call	strcat@PLT
	leaq	12432(%rsp), %rdi
	movl	$493, %esi
	call	mkdir@PLT
	testl	%eax, %eax
	je	.Lca_mine
	movl	$500, %ebx
.Lca_wait:
	testl	%ebx, %ebx
	je	.Lca_ready
	decl	%ebx
	movq	$0, 16864(%rsp)
	movq	$20000000, 16872(%rsp)
	leaq	16864(%rsp), %rdi
	xorl	%esi, %esi
	call	nanosleep@PLT
	leaq	12432(%rsp), %rdi
	leaq	12288(%rsp), %rsi
	call	stat@PLT
	testl	%eax, %eax
	je	.Lca_wait
	leaq	8192(%rsp), %rdi
	leaq	12288(%rsp), %rsi
	call	stat@PLT
	testl	%eax, %eax
	jne	.Lca_ready
	leaq	8192(%rsp), %rdi
	leaq	12288(%rsp), %rsi
	call	stat@PLT
	jmp	.Lca_have
.Lca_mine:
	call	getpid@PLT
	leaq	16528(%rsp), %rdi
	movl	$255, %esi
	leaq	.Lck_tmp(%rip), %rdx
	leaq	8192(%rsp), %rcx
	movl	%eax, %r8d
	xorl	%eax, %eax
	call	snprintf@PLT
	call	fork@PLT
	testl	%eax, %eax
	js	.Lca_unlock
	jne	3f
	call	.Lca_free
	leaq	.Lck_guard(%rip), %rdi
	leaq	.Lck_one(%rip), %rsi
	movl	$1, %edx
	call	setenv@PLT
	leaq	.Lck_null(%rip), %rdi
	movl	$1, %esi
	xorl	%edx, %edx
	call	open@PLT
	testl	%eax, %eax
	js	4f
	movl	%eax, %ebx
	movl	%ebx, %edi
	movl	$1, %esi
	call	dup2@PLT
	movl	%ebx, %edi
	movl	$2, %esi
	call	dup2@PLT
	movl	%ebx, %edi
	call	close@PLT
4:	movq	%rsp, %rax
	movq	%rax, 16784(%rsp)
	leaq	.Lck_aot(%rip), %rax
	movq	%rax, 16792(%rsp)
	leaq	4096(%rsp), %rax
	movq	%rax, 16800(%rsp)
	leaq	.Lck_o(%rip), %rax
	movq	%rax, 16808(%rsp)
	leaq	16528(%rsp), %rax
	movq	%rax, 16816(%rsp)
	movq	$0, 16824(%rsp)
	movq	%rsp, %rdi
	leaq	16784(%rsp), %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
3:	movl	%eax, %ebx
	leaq	16848(%rsp), %rsi
	movl	%ebx, %edi
	xorl	%edx, %edx
	call	waitpid@PLT
	movl	16848(%rsp), %eax
	testl	$0x7f, %eax
	jne	.Lca_drop
	shrl	$8, %eax
	testl	%eax, %eax
	jne	.Lca_drop
	leaq	16528(%rsp), %rdi
	leaq	8192(%rsp), %rsi
	call	rename@PLT
	testl	%eax, %eax
	jne	.Lca_drop
	movl	$1, 16856(%rsp)
	jmp	.Lca_unlock
.Lca_drop:
	leaq	16528(%rsp), %rdi
	call	unlink@PLT
.Lca_unlock:
	leaq	12432(%rsp), %rdi
	call	rmdir@PLT
	jmp	.Lca_ready
.Lca_ready:
	call	fork@PLT
	testl	%eax, %eax
	js	.Lca_fail_fork
	je	.Lca_child
	movl	%eax, %ebx
	leaq	16848(%rsp), %rsi
	movl	%ebx, %edi
	xorl	%edx, %edx
	call	waitpid@PLT
	movl	16848(%rsp), %eax
	movl	%eax, %ecx
	andl	$0x7f, %ecx
	jne	.Lca_bad
	shrl	$8, %eax
	andl	$0xff, %eax
	jmp	.Lca_end
.Lca_free:					/* the limits of the program that is checked are not those of who checks it (#871) */
	subq	$8, %rsp
	leaq	.Lck_steps(%rip), %rdi
	call	unsetenv@PLT
	leaq	.Lck_mem(%rip), %rdi
	call	unsetenv@PLT
	addq	$8, %rsp
	ret
.Lca_child:
	call	.Lca_free
	cmpl	$0, 16856(%rsp)
	je	1f
	leaq	8192(%rsp), %rax
	movq	%rax, 16784(%rsp)
	movq	%r12, 16792(%rsp)
	movq	$0, 16800(%rsp)
	leaq	8192(%rsp), %rdi
	leaq	16784(%rsp), %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
1:	movq	%rsp, %rax
	movq	%rax, 16784(%rsp)
	leaq	4096(%rsp), %rax
	movq	%rax, 16792(%rsp)
	movq	%r12, 16800(%rsp)
	movq	$0, 16808(%rsp)
	movq	%rsp, %rdi
	leaq	16784(%rsp), %rsi
	call	execv@PLT
	movl	$127, %edi
	call	_exit@PLT
.Lca_fail_miss:
	leaq	.Lck_miss(%rip), %rdi
	movq	stderr(%rip), %rsi
	call	fputs@PLT
	jmp	.Lca_bad
.Lca_fail_fork:
	leaq	.Lck_fork(%rip), %rdi
	movq	stderr(%rip), %rsi
	call	fputs@PLT
.Lca_bad:
	movl	$1, %eax
	jmp	.Lca_end
.Lca_ok:
	xorl	%eax, %eax
.Lca_end:
	addq	$16896, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	check_after, .-check_after
/* rdi a path. eax 1 when it is missing or newer than the cache mtime in rbx */
.Lca_newer:
	pushq	%rdi
	subq	$144, %rsp
	movq	144(%rsp), %rdi
	movq	%rsp, %rsi
	call	stat@PLT
	movl	$1, %edx
	testl	%eax, %eax
	jne	1f
	xorl	%edx, %edx
	cmpq	%rbx, 88(%rsp)
	jle	1f
	movl	$1, %edx
1:	movl	%edx, %eax
	addq	$144, %rsp
	popq	%rdi
	ret
/* #1009: after vn_run, if FILE.api is there, run lyn api --check FILE from LYN_ROOT. No saved API: nothing. */
	.type	less_api, @function
	.globl	less_api
less_api:
	pushq	%rbx
	pushq	%r12
	subq	$4112, %rsp			/* 0 api path 4096, 4096 status */
	movq	%rdi, %r12
	movq	%rsp, %rdi
	movl	$4095, %esi
	leaq	la_fmt(%rip), %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	cmpl	$4095, %eax
	jge	.Lla_long
	movq	%rsp, %rdi
	call	strlen@PLT
	cmpq	$4, %rax
	jbe	.Lla_out
	cmpl	$0x6e796c2e, -4(%rsp,%rax)
	jne	.Lla_out
	movb	$'a', -3(%rsp,%rax)
	movb	$'p', -2(%rsp,%rax)
	movb	$'i', -1(%rsp,%rax)
	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	access@PLT
	testl	%eax, %eax
	jne	.Lla_out
	call	fork@PLT
	testl	%eax, %eax
	js	.Lla_fork
	jne	.Lla_wait
	call	.Lca_free
	movq	%r12, %rdi
	movq	%rsp, %rsi
	call	realpath@PLT
	testq	%rax, %rax
	cmovzq	%r12, %rax
	movq	%rax, %r12
	call	lyn_root
	movq	%rax, %rdi
	call	chdir@PLT
	leaq	la_exe(%rip), %rdi
	leaq	la_exe(%rip), %rsi
	leaq	la_api(%rip), %rdx
	leaq	la_chk(%rip), %rcx
	movq	%r12, %r8
	xorl	%r9d, %r9d
	xorl	%eax, %eax
	call	execl@PLT
	movq	stderr(%rip), %rsi
	leaq	la_norun(%rip), %rdi
	call	fputs@PLT
	movl	$127, %edi
	call	_exit@PLT
.Lla_wait:
	movl	%eax, %edi
	leaq	4096(%rsp), %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	testl	%eax, %eax
	js	.Lla_waitf
	movl	4096(%rsp), %eax
	movl	%eax, %ebx
	andl	$0x7f, %ebx
	jne	.Lla_sig
	shrl	$8, %eax
	andl	$0xff, %eax
	testl	%eax, %eax
	je	.Lla_out
	jmp	.Lla_bad
.Lla_long:
	leaq	la_long(%rip), %rdi
	jmp	.Lla_say
.Lla_fork:
	leaq	la_forkm(%rip), %rdi
	jmp	.Lla_say
.Lla_waitf:
	leaq	la_waitm(%rip), %rdi
	jmp	.Lla_say
.Lla_sig:
	leaq	la_sigm(%rip), %rdi
.Lla_say:
	movq	%rdi, %rbx
	movq	stderr(%rip), %rsi
	movq	%rbx, %rdi
	call	fputs@PLT
.Lla_bad:
	movl	$1, %edi
	call	exit@PLT
.Lla_out:
	addq	$4112, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	less_api, .-less_api
/* lyn --check FILE: after the types, lyn prove FILE. A failed range or contract stops the check. */
	.type	prove_after, @function
	.globl	prove_after
prove_after:
	pushq	%rbx
	pushq	%r12
	subq	$4112, %rsp
	movq	%rdi, %r12
	movq	%r12, %rdi
	movq	%rsp, %rsi
	call	stat@PLT
	testl	%eax, %eax
	jne	.Lpv_out
	movl	24(%rsp), %eax
	andl	$0xf000, %eax
	cmpl	$0x8000, %eax
	jne	.Lpv_out			/* a pipe or stdin is not a file prove can open again */
	call	fork@PLT
	testl	%eax, %eax
	js	.Lpv_fork
	jne	.Lpv_wait
	call	.Lca_free
	movq	%r12, %rdi
	movq	%rsp, %rsi
	call	realpath@PLT
	testq	%rax, %rax
	cmovzq	%r12, %rax
	movq	%rax, %r12
	call	lyn_root
	movq	%rax, %rdi
	call	chdir@PLT
	leaq	pv_exe(%rip), %rdi
	leaq	pv_exe(%rip), %rsi
	leaq	pv_cmd(%rip), %rdx
	movq	%r12, %rcx
	xorl	%r8d, %r8d
	xorl	%eax, %eax
	call	execl@PLT
	movq	stderr(%rip), %rsi
	leaq	pv_norun(%rip), %rdi
	call	fputs@PLT
	movl	$127, %edi
	call	_exit@PLT
.Lpv_wait:
	movl	%eax, %edi
	leaq	4096(%rsp), %rsi
	xorl	%edx, %edx
	call	waitpid@PLT
	testl	%eax, %eax
	js	.Lpv_wait
	movl	4096(%rsp), %eax
	movl	%eax, %ebx
	andl	$0x7f, %ebx
	jne	.Lpv_sig
	shrl	$8, %eax
	andl	$0xff, %eax
	testl	%eax, %eax
	je	.Lpv_out
	movl	$1, %edi
	call	exit@PLT
.Lpv_fork:
	leaq	pv_forkm(%rip), %rdi
	jmp	.Lpv_say
.Lpv_sig:
	leaq	pv_sigm(%rip), %rdi
.Lpv_say:
	movq	%rdi, %rbx
	movq	stderr(%rip), %rsi
	movq	%rbx, %rdi
	call	fputs@PLT
	movl	$1, %edi
	call	exit@PLT
.Lpv_out:
	addq	$4112, %rsp
	popq	%r12
	popq	%rbx
	ret
	.size	prove_after, .-prove_after
	.section .rodata
pv_exe:	.string	"/proc/self/exe"
pv_cmd:	.string	"prove"
pv_norun: .string	"lyn: prove did not run\n"
pv_forkm: .string	"lyn: prove could not start\n"
pv_sigm: .string	"lyn: prove was stopped\n"
la_fmt:	.string	"%s"
la_exe:	.string	"/proc/self/exe"
la_api:	.string	"api"
la_chk:	.string	"--check"
la_norun: .string	"lyn: api --check did not run\n"
la_long: .string	"lyn: the path of the saved API is too long\n"
la_forkm: .string	"lyn: api --check could not start\n"
la_waitm: .string	"lyn: api --check did not end\n"
la_sigm: .string	"lyn: api --check was stopped\n"
	.text

