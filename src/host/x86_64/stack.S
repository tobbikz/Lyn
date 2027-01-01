/* stack.S — a function that runs on a stack of its own, and stops and goes on (docs/TASKS.md, #782). std/task.lyn decides who runs: this only changes the stack.
 *
 *   stack_new(f) > I     a stack for the function f, that has not begun
 *   stack_go(h) > I      the main stack goes to h, and comes back when h does stack_go(0) or f ends: 1 it stopped, 0 it ended
 *   stack_gave(h)        what f gave
 *   stack_free(h) > I    h ended, or never began: its memory is for the next one
 *   keep_new(v) > I      a number for a value of any type, that lives until keep_free: what several tasks hold together (the channels of std/task.lyn)
 *   keep_get(k)          that value
 *   keep_free(k) > I
 *   stack_room(f) > I    4096 bytes for who decides, the same ones each time; f 0 only says where. From then on sleep_ms(n) of a program that has tasks is f(n)
 *
 * A stack that waits has on it all that is of its calls: the registers, the rows of who called whom (run_fn_arr and the others) and the names of slow code
 * (env), as they are at the same place for every stack.
 *
 * There are few places for a stack, SK_REGS, and all that are more take turns in them. Who waits stays where it is until somebody else needs that place: then
 * what it uses of it goes to memory of malloc without its zeros, that are half of it, and comes back to the same address before it goes on (sk_take). So
 * 10,000 that wait do not have 10,000 stacks. Nobody has an address of the stack of another one: a closure takes values along, and what tasks share is of malloc.
 * The collector marks what is in its place from where it stopped to its end (gc_stacks), and what is out of it with the rest of the memory of malloc.
 * It is in assembly because it changes rsp, and nothing written in Lyn can.
 */
	.section	.note.GNU-stack,"",@progbits
	.set	SK_ALL, 1<<20			/* 1 MB of addresses; what is touched is memory */
	.set	SK_LEFT, 128<<10		/* for what the last call calls (stack_low) */
	.set	SK_REGS, 256			/* places for a stack: up to so many tasks nobody has to move */
	/* the row, of malloc */
	.set	KSAVE, 0			/* what it uses of its stack, when somebody else is in its place. 0 it is there */
	.set	KREG, 8				/* its place */
	.set	KRSP, 16			/* where it stopped */
	.set	KIS, 24				/* 0 it has not begun  1 it waits  2 it runs  3 it ended  4 free */
	.set	KDEEP, 28			/* how many calls of who made it are kept in KWHO */
	.set	KF, 32				/* f, until it begins, 40, and there what it gave */
	.set	KGAVE, 32
	.set	KWHO, 72			/* those calls, the last one first: function and line, 12 each */
	.set	KWHOS, 10
	.set	KMARK, 192			/* it is a row: this is where it is, with its bits the other way */
	.set	SK_ROW, 200

	.bss
	.balign	16
	.globl	sk_now
sk_now:	.skip	8				/* the row of who runs, 0 the main stack */
sk_regs: .skip	24*SK_REGS			/* the places: where each one ends, the row of who is in it, how many are of it */
sk_n:	.skip	8				/* how many live */
sk_hub:	.skip	8				/* the main stack, while another runs: where it stopped, and what these were */
sk_hbase: .skip	8
sk_hlow: .skip	8
sk_win:	.skip	4				/* 1 Windows wants to know where the stack is  2 it does not */
	.skip	4
sk_nap:	.skip	40				/* the function of stack_room */
	.globl	sk_replay
	.balign	8
sk_room: .skip	4080				/* and its last 16 bytes: the clock of LYN_REPLAY=N */
sk_replay: .skip 8				/* 0 nobody looked  1 it is on  2 it is not */
	.globl	sk_asked
sk_clock: .skip	8				/* ms: it goes on only when all the tasks wait, and then to when the first of them ends */
sk_asked: .skip	8				/* how many times somebody asked for it: each 1024 it is 1 ms later */
	.text

/* ---- what is of the calls of a stack goes on it, and comes back ---- */
/* it stays on the stack: 0 calls  4 names  8 jstale  16 chk_mod  24 chk_fn, then 32 for each call, then the names. rbx how much  > rsp there. It is entered by a jump, and
 * goes on at r11 */
sk_out:
	movslq	call_depth(%rip), %rax
	movl	$4095, %ecx
	cmpq	%rcx, %rax
	cmovg	%rcx, %rax
	movslq	env_n(%rip), %rdx
	movq	%rax, %rbx
	shlq	$5, %rbx
	leaq	(%rdx,%rdx,2), %rcx
	shlq	$4, %rcx
	leaq	32+15(%rbx,%rcx), %rbx
	andq	$-16, %rbx
	leaq	-SK_LEFT/2(%rsp), %r8		/* is there room? */
	subq	%rbx, %r8
	movq	stack_low(%rip), %r9
	subq	$SK_LEFT, %r9
	cmpq	%r9, %r8
	jb	nat_deep
	subq	%rbx, %rsp
	movl	call_depth(%rip), %ecx
	movl	%ecx, (%rsp)
	movl	%edx, 4(%rsp)
	movl	jstale(%rip), %ecx
	movl	%ecx, 8(%rsp)
	movq	chk_mod(%rip), %rcx
	movq	%rcx, 16(%rsp)
	movq	chk_fn(%rip), %rcx
	movq	%rcx, 24(%rsp)
	movq	%rdx, %r10
	leaq	32(%rsp), %r8
	leaq	run_fn_arr(%rip), %rsi
	leaq	run_mod_arr(%rip), %rdi
	leaq	run_env_arr(%rip), %r9
	leaq	run_loc_arr(%rip), %rcx
	leaq	sp_fuelarr(%rip), %rbp
	testq	%rax, %rax
	jle	2f
1:	movq	(%rsi,%rax,8), %rdx
	movq	%rdx, (%r8)
	movq	(%rdi,%rax,8), %rdx
	movq	%rdx, 8(%r8)
	movl	(%r9,%rax,4), %edx
	movl	%edx, 16(%r8)
	movl	(%rcx,%rax,4), %edx
	movl	%edx, 20(%r8)
	movq	-8(%rbp,%rax,8), %rdx
	movq	%rdx, 24(%r8)
	addq	$32, %r8
	decq	%rax
	jnz	1b
2:	movq	env(%rip), %rsi
	movq	%r8, %rdi
	leaq	(%r10,%r10,2), %rcx
	shlq	$1, %rcx
	rep movsq
	jmp	*%r11
/* the same back, from rsp on */
sk_in:
	movslq	(%rsp), %rax
	movl	%eax, call_depth(%rip)
	movslq	4(%rsp), %r10
	movl	%r10d, env_n(%rip)
	movl	8(%rsp), %ecx
	movl	%ecx, jstale(%rip)
	movq	16(%rsp), %rcx
	movq	%rcx, chk_mod(%rip)
	movq	24(%rsp), %rcx
	movq	%rcx, chk_fn(%rip)
	movl	$4095, %ecx
	cmpq	%rcx, %rax
	cmovg	%rcx, %rax
	leaq	32(%rsp), %r8
	leaq	run_fn_arr(%rip), %rsi
	leaq	run_mod_arr(%rip), %rdi
	leaq	run_env_arr(%rip), %r9
	leaq	run_loc_arr(%rip), %rcx
	leaq	sp_fuelarr(%rip), %rbp
	testq	%rax, %rax
	jle	2f
1:	movq	(%r8), %rdx
	movq	%rdx, (%rsi,%rax,8)
	movq	8(%r8), %rdx
	movq	%rdx, (%rdi,%rax,8)
	movl	16(%r8), %edx
	movl	%edx, (%r9,%rax,4)
	movl	20(%r8), %edx
	movl	%edx, (%rcx,%rax,4)
	movq	24(%r8), %rdx
	movq	%rdx, -8(%rbp,%rax,8)
	addq	$32, %r8
	decq	%rax
	jnz	1b
2:	movq	%r8, %rsi
	movq	env(%rip), %rdi
	leaq	(%r10,%r10,2), %rcx
	shlq	$1, %rcx
	rep movsq
	jmp	*%r11

/* the stack from rdi on, rsi long, is where we are: only Windows asks */
sk_tell:
	cmpl	$2, sk_win(%rip)
	je	9f
	movl	$5005, %eax
	syscall
	movl	$1, %ecx
	testq	%rax, %rax
	je	1f
	movl	$2, %ecx
1:	movl	%ecx, sk_win(%rip)
9:	ret

/* rdi a row, 0 the main stack > eax 1 it stopped 0 it ended (from the main stack) */
/* r12 a row that goes on: it is in its place after this, and who was there is out of it. On the main stack. rbx, r13 and r14 are lost */
	.type	sk_take, @function
sk_take:
	movq	KREG(%r12), %r14
	movq	(%r14), %rbx
	movq	8(%r14), %r13
	cmpq	%r12, %r13
	je	9f
	subq	$8, %rsp
	testq	%r13, %r13
	je	2f
	cmpl	$1, KIS(%r13)			/* one that has not begun, or that ended, has nothing there */
	jne	2f
	/* for each 64 words a mask of those that are not 0, and then these. It is made where it was, from a little under it on: what is written never gets to what
	 * was not read */
	movq	KRSP(%r13), %rsi
	movq	%rbx, %rdi
	subq	%rsi, %rdi
	addq	$511, %rdi
	shrq	$9, %rdi
	shlq	$3, %rdi
	negq	%rdi
	addq	%rsi, %rdi
	movq	%rdi, %r8			/* where it begins */
1:	leaq	512(%rsi), %r9			/* the end of these 64 */
	cmpq	%rbx, %r9
	cmovaq	%rbx, %r9
	movq	%rdi, %r10			/* the mask */
	addq	$8, %rdi
	xorl	%edx, %edx
	movl	$1, %ecx
3:	movq	(%rsi), %rax
	movq	%rax, (%rdi)
	xorl	%r11d, %r11d
	testq	%rax, %rax
	setne	%r11b
	leaq	(%rdi,%r11,8), %rdi
	negq	%r11
	andq	%rcx, %r11
	orq	%r11, %rdx
	addq	%rcx, %rcx
	addq	$8, %rsi
	cmpq	%r9, %rsi
	jb	3b
	movq	%rdx, (%r10)
	cmpq	%rbx, %rsi
	jb	1b
	movq	%r8, KSAVE(%r13)
	subq	%r8, %rdi
	movq	%rdi, (%rsp)
	addq	$8+8+511, %rdi			/* who reads it reads one more. In steps of 512, so that the hole of one is good for the next one */
	andq	$-512, %rdi
	subq	$8, %rdi
	call	malloc@PLT
	testq	%rax, %rax
	je	sk_full
	movq	%rax, %rdi
	movq	KSAVE(%r13), %rsi
	movq	%rax, KSAVE(%r13)
	movq	(%rsp), %rdx
	call	memcpy@PLT
2:	movq	%r12, 8(%r14)
	movq	KSAVE(%r12), %rsi
	testq	%rsi, %rsi
	je	8f
	movq	KRSP(%r12), %rdi
1:	leaq	512(%rdi), %r9
	cmpq	%rbx, %r9
	cmovaq	%rbx, %r9
	movq	(%rsi), %rdx
	addq	$8, %rsi
3:	movq	(%rsi), %rax
	movl	%edx, %ecx
	andl	$1, %ecx
	leaq	(%rsi,%rcx,8), %rsi
	negq	%rcx
	andq	%rcx, %rax
	movq	%rax, (%rdi)
	shrq	$1, %rdx
	addq	$8, %rdi
	cmpq	%r9, %rdi
	jb	3b
	cmpq	%rbx, %rdi
	jb	1b
	movq	KSAVE(%r12), %rdi
	call	free@PLT
	movq	$0, KSAVE(%r12)
8:	addq	$8, %rsp
9:	ret
	.size	sk_take, .-sk_take

/* rdi a row, 0 the main stack > eax 1 it stopped 0 it ended (from the main stack) */
	.type	sk_go, @function
sk_go:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r12
	leaq	1f(%rip), %r11
	jmp	sk_out
1:	testq	%r12, %r12
	je	5f
	/* from the main stack to r12 */
	call	sk_take
	movq	%rsp, sk_hub(%rip)
	movq	gc_base(%rip), %rax
	movq	%rax, sk_hbase(%rip)
	movq	stack_low(%rip), %rax
	movq	%rax, sk_hlow(%rip)
	movq	%r12, sk_now(%rip)
	movq	KREG(%r12), %rax
	movq	(%rax), %rax
	movq	%rax, gc_base(%rip)
	addq	$SK_LEFT-SK_ALL, %rax
	movq	%rax, stack_low(%rip)
	movl	KIS(%r12), %ebx
	movq	KRSP(%r12), %rsp
	movl	$2, KIS(%r12)
	movq	KREG(%r12), %rdi
	movq	(%rdi), %rdi
	subq	$SK_ALL, %rdi
	movl	$SK_ALL, %esi
	call	sk_tell
	testl	%ebx, %ebx
	je	7f
	leaq	2f(%rip), %r11
	jmp	sk_in
2:	addq	$0, %rsp
	jmp	8f
	/* from who runs to the main stack */
5:	movq	sk_now(%rip), %r12
	movq	%rsp, KRSP(%r12)
	movl	$1, KIS(%r12)
6:	movq	$0, sk_now(%rip)		/* it comes here too when f ended */
	movq	sk_hbase(%rip), %rax
	movq	%rax, gc_base(%rip)
	movq	sk_hlow(%rip), %rdi
	movq	%rdi, stack_low(%rip)
	movq	sk_hub(%rip), %rsp
	movl	KIS(%r12), %r12d
	xorl	%edi, %edi			/* the one of the program */
	xorl	%esi, %esi
	call	sk_tell
	leaq	8f(%rip), %r11
	jmp	sk_in
	/* it begins */
7:	xorl	%eax, %eax
	movl	%eax, call_depth(%rip)
	movl	%eax, env_n(%rip)
	movq	%rax, chk_mod(%rip)
	movq	%rax, chk_fn(%rip)
	subq	$48, %rsp			/* f goes to its stack, and what it gives comes to where it was */
	movups	KF(%r12), %xmm0
	movups	KF+16(%r12), %xmm1
	movq	KF+32(%r12), %rax
	movups	%xmm0, (%rsp)
	movups	%xmm1, 16(%rsp)
	movq	%rax, 32(%rsp)
	leaq	KGAVE(%r12), %rdi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	call	nat_callv
	movq	sk_now(%rip), %r12
	movl	$3, KIS(%r12)
	movq	KREG(%r12), %rax		/* the rest of its stack is of nobody */
	movq	(%rax), %rax
	movq	%rax, KRSP(%r12)
	jmp	6b
8:	movslq	(%rsp), %rax			/* what sk_out put there */
	movl	$4095, %ecx
	cmpq	%rcx, %rax
	cmovg	%rcx, %rax
	movslq	4(%rsp), %rdx
	shlq	$5, %rax
	leaq	(%rdx,%rdx,2), %rcx
	shlq	$4, %rcx
	leaq	32+15(%rax,%rcx), %rax
	andq	$-16, %rax
	addq	%rax, %rsp
	xorl	%eax, %eax
	cmpl	$1, %r12d			/* for the main stack: how the other one was left */
	sete	%al
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	sk_go, .-sk_go

/* the collector: the part in use of each stack that is not the one that runs. It calls r8 for each one, with rsi and rbp its two ends. rbx is kept */
	.globl	gc_stacks
	.type	gc_stacks, @function
gc_stacks:
	pushq	%rbx
	pushq	%r8
	subq	$8, %rsp
	cmpq	$0, sk_now(%rip)
	je	1f
	movq	sk_hub(%rip), %rsi
	movq	sk_hbase(%rip), %rbp
	call	*%r8
1:	xorl	%ebx, %ebx
2:	leaq	sk_regs(%rip), %rax
	leaq	(%rbx,%rbx,2), %rcx
	leaq	(%rax,%rcx,8), %rax
	movq	(%rax), %rbp
	testq	%rbp, %rbp			/* those that are used come first */
	je	9f
	movq	8(%rax), %rax
	testq	%rax, %rax
	je	3f
	cmpl	$1, KIS(%rax)
	jne	3f
	movq	KRSP(%rax), %rsi
	movq	%rbx, (%rsp)
	call	*8(%rsp)
	movq	(%rsp), %rbx
3:	incl	%ebx
	cmpl	$SK_REGS, %ebx
	jb	2b
9:	addq	$8, %rsp
	popq	%r8
	popq	%rbx
	ret
	.size	gc_stacks, .-gc_stacks

/* the places where nobody is: what they touched goes back to the system */
	.globl	sk_rest
	.type	sk_rest, @function
sk_rest:
	pushq	%rbx
	xorl	%ebx, %ebx
1:	leaq	sk_regs(%rip), %rax
	leaq	(%rbx,%rbx,2), %rcx
	leaq	(%rax,%rcx,8), %rax
	movq	(%rax), %rdi
	testq	%rdi, %rdi
	je	9f
	cmpq	$0, 16(%rax)
	jne	2f
	subq	$SK_ALL-4096, %rdi
	movl	$SK_ALL-4096, %esi
	movl	$4, %edx			/* MADV_DONTNEED */
	movl	$28, %eax
	syscall
2:	incl	%ebx
	cmpl	$SK_REGS, %ebx
	jb	1b
9:	popq	%rbx
	ret
	.size	sk_rest, .-sk_rest

/* ---- the built-ins ---- */
/* the first argument is a stack that lives > rbx its row */
sk_arg:
	subq	$8, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	testq	%rax, %rax
	je	sk_bad
	notq	%rax
	cmpq	%rax, KMARK(%rbx)
	jne	sk_bad
	cmpl	$4, KIS(%rbx)
	je	sk_bad
	addq	$8, %rsp
	ret
sk_bad:	leaq	sk_none(%rip), %rdi
sk_die:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die

	.globl	h_stack_new
h_stack_new:
	subq	$40+16, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$SK_ROW, %edi
	call	malloc@PLT
	testq	%rax, %rax
	je	sk_full
	movq	%rax, %rbx
	/* the first place that is of nobody, or the one of the fewest */
	leaq	sk_regs(%rip), %rsi
	xorl	%ecx, %ecx
	xorl	%edx, %edx
1:	movq	%rsi, %rax
	cmpq	$0, (%rax)
	je	2f
	cmpq	$0, 16(%rax)
	je	3f
	testq	%rdx, %rdx
	je	4f
	movq	16(%rax), %rdi
	cmpq	16(%rdx), %rdi
	jae	5f
4:	movq	%rax, %rdx
5:	addq	$24, %rsi
	incl	%ecx
	cmpl	$SK_REGS, %ecx
	jb	1b
	movq	%rdx, %rax
	jmp	3f
2:	movq	%rax, 40(%rsp)
	xorl	%edi, %edi
	movl	$SK_ALL, %esi
	movl	$3, %edx
	movl	$0x4022, %ecx			/* PRIVATE ANONYMOUS NORESERVE */
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$-1, %rax
	je	sk_full
	movq	%rax, 48(%rsp)
	movq	%rax, %rdi			/* under it there is a page that nobody touches */
	movl	$4096, %esi
	xorl	%edx, %edx
	call	mprotect@PLT
	testl	%eax, %eax
	jne	sk_full
	movq	48(%rsp), %rcx
	addq	$SK_ALL, %rcx
	movq	40(%rsp), %rax
	movq	%rcx, (%rax)
3:	incq	16(%rax)
	movq	%rax, KREG(%rbx)
	movq	(%rax), %rcx
	movq	%rcx, KRSP(%rbx)
	movq	$0, KSAVE(%rbx)
	movl	$0, KIS(%rbx)
	movq	%rbx, %rax
	notq	%rax
	movq	%rax, KMARK(%rbx)
	incq	sk_n(%rip)
	movups	(%rsp), %xmm0
	movups	16(%rsp), %xmm1
	movq	32(%rsp), %rax
	movups	%xmm0, KF(%rbx)
	movups	%xmm1, KF+16(%rbx)
	movq	%rax, KF+32(%rbx)
	movslq	call_depth(%rip), %rax		/* who made it, for the errors in it */
	movl	$4095, %ecx
	cmpq	%rcx, %rax
	cmovg	%rcx, %rax
	xorl	%ecx, %ecx
	leaq	KWHO(%rbx), %rdx
	leaq	run_fn_arr(%rip), %rsi
	leaq	run_loc_arr(%rip), %rdi
5:	testq	%rax, %rax
	jle	6f
	movq	(%rsi,%rax,8), %r8
	movq	%r8, (%rdx)
	movl	(%rdi,%rax,4), %r8d
	movl	%r8d, 8(%rdx)
	addq	$12, %rdx
	decq	%rax
	incl	%ecx
	cmpl	$KWHOS, %ecx
	jb	5b
6:	movl	%ecx, KDEEP(%rbx)
	movq	%rbx, %rdi
	addq	$40+16, %rsp
	jmp	sp_int
sk_full: leaq	sk_nomem(%rip), %rdi
	jmp	sk_die

	.globl	h_stack_go
h_stack_go:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	testq	%rax, %rax
	jne	1f
	cmpq	$0, sk_now(%rip)		/* the main stack has nobody to go back to */
	je	sk_bad
	xorl	%edi, %edi
	jmp	2f
1:	cmpq	$0, sk_now(%rip)
	jne	sk_bad
	call	sk_arg
	cmpl	$1, KIS(%rbx)
	ja	sk_bad
	movq	%rbx, %rdi
2:	subq	$8, %rsp
	call	sk_go
	addq	$8, %rsp
	movl	%eax, %edi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_stack_gave
h_stack_gave:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	call	sk_arg
	cmpl	$3, KIS(%rbx)
	jne	sk_bad
	movups	KGAVE(%rbx), %xmm0
	movups	KGAVE+16(%rbx), %xmm1
	movq	KGAVE+32(%rbx), %rax
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	movq	%rax, 32(%r15)
	addq	$8, %rsp
	ret

	.globl	h_stack_free
h_stack_free:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	call	sk_arg
	movl	KIS(%rbx), %eax
	cmpl	$3, %eax
	je	1f
	testl	%eax, %eax
	jne	sk_bad
1:	movq	KREG(%rbx), %rax
	decq	16(%rax)
	cmpq	%rbx, 8(%rax)
	jne	2f
	movq	$0, 8(%rax)
2:	movl	$SK_ROW/8, %ecx			/* nothing of it is held by memory that nobody has, and it is no row any more */
	movq	%rbx, %rdi
	xorl	%eax, %eax
	rep stosq
	movq	%rbx, %rdi
	call	free@PLT
	decq	sk_n(%rip)
	xorl	%edi, %edi
	addq	$8, %rsp
	jmp	sp_int

	.globl	h_stack_room
h_stack_room:
	subq	$40+16, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	cmpl	$1, (%rsp)			/* 0 and not a function: it only says where */
	je	1f
	movups	(%rsp), %xmm0
	movups	16(%rsp), %xmm1
	movq	32(%rsp), %rax
	movups	%xmm0, sk_nap(%rip)
	movups	%xmm1, sk_nap+16(%rip)
	movq	%rax, sk_nap+32(%rip)
1:	leaq	sk_room(%rip), %rdi
	addq	$40+16, %rsp
	jmp	sp_int

/* a kept value: 8 bytes that say so, and its 40. It is in memory of malloc, where the collector looks, so what it holds lives */
	.globl	h_keep_new
h_keep_new:
	subq	$40+16, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	movq	%rsp, %rdx
	call	sp_eval
	movl	$48, %edi
	call	malloc@PLT
	testq	%rax, %rax
	je	sk_full
	movups	(%rsp), %xmm0
	movups	16(%rsp), %xmm1
	movq	32(%rsp), %rcx
	movups	%xmm0, 8(%rax)
	movups	%xmm1, 24(%rax)
	movq	%rcx, 40(%rax)
	movq	%rax, %rcx
	notq	%rcx
	movq	%rcx, (%rax)
	movq	%rax, %rdi
	addq	$40+16, %rsp
	jmp	sp_int
/* the kept value that they gave > rbx. An address that is no such thing is an error and not a crash, when it can be read */
kp_arg:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbx
	testq	%rax, %rax
	je	kp_bad
	testl	$15, %eax
	jne	kp_bad
	notq	%rax
	cmpq	%rax, (%rbx)
	jne	kp_bad
	addq	$8, %rsp
	ret
kp_bad:	leaq	kp_none(%rip), %rdi
	jmp	sk_die
	.globl	h_keep_get
h_keep_get:
	subq	$8, %rsp
	call	kp_arg
	movups	8(%rbx), %xmm0
	movups	24(%rbx), %xmm1
	movq	40(%rbx), %rax
	movups	%xmm0, (%r15)
	movups	%xmm1, 16(%r15)
	movq	%rax, 32(%r15)
	addq	$8, %rsp
	ret
	.globl	h_keep_free
h_keep_free:
	subq	$8, %rsp
	call	kp_arg
	pxor	%xmm0, %xmm0
	movups	%xmm0, (%rbx)			/* nothing of it is held by memory that nobody has */
	movups	%xmm0, 16(%rbx)
	movups	%xmm0, 32(%rbx)
	movq	%rbx, %rdi
	call	free@PLT
	xorl	%edi, %edi
	addq	$8, %rsp
	jmp	sp_int

/* LYN_REPLAY=N: is the clock ours? > eax 1. It begins at N seconds after a fixed one, so another N is another clock */
	.globl	sk_ours
	.type	sk_ours, @function
sk_ours:
	movq	sk_replay(%rip), %rax
	testq	%rax, %rax
	jne	9f
	subq	$8, %rsp
	leaq	sk_env(%rip), %rdi
	call	getenv@PLT
	movl	$2, %ecx
	testq	%rax, %rax
	je	3f
	xorl	%edx, %edx
1:	movzbl	(%rax), %esi
	subl	$'0', %esi
	cmpl	$9, %esi
	ja	2f
	imull	$10, %edx, %edx
	addl	%esi, %edx
	incq	%rax
	jmp	1b
2:	testl	%edx, %edx
	je	3f
	imulq	$1000, %rdx, %rdx
	movabsq	$1000000000000, %rax
	addq	%rax, %rdx
	movq	%rdx, sk_clock(%rip)
	movl	$1, %ecx
3:	movq	%rcx, sk_replay(%rip)
	movq	%rcx, %rax
	addq	$8, %rsp
9:	cmpl	$1, %eax
	sete	%al
	movzbl	%al, %eax
	ret
	.size	sk_ours, .-sk_ours

/* sleep_ms(rax): with tasks it is f of stack_room > eax 1 done */
	.globl	sk_sleep
	.type	sk_sleep, @function
sk_sleep:
	cmpq	$0, sk_n(%rip)
	jne	1f
	pushq	%rax
	call	sk_ours				/* alone, with a clock of ours: it is that much later */
	popq	%rcx
	testl	%eax, %eax
	je	2f
	addq	%rcx, sk_clock(%rip)
2:	ret
1:	subq	$88, %rsp			/* 0 what it gives  40 n */
	movl	$1, 40(%rsp)
	movq	%rax, 48(%rsp)
	movq	$0, 56(%rsp)
	movq	$0, 64(%rsp)
	movq	$0, 72(%rsp)
	movq	%rsp, %rdi
	leaq	sk_nap(%rip), %rsi
	leaq	40(%rsp), %rdx
	movl	$1, %ecx
	call	nat_callv
	movl	$1, %eax
	addq	$88, %rsp
	ret
	.size	sk_sleep, .-sk_sleep

/* an error in a task: who started it. It is the last thing that is said, so the rows of the calls are its own from here on */
	.globl	sk_where
	.type	sk_where, @function
sk_where:
	pushq	%rbx
	movq	sk_now(%rip), %rbx
	testq	%rbx, %rbx
	je	9f
	movslq	KDEEP(%rbx), %rax
	movl	%eax, call_depth(%rip)
	leaq	KWHO(%rbx), %rdx
	leaq	run_fn_arr(%rip), %rsi
	leaq	run_loc_arr(%rip), %rdi
1:	testq	%rax, %rax
	jle	2f
	movq	(%rdx), %rcx
	movq	%rcx, (%rsi,%rax,8)
	movl	8(%rdx), %ecx
	movl	%ecx, (%rdi,%rax,4)
	addq	$12, %rdx
	decq	%rax
	jmp	1b
2:	call	run_marks
	movslq	call_depth(%rip), %rbx
3:	testq	%rbx, %rbx
	jle	9f
	movq	%rbx, %rdi
	call	run_fn_at
	testq	%rax, %rax
	je	4f
	movq	(%rax), %rdi			/* not one of std/task.lyn */
	leaq	sk_task(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	4f
	movq	%rbx, %rdi
	leaq	sk_from(%rip), %rsi
	movq	stderr(%rip), %rdx
	call	dbg_frame
	jmp	9f
4:	decq	%rbx
	jmp	3b
9:	popq	%rbx
	ret
	.size	sk_where, .-sk_where

	.globl	n_stack_new, n_stack_go, n_stack_gave, n_stack_free, n_stack_room, n_keep_new, n_keep_get, n_keep_free, sk_clock
	.section .rodata
n_stack_new: .string "stack_new"
n_stack_go: .string "stack_go"
n_stack_gave: .string "stack_gave"
n_stack_free: .string "stack_free"
n_stack_room: .string "stack_room"
n_keep_new: .string "keep_new"
n_keep_get: .string "keep_get"
n_keep_free: .string "keep_free"
kp_none: .string "E519: a kept value that is not there: std/task.lyn is who uses them"
sk_env:	.string	"LYN_REPLAY"
sk_task: .string "task"
sk_from: .string "\n  in a task that %s.%s started at %s:%d"
sk_none: .string "E519: a stack that is not there, or that cannot do this now: std/task.lyn is who uses them"
sk_nomem: .string "E508: out of memory: there is no place for the stack of one more task"
