/* A function of the evaluator, as machine code made while the program runs: no assembler, no linker, no files.
 *
 * Its variables live where the evaluator has them (the env stack, with their names) and its values are the same 40 bytes, so whatever
 * is not made here (closures, records, a kit) is asked of the evaluator with eval_expr or eval_call, and the answer is the same by
 * construction. What is known to be Int, Bool or Float goes through registers.
 *
 * A function is made the first time it is called when it has a loop, or the third time. One with a contract, @fuel or `?` stays with
 * the evaluator, and so does everything under the debugger, the profiler or LYN_NAT=0.
 *
 * In what is made:   rbp frame   rbx where the answer goes   r12 this call's first variable (48 bytes each: name, value)
 *   r13 its line, for errors    frame: -40 variables there were before    -88 the answer    below: values on their way
 * Here: a place is a number: below 0 from rbp, from 0 on from r12, from REGP on a register.
 *
 * A function that only works with Int, Bool and Float, calls others like that and has nothing to ask has a second way in, the fast
 * one: arguments in rdi rsi rdx rcx r8 r9, the answer in rax (the bits of a Float too), its variables in the frame and up to four
 * of them in rbx r12 r14 r15. Any other function with that kind of arguments has a fast way in that goes to the usual one.
 */
	.section .note.GNU-stack,"",@progbits
	.set	JSIZE, 33554432			/* room for code */
	.set	JB, 0x60000000			/* always there, so that an image of a command (image.S) may have its code too */
	.set	JT, 0x5f000000			/* a table: where each function is, how many calls it had, functions of C (ffi_sym) */
	.set	JTSIZE, 1048576
	.set	SLOTS, 200
	.set	RET, -88
	.bss
	.balign	16
jb:	.skip	8				/* the code: 32 MB below 2 GB; pages are written or run, never both */
jfast:	.skip	8				/* for each function, its fast way in */
jp:	.skip	8				/* where the next byte goes */
jtab:	.skip	8				/* for each function, where to jump */
jcnt:	.skip	8				/* and how many times it was called */
jsyms:	.skip	8				/* room for the next function of C */
jsp:	.skip	8
jfn:	.skip	8
jn:	.skip	4				/* variables */
jtmp:	.skip	4				/* bytes of the frame in use, and at most */
jmax:	.skip	4
jlab:	.skip	4
jfix:	.skip	4
jlast:	.skip	4				/* the value of the last statement may be the answer */
jchg:	.skip	4
jpass:	.skip	4
jbrk:	.skip	4				/* where `break` and `continue` go, -1 outside of a loop */
jcon:	.skip	4
jpure:	.skip	4				/* the fast kind is being made */
jmul:	.skip	4				/* how much a use of a variable counts: 8 times more in each loop */
jregs:	.skip	4				/* registers for variables */
	.globl	nat_state
nat_state: .skip 4				/* 0 not known yet  1 on  2 off */
	.balign	16
jdummy:	.skip	16
	.pushsection .bss.z,"aw",@nobits
	.balign	64
jv:	.skip	32*SLOTS	/* 0 name  8 type  12 1 bound here for sure, 2 seen  16 the statement of a loop variable  24 uses  28 its place, when fast */
	.popsection
	.pushsection .bss.z,"aw",@nobits
	.balign	64
jlabs:	.skip	4*65536	
	.popsection
	.pushsection .bss.z,"aw",@nobits
	.balign	64
jfixs:	.skip	8*131072	
	.popsection
	.text

/* ---- bytes ------------------------------------------------------------------------------------------------------- */

	.macro	EM b:vararg
	call	jem
	.byte	99f-98f
98:	.byte	\b
99:
	.endm
	.type	jem, @function
jem:					/* the bytes after the call. Nothing is lost */
	pushq	%rax
	pushq	%rcx
	pushq	%rsi
	pushq	%rdi
	movq	32(%rsp), %rsi
	movzbl	(%rsi), %ecx
	incq	%rsi
	movq	jp(%rip), %rdi
	rep movsb
	movq	%rdi, jp(%rip)
	movq	%rsi, 32(%rsp)
	popq	%rdi
	popq	%rsi
	popq	%rcx
	popq	%rax
	ret
je4:	movq	jp(%rip), %r11			/* eax. r11 is lost */
	movl	%eax, (%r11)
	addq	$4, jp(%rip)
	ret
je8:	movq	jp(%rip), %r11
	movq	%rax, (%r11)
	addq	$8, jp(%rip)
	ret

/* an instruction with a place: edi = opcode | register<<8 | 0x10000 W | 0x20000 0F | prefix<<24, rsi place (kept) */
	.macro	JM op, reg, flags=0
	movl	$(\op|(\reg)<<8|(\flags)), %edi
	call	jmem
	.endm
	.set	W, 0x10000
	.set	OF, 0x20000
	.set	REGP, 1<<40
	.type	jmem, @function
jmem:
	pushq	%rax
	pushq	%rcx
	movq	jp(%rip), %r11
	movq	%rsi, %rax
	sarq	$40, %rax
	cmpq	$1, %rax
	je	11f
	movl	%edi, %eax
	shrl	$24, %eax
	je	1f
	movb	%al, (%r11)
	incq	%r11
1:	xorl	%eax, %eax
	testl	$W, %edi
	je	2f
	movl	$0x48, %eax
2:	testq	%rsi, %rsi
	js	3f
	orl	$0x41, %eax
3:	testl	%eax, %eax
	je	4f
	movb	%al, (%r11)
	incq	%r11
4:	testl	$OF, %edi
	je	5f
	movb	$0x0f, (%r11)
	incq	%r11
5:	movl	%edi, %eax
	movb	%al, (%r11)
	incq	%r11
	movzbl	%ah, %ecx
	shll	$3, %ecx
	movsbq	%sil, %rax
	cmpq	%rax, %rsi
	movl	$0x80, %eax
	jne	6f
	movl	$0x40, %eax
6:	orl	%eax, %ecx
	testq	%rsi, %rsi
	js	7f
	orl	$4, %ecx
	movb	%cl, (%r11)
	movb	$0x24, 1(%r11)
	addq	$2, %r11
	jmp	8f
7:	orl	$5, %ecx
	movb	%cl, (%r11)
	incq	%r11
8:	cmpl	$0x40, %eax
	jne	9f
	movb	%sil, (%r11)
	incq	%r11
	jmp	10f
9:	movl	%esi, (%r11)
	addq	$4, %r11
10:	movq	%r11, jp(%rip)
	popq	%rcx
	popq	%rax
	ret
11:	movl	%esi, %ecx			/* a register */
	xorl	%eax, %eax
	testl	$W, %edi
	setne	%al
	leal	0x40(,%rax,8), %eax
	shrl	$3, %ecx
	orl	%ecx, %eax
	movb	%al, (%r11)
	movl	%edi, %eax
	movb	%al, 1(%r11)
	movzbl	%ah, %ecx
	leal	0xc0(,%rcx,8), %ecx
	movl	%esi, %eax
	andl	$7, %eax
	orl	%eax, %ecx
	movb	%cl, 2(%r11)
	addq	$3, %r11
	jmp	10b

	.type	jcallq, @function
jcallq:					/* rdi a function of this program. 0xe8 */
	EM	0xe8
jrel:	movq	%rdi, %rax			/* the distance to rdi, 4 bytes */
	subq	jp(%rip), %rax
	subq	$4, %rax
	jmp	je4
	.macro	CALLS f
	leaq	\f(%rip), %rdi
	call	jcallq
	.endm

/* rax a number > into rax of what is made. With NUMC: rcx */
	.type	jnum, @function
jnum:
	testq	%rax, %rax
	jne	1f
	EM	0x31,0xc0
	ret
1:	movl	%eax, %ecx
	cmpq	%rcx, %rax
	jne	2f
	EM	0xb8
	jmp	je4
2:	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	jne	3f
	EM	0x48,0xc7,0xc0
	jmp	je4
3:	EM	0x48,0xb8
	jmp	je8
	.type	jptr, @function
jptr:					/* rax a pointer > edi= which: 0xb8 rax 0xb9 rcx 0xba rdx 0xbe rsi 0xbf rdi */
	movq	jp(%rip), %r11
	movl	%eax, %ecx
	cmpq	%rcx, %rax
	jne	1f
	movb	%dil, (%r11)
	movl	%eax, 1(%r11)
	addq	$5, jp(%rip)
	ret
1:	movb	$0x48, (%r11)
	movb	%dil, 1(%r11)
	movq	%rax, 2(%r11)
	addq	$10, jp(%rip)
	ret
	.macro	PTR r, code
	movl	$\code, %edi
	movq	\r, %rax
	call	jptr
	.endm

/* ---- labels: > eax a new one; edi goes here; a jump to esi, eax its condition (-1 always) ------------------------------- */

jnewl:	movl	jlab(%rip), %eax
	incl	jlab(%rip)
	cmpl	$65535, %eax
	jae	jno
	ret
jhere:	leaq	jlabs(%rip), %r11
	movq	jp(%rip), %rax
	subq	jb(%rip), %rax
	movl	%eax, (%r11,%rdi,4)
	ret
	.type	jjump, @function
jjump:
	testl	%eax, %eax
	js	1f
	EM	0x0f
	movq	jp(%rip), %r11
	orl	$0x80, %eax
	movb	%al, (%r11)
	incq	jp(%rip)
	jmp	2f
1:	EM	0xe9
2:	movl	jfix(%rip), %ecx
	cmpl	$131071, %ecx
	jae	jno
	incl	jfix(%rip)
	leaq	jfixs(%rip), %r11
	leaq	(%r11,%rcx,8), %r11
	movq	jp(%rip), %rax
	subq	jb(%rip), %rax
	movl	%eax, (%r11)
	movl	%esi, 4(%r11)
	addq	$4, jp(%rip)
	ret

/* > rax a place of edi bytes in the frame. Given back by putting jtmp as it was */
	.type	jnew, @function
jnew:
	movl	jtmp(%rip), %eax
	addl	%edi, %eax
	movl	%eax, jtmp(%rip)
	cmpl	jmax(%rip), %eax
	jle	1f
	movl	%eax, jmax(%rip)
1:	negq	%rax
	ret

/* this function is not for us */
jno:	movq	jsp(%rip), %rsp
	movq	jrbp(%rip), %rbp
	jmp	.Ljc_no

/* ---- what is known of a program ------------------------------------------------------------------------------------------ */

/* rdi a name > eax its variable, -1 when it has none here. The last one that is seen */
	.type	jslot, @function
jslot:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movl	jn(%rip), %ebx
	movslq	%ebx, %r13
	shlq	$5, %r13
	leaq	jv(%rip), %rax
	addq	%rax, %r13
1:	subq	$32, %r13
	decl	%ebx
	js	2f
	testl	$2, 12(%r13)
	je	1b
	movq	(%r13), %rdi
	cmpq	%rdi, %r12
	je	2f
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1b
2:	movl	%ebx, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* eax a variable > r11 what is known of it, rsi the place of its value */
	.macro	SLOT
	movslq	%eax, %rsi
	movq	%rsi, %r11
	shlq	$5, %r11
	leaq	jv(%rip), %rcx
	addq	%rcx, %r11
	imulq	$48, %rsi, %rsi
	addq	$8, %rsi
	.endm

/* eax a variable > r11 what is known of it, rsi the place of its number */
	.type	jpay, @function
jpay:
	SLOT
	addq	$8, %rsi
	cmpl	$0, jpure(%rip)
	je	1f
	movslq	28(%r11), %rsi
	cmpq	$0, %rsi
	jl	1f
	movabsq	$REGP, %rcx
	addq	%rcx, %rsi
1:	ret

/* what a name means in a call, asked once for each: rdi it > r11  0 the name  8 the module that asks  16 the function of the program,
 * 0 when it is not one (as eval_call does)  24 its row in sp_tab  32 number of the kit  36 strict  40 type */
	.type	jres, @function
jres:
	movq	%rdi, %rax
	shrq	$4, %rax
	xorq	%rdi, %rax
	andl	$1023, %eax
	leaq	(%rax,%rax,2), %rax
	shlq	$4, %rax
	leaq	jnames(%rip), %r11
	addq	%rax, %r11
	movq	chk_mod(%rip), %rax
	cmpq	%rdi, (%r11)
	jne	1f
	cmpq	%rax, 8(%r11)
	jne	1f
	ret
1:	pushq	%rbx
	pushq	%r12
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp			/* it comes from anywhere here */
	movq	%r11, %rbx
	movq	%rdi, %r12
	movq	%rdi, (%rbx)
	movq	%rax, 8(%rbx)
	call	sp_row
	movq	%rax, 24(%rbx)
	movq	$0, 16(%rbx)
	movl	$'.', %esi
	movq	%r12, %rdi
	call	strchr@PLT
	testq	%rax, %rax
	je	2f
	cmpq	$0, 24(%rbx)
	jne	4f
	jmp	3f
2:	movq	%r12, %rdi
	call	cs_core
	testl	%eax, %eax
	jne	4f
3:	movq	%r12, %rdi
	call	find_fn
	movq	%rax, 16(%rbx)
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	testq	%rax, %rax
	jne	6f
4:	movq	%r12, %rdi
	call	jkit0
	movl	%eax, %ecx
	testl	%eax, %eax
	je	41f
	movl	$6, %eax
	cmpl	$K_AT, %ecx
	je	5f
	cmpl	$K_STRICT, %ecx
	je	5f
	movl	$1, %eax
	jmp	5f
41:	movq	%r12, %rdi
	xorl	%esi, %esi
	call	text_check
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	testl	%eax, %eax
	je	6f
	cmpl	$1, %eax
	je	5f
	cmpl	$3, %eax
	je	5f
	cmpl	$4, %eax
	je	5f
	movl	$6, %eax
5:	movl	$1, %edx
	jmp	7f
6:	movl	$6, %eax
7:	movl	%ecx, 32(%rbx)
	movl	%edx, 36(%rbx)
	movl	%eax, 40(%rbx)
	movq	%rbx, %r11
	movq	%rbp, %rsp
	popq	%rbp
	popq	%r12
	popq	%rbx
	ret
	.local	jnames
	.pushsection .bss.z,"aw",@nobits
	.balign	16
jnames:	.skip	49152	
	.popsection

/* rdi a name of a call > rax the function of the program that it is, 0 when it is not one */
	.type	juser, @function
juser:
	pushq	%rdi
	call	jslot
	popq	%rdi
	testl	%eax, %eax
	jns	1f
	call	jres
	movq	16(%r11), %rax
	ret
1:	xorl	%eax, %eax
	ret
jkit:	call	jres
	movl	32(%r11), %eax
	ret
jrow:	call	jres
	movq	24(%r11), %rax
	ret

/* the kits that are made here. rdi a name > eax its number, 0 none */
	.type	jkit0, @function
jkit0:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %r12
	leaq	jk_names(%rip), %rbx
1:	cmpb	$0, 1(%rbx)
	je	8f
	leaq	1(%rbx), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	2f
	addq	$14, %rbx
	jmp	1b
8:	xorl	%eax, %eax
	jmp	9f
2:	movzbl	(%rbx), %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.section .rodata
	.macro	JK n, name
10:	.byte	\n
	.ascii	"\name"
	.skip	14-(.-10b), 0
	.endm
	.set	K_BE, 1
	.set	K_GET, 2
	.set	K_PUT, 3
	.set	K_LEN, 4
	.set	K_AT, 5
	.set	K_SYM, 6
	.set	K_CALL, 7
	.set	K_INT, 8
	.set	K_STRLEN, 9
	.set	K_STRICT, 10				/* only: all of its arguments are worked out before, in order */
	.set	K_STRICTI, 11				/* and it gives an Int */
jk_names:
	JK	K_BE, mem_be
	JK	K_GET, ffi_get
	JK	K_PUT, ffi_put
	JK	K_LEN, len
	JK	K_AT, get
	JK	K_SYM, ffi_sym
	JK	K_CALL, ffi_call
	JK	K_INT, ffi_int
	JK	K_STRLEN, str_len
	JK	K_STRICT, str_slice
	JK	K_STRICT, str_concat
	JK	K_STRICT, str_contains
	JK	K_STRICT, str_int
	JK	K_STRICT, print
	JK	K_STRICTI, abs
	JK	K_STRICT, json_parse
	JK	K_STRICTI, now_ms
	JK	0, ""
	.text

/* rdi a call of a kit > eax 1 when it is strict, edx its type (1 3 4, 6 not known) */
	.type	jkind, @function
jkind:
	movq	24(%rdi), %rdi
	pushq	%rdi
	call	jslot
	popq	%rdi
	testl	%eax, %eax
	jns	1f
	call	jres
	movl	36(%r11), %eax
	movl	40(%r11), %edx
	ret
1:	xorl	%eax, %eax
	movl	$6, %edx
	ret

/* rdi an expression > eax 1 Int 3 Bool 4 Float 6 anything 7 not known yet */
	.type	jt, @function
jt:
	movl	(%rdi), %eax
	cmpl	$9, %eax
	ja	.Ljt_any
	leaq	.Ljt_t(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Ljt_t:	.long	.Ljt_i-.Ljt_t, .Ljt_any-.Ljt_t, .Ljt_v-.Ljt_t, .Ljt_c-.Ljt_t, .Ljt_a-.Ljt_t, .Ljt_b-.Ljt_t, .Ljt_any-.Ljt_t
	.long	.Ljt_any-.Ljt_t, .Ljt_b-.Ljt_t, .Ljt_f-.Ljt_t
	.text
.Ljt_i:	movl	$1, %eax
	ret
.Ljt_b:	movl	$3, %eax
	ret
.Ljt_f:	movl	$4, %eax
	ret
.Ljt_any:
	movl	$6, %eax
	ret
.Ljt_v:	pushq	%rax
	movq	16(%rdi), %rdi
	call	jslot
	popq	%rdx
	testl	%eax, %eax
	js	.Ljt_any
	SLOT
	movl	8(%r11), %eax
	ret
.Ljt_c:	pushq	%rdi
	movq	24(%rdi), %rdi
	call	juser
	popq	%rdi
	testq	%rax, %rax
	je	1f
	movl	40(%rdi), %edx
	cmpl	%edx, 32(%rax)
	jne	.Ljt_any
	movl	36(%rax), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$3, %eax
	je	2f
	cmpl	$4, %eax
	jne	.Ljt_any
2:	ret
1:	pushq	%rax
	call	jkind
	movl	%edx, %eax
	popq	%rdx
	ret
.Ljt_a:	pushq	%rdi
	movq	48(%rdi), %rdi
	call	jt
	popq	%rdi
	pushq	%rax
	movq	56(%rdi), %rdi
	call	jt
	popq	%rdx
	cmpl	$6, %eax
	je	.Ljt_any
	cmpl	$6, %edx
	je	.Ljt_any
	cmpl	$7, %eax
	je	2b
	cmpl	$7, %edx
	je	3f
	cmpl	$4, %eax
	je	4f
	cmpl	$4, %edx
	jne	.Ljt_i
	cmpl	$1, %eax
	je	.Ljt_f
	jmp	.Ljt_any
4:	cmpl	$3, %edx
	je	.Ljt_any
	jmp	.Ljt_f
3:	movl	%edx, %eax
	ret

/* rdi an expression: a `?` in it is not for us. rbx r12 are kept */
	.type	jlook, @function
jlook:
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$15, %eax
	jae	jno
	cmpl	$3, %eax
	je	1f
	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	je	3f
	cmpl	$7, %eax
	je	4f
	cmpl	$10, %eax
	je	1f
	cmpl	$11, %eax
	je	5f
	cmpl	$13, %eax
	jne	8f
	movq	48(%rbx), %rdi
	call	jlook
1:	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
2:	decq	%r12
	js	8f
	movq	(%r13,%r12,8), %rdi
	call	jlook
	jmp	2b
3:	movq	56(%rbx), %rdi
	call	jlook
5:	movq	48(%rbx), %rdi
	call	jlook
	jmp	8f
4:	movslq	80(%rbx), %r12
	movq	72(%rbx), %r13
	jmp	2b
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret

/* a new variable: rdi its name, rsi the statement of a loop, esi 0 none; edx 1|2. > eax */
	.type	jadd, @function
jadd:
	movl	jn(%rip), %eax
	cmpl	$SLOTS-1, %eax
	jae	jno
	incl	jn(%rip)
	pushq	%rax
	movslq	%eax, %rax
	shlq	$5, %rax
	leaq	jv(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdi, (%rax)
	movl	$7, 8(%rax)
	movl	%edx, 12(%rax)
	movq	%rsi, 16(%rax)
	popq	%rax
	ret

/* rdi the statement of a loop > eax its variable */
	.type	jloopv, @function
jloopv:	leaq	jv+16(%rip), %rcx
	xorl	%eax, %eax
1:	cmpl	jn(%rip), %eax
	jge	jno
	cmpq	%rdi, (%rcx)
	je	2f
	incl	%eax
	addq	$32, %rcx
	jmp	1b
2:	ret

/* is this list a call of range(a,b)? rdi an expression > eax */
	.type	jrange, @function
jrange:
	xorl	%eax, %eax
	cmpl	$3, (%rdi)
	jne	9f
	cmpl	$2, 40(%rdi)
	jne	9f
	pushq	%rbx
	movq	%rdi, %rbx
	movq	24(%rdi), %rdi
	leaq	jk_range(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	1f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	1f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	1f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	1f
	popq	%rbx
	ret
1:	xorl	%eax, %eax
	popq	%rbx
9:	ret

/* the statements, twice or more: first which variables there are, then their types until nothing changes. rdi them, esi how many */
	.type	jwalk, @function
jwalk:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	%esi, %r12d
.Ljw_next:
	decl	%r12d
	js	.Ljw_out
	movl	(%rbx), %eax
	cmpl	$9, %eax
	ja	jno
	cmpl	$0, jpass(%rip)
	jne	2f
	cmpl	$3, %eax
	ja	3f
	movq	16(%rbx), %rdi
	call	jlook
	jmp	2f
3:	cmpl	$6, %eax
	ja	4f
	movq	24(%rbx), %rdi
	call	jlook
	jmp	2f
4:	cmpl	$7, %eax
	jne	2f
	movq	120(%rbx), %rdi
	call	jlook
2:	movl	(%rbx), %eax
	leaq	.Ljw_t(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Ljw_t:	.long	.Ljw_n-.Ljw_t, .Ljw_bind-.Ljw_t, .Ljw_set-.Ljw_t, .Ljw_n-.Ljw_t, .Ljw_if-.Ljw_t, .Ljw_wh-.Ljw_t, .Ljw_m-.Ljw_t, .Ljw_for-.Ljw_t
	.long	.Ljw_n-.Ljw_t, .Ljw_n-.Ljw_t
	.text
.Ljw_bind:
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	.Ljw_join
	cmpl	$0, jpass(%rip)
	jne	.Ljw_n
	movq	8(%rbx), %rdi
	xorl	%esi, %esi
	movl	$2, %edx
	call	jadd
	jmp	.Ljw_n
.Ljw_set:
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Ljw_n
.Ljw_join:
	cmpl	$0, jpass(%rip)
	je	.Ljw_n
	movl	%eax, %r13d
	movq	16(%rbx), %rdi
	call	jt
	movl	%eax, %r14d
	movl	%r13d, %eax
	SLOT
	movl	8(%r11), %eax
	cmpl	%r14d, %eax
	je	.Ljw_n
	cmpl	$7, %r14d
	je	.Ljw_n
	cmpl	$6, %eax
	je	.Ljw_n
	incl	jchg(%rip)
	cmpl	$7, %eax
	je	1f
	movl	$6, %r14d
1:	movl	%r14d, 8(%r11)
	jmp	.Ljw_n
.Ljw_if:
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	1f
	call	jwalk
1:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jwalk
	jmp	.Ljw_n
.Ljw_wh:
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jwalk
	jmp	.Ljw_n
.Ljw_m:
	movslq	104(%rbx), %r13
2:	decq	%r13
	js	.Ljw_n
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jwalk
	jmp	2b
.Ljw_for:
	cmpl	$0, jpass(%rip)
	jne	3f
	movq	112(%rbx), %rdi
	movq	%rbx, %rsi
	xorl	%edx, %edx
	call	jadd
3:	movq	%rbx, %rdi
	call	jloopv
	movl	%eax, %r13d
	cmpl	$0, jpass(%rip)
	je	4f
	movq	120(%rbx), %rdi
	call	jrange
	xorl	$1, %eax
	leal	(%rax,%rax,4), %r14d		/* 1 with a range, 6 without */
	incl	%r14d
	movl	%r13d, %eax
	SLOT
	cmpl	$7, 8(%r11)
	jne	5f
	movl	%r14d, 8(%r11)
	incl	jchg(%rip)
5:	cmpl	$1, 8(%r11)			/* it was one: the types of its ends changed since */
	jne	4f
	cmpl	$1, %r14d
	je	4f
	movl	$6, 8(%r11)
	incl	jchg(%rip)
4:	movl	%r13d, %eax
	SLOT
	orl	$2, 12(%r11)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jwalk
	movl	%r13d, %eax
	SLOT
	andl	$-3, 12(%r11)
.Ljw_n:	subq	$-128, %rbx
	jmp	.Ljw_next
.Ljw_out:
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* has it a loop? rdi statements, esi how many > eax */
	.type	jhas, @function
jhas:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	8f
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	7f
	cmpl	$7, %eax
	je	7f
	cmpl	$4, %eax
	je	2f
	cmpl	$6, %eax
	je	3f
5:	subq	$-128, %rbx
	jmp	1b
2:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jhas
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	5b
	call	jhas
	testl	%eax, %eax
	jne	9f
	jmp	5b
3:	movslq	104(%rbx), %r13
4:	decq	%r13
	js	5b
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jhas
	testl	%eax, %eax
	jne	9f
	jmp	4b
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- expressions ---------------------------------------------------------------------------------------------------------- */

/* is the variable eax bound? When that is not sure: what is made looks, and asks the evaluator when it is not. rdi the expression,
 * rdx where the value goes then; the jump over what follows is to the label > eax (-1 none) */
	.type	jbound, @function
jbound:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	SLOT
	movl	$-1, %eax
	testl	$1, 12(%r11)
	jne	9f
	movq	%rdi, %rbx
	movq	%rdx, %r12
	subq	$8, %rsi			/* its name */
	JM	0x81, 7, W
	leaq	jdead(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$5, %eax			/* jne: it is */
	call	jjump
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	%rbx, 0xbe
	CALLS	eval_expr
	movl	%r13d, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a value of the kind edi (tag) and with rax of what is made, at the place rsi */
	.type	jstore, @function
jstore:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	movl	%edi, %r12d
	JM	0xc7, 0
	movl	%r12d, %eax
	call	je4
	leaq	8(%rbx), %rsi
	JM	0x89, 0, W
	EM	0x0f,0x57,0xc9			/* xorps xmm1 */
	leaq	16(%rbx), %rsi
	JM	0x11, 1, OF
	leaq	32(%rbx), %rsi
	JM	0xc7, 0
	xorl	%eax, %eax
	call	je4
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* 40 bytes from rdi to rsi */
	.type	jcopy, @function
jcopy:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rbx, %rsi
	JM	0x10, 0, OF
	leaq	16(%rbx), %rsi
	JM	0x10, 1, OF
	leaq	32(%rbx), %rsi
	JM	0x8b, 0, W
	movq	%r12, %rsi
	JM	0x11, 0, OF
	leaq	16(%r12), %rsi
	JM	0x11, 1, OF
	leaq	32(%r12), %rsi
	JM	0x89, 0, W
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* rdi an expression > eax 1 when it can be read at any time without a change: a number, or a variable that is bound for sure */
	.type	jeasy, @function
jeasy:
	movl	(%rdi), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$8, %eax
	je	1f
	cmpl	$2, %eax
	jne	2f
	pushq	%rax
	movq	16(%rdi), %rdi
	call	jslot
	popq	%rdx
	testl	%eax, %eax
	js	2f
	SLOT
	testl	$1, 12(%r11)
	je	2f
	movl	8(%r11), %eax
	andl	$5, %eax
	cmpl	$1, %eax			/* Int, Bool */
	jne	2f
	testl	$4, 8(%r11)
	jne	2f
1:	movl	$1, %eax
	ret
2:	xorl	%eax, %eax
	ret

/* rdi one of those: into rcx */
	.type	jrcx, @function
jrcx:
	cmpl	$2, (%rdi)
	je	1f
	movq	8(%rdi), %rax
	cmpl	$8, (%rdi)
	jne	2f
	movslq	8(%rdi), %rax
2:	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	jne	3f
	EM	0x48,0xc7,0xc1
	jmp	je4
3:	EM	0x48,0xb9
	jmp	je8
1:	subq	$8, %rsp
	movq	16(%rdi), %rdi
	call	jslot
	call	jpay
	JM	0x8b, 1, W
	addq	$8, %rsp
	ret

/* the value of an expression as a number in rax */
	.type	ji, @function
ji:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	jtmp(%rip), %r14d
	pushq	%r14
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	.Lji_lit
	cmpl	$8, %eax
	je	.Lji_bool
	cmpl	$2, %eax
	je	.Lji_var
	cmpl	$4, %eax
	je	.Lji_ar
	cmpl	$5, %eax
	je	.Lji_cmp
	cmpl	$3, %eax
	je	.Lji_call
.Lji_gen:
	cmpl	$0, jpure(%rip)
	jne	jno				/* any other: as a value, and its number */
	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jval
	leaq	8(%r12), %rsi
	JM	0x8b, 0, W
.Lji_out:
	popq	%r14
	movl	%r14d, jtmp(%rip)
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Lji_bool:
	movslq	8(%rbx), %rax
	call	jnum
	jmp	.Lji_out
.Lji_lit:
	movq	8(%rbx), %rax
	call	jnum
	jmp	.Lji_out
.Lji_var:
	movq	16(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Lji_gen
	SLOT
	movl	8(%r11), %ecx
	cmpl	$1, %ecx
	je	1f
	cmpl	$3, %ecx
	jne	.Lji_gen
1:	testl	$1, 12(%r11)
	jne	2f
	cmpl	$0, jpure(%rip)
	jne	jno
	movl	%eax, %r13d
	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movl	%r13d, %eax
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	jbound
	movl	%eax, %edi			/* not bound here: the answer of the evaluator goes to the same end */
	pushq	%rdi
	leaq	8(%r12), %rsi
	JM	0x8b, 0, W
	call	jnewl
	movl	%eax, %r12d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	popq	%rdi
	call	jhere
	movl	%r13d, %eax
	SLOT
	addq	$8, %rsi
	JM	0x8b, 0, W
	movl	%r12d, %edi
	call	jhere
	jmp	.Lji_out
2:	call	jpay
	JM	0x8b, 0, W
	jmp	.Lji_out
.Lji_ar:
	movq	%rbx, %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Lji_gen
	call	jtwo
	movzbl	64(%rbx), %eax
	cmpb	$'+', %al
	je	3f
	cmpb	$'-', %al
	je	4f
	cmpb	$'*', %al
	je	5f
	CALLS	nat_div
	jmp	.Lji_out
3:	EM	0x48,0x01,0xc8
	jmp	6f
4:	EM	0x48,0x29,0xc8
	jmp	6f
5:	EM	0x48,0x0f,0xaf,0xc1
6:	EM	0x0f,0x80
	leaq	nat_ovf(%rip), %rdi
	call	jrel
	jmp	.Lji_out
.Lji_cmp:					/* 1 or 0 by a jump */
	call	jnewl
	movl	%eax, %r12d
	movq	%rbx, %rdi
	movl	%r12d, %esi
	xorl	%edx, %edx
	call	jcond
	EM	0xb8,1,0,0,0,0xeb,2		/* mov eax,1; jmp +2 */
	movl	%r12d, %edi
	call	jhere
	EM	0x31,0xc0
	jmp	.Lji_out
.Lji_call:
	movq	%rbx, %rdi
	call	jinl
	testl	%eax, %eax
	jne	.Lji_out
	movq	%rbx, %rdi
	call	jt
	movl	%eax, %r13d
	cmpl	$1, %eax
	je	7f
	cmpl	$3, %eax
	jne	.Lji_gen
7:	movq	%rbx, %rdi
	call	jquick
	testl	%eax, %eax
	jne	.Lji_out
	cmpl	$0, jpure(%rip)
	jne	jno
	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jcall
	movl	%r13d, %edi
	movq	%r12, %rsi
	call	jguard
	leaq	8(%r12), %rsi
	JM	0x8b, 0, W
	jmp	.Lji_out

/* the value at the place rsi has to be of the kind edi, or the program ends. rbx the call that gave it */
	.type	jguard, @function
jguard:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rsi, %r12
	cmpl	$4, %edi
	jne	1f
	incl	%edi
1:	movl	%edi, %r13d
	JM	0x83, 7
	movq	jp(%rip), %r11
	movb	%r13b, (%r11)
	incq	jp(%rip)
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	24(%rbx), 0xbe
	CALLS	nat_guard
	movl	%r13d, %edi
	call	jhere
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret

/* both sides of rbx, numbers: in rax and rcx */
	.type	jtwo, @function
jtwo:
	pushq	%r12
	movq	56(%rbx), %rdi
	call	jeasy
	testl	%eax, %eax
	je	1f
	movq	48(%rbx), %rdi
	call	ji
	movq	56(%rbx), %rdi
	call	jrcx
	popq	%r12
	ret
1:	movl	$8, %edi
	call	jnew
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	call	ji
	movq	%r12, %rsi
	JM	0x89, 0, W
	movq	56(%rbx), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	movq	%r12, %rsi
	JM	0x8b, 0, W
	popq	%r12
	ret

/* the value of an expression as a Float in xmm0 */
	.type	jf, @function
jf:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	jtmp(%rip), %r13d
	movq	%rdi, %rbx
	call	jt
	cmpl	$1, %eax
	je	.Ljf_int
	movl	(%rbx), %ecx
	cmpl	$9, %ecx
	je	.Ljf_lit
	cmpl	$4, %ecx
	je	.Ljf_ar
	cmpl	$2, %ecx
	jne	1f
	movq	16(%rbx), %rdi
	call	jslot
	SLOT
	testl	$1, 12(%r11)
	je	2f
	call	jpay
	JM	0x10, 0, 0xf2000000|OF
	jmp	.Ljf_out
1:	movq	%rbx, %rdi
	call	jmath
	testl	%eax, %eax
	jne	.Ljf_out
	movq	%rbx, %rdi
	call	jquick
	testl	%eax, %eax
	je	2f
	EM	0x66,0x48,0x0f,0x6e,0xc0
	jmp	.Ljf_out
2:	cmpl	$0, jpure(%rip)
	jne	jno
	movl	$40, %edi			/* a variable, a call */
	call	jnew
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jval
	leaq	8(%r12), %rsi
	JM	0x10, 0, 0xf2000000|OF
	jmp	.Ljf_out
.Ljf_int:
	movq	%rbx, %rdi
	call	ji
	EM	0xf2,0x48,0x0f,0x2a,0xc0
	jmp	.Ljf_out
.Ljf_lit:
	EM	0x48,0xb8
	movq	8(%rbx), %rax
	call	je8
	EM	0x66,0x48,0x0f,0x6e,0xc0
	jmp	.Ljf_out
.Ljf_ar:
	call	jftwo
	movzbl	64(%rbx), %eax
	cmpb	$'+', %al
	je	1f
	cmpb	$'-', %al
	je	2f
	cmpb	$'*', %al
	je	3f
	EM	0xf2,0x0f,0x5e,0xc1
	jmp	.Ljf_out
1:	EM	0xf2,0x0f,0x58,0xc1
	jmp	.Ljf_out
2:	EM	0xf2,0x0f,0x5c,0xc1
	jmp	.Ljf_out
3:	EM	0xf2,0x0f,0x59,0xc1
.Ljf_out:
	movl	%r13d, jtmp(%rip)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* rdi a call: of sin, pow...? then it is made straight, its answer in xmm0 > eax 1 */
	.type	jmath, @function
jmath:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	jtmp(%rip), %r13d
	movq	%rdi, %rbx
	xorl	%eax, %eax
	cmpl	$3, (%rbx)
	jne	9f
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	8f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	8f
	movq	24(%rbx), %rdi
	call	ma_find
	movq	%rax, %r12
	testq	%rax, %rax
	je	8f
	movl	40(%rbx), %eax
	cmpl	16(%r12), %eax
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	.Ljm_ok
	jne	8f
	cmpl	$1, 40(%rbx)
	je	1f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	.Ljm_ok
	jne	8f
	movl	$8, %edi
	call	jnew
	pushq	%rax
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jf
	movq	(%rsp), %rsi
	JM	0x11, 0, 0xf2000000|OF
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jf
	EM	0x0f,0x28,0xc8
	popq	%rsi
	JM	0x10, 0, 0xf2000000|OF
	jmp	2f
1:	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jf
2:	movq	8(%r12), %rdi
	call	jcallq
	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	movl	%r13d, jtmp(%rip)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljm_ok:					/* Int or Float: ZF */
	call	jt
	cmpl	$1, %eax
	je	3f
	cmpl	$4, %eax
3:	ret

	.type	jftwo, @function
jftwo:					/* both sides of rbx in xmm0 and xmm1 */
	pushq	%r12
	movl	$8, %edi
	call	jnew
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	call	jf
	movq	%r12, %rsi
	JM	0x11, 0, 0xf2000000|OF
	movq	56(%rbx), %rdi
	call	jf
	EM	0x0f,0x28,0xc8
	movq	%r12, %rsi
	JM	0x10, 0, 0xf2000000|OF
	popq	%r12
	ret

/* goes to the label esi when rdi is true (edx 1) or when it is not (edx 0); goes on otherwise */
	.type	jcond, @function
jcond:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	jtmp(%rip), %r15d
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	.Ljn_cmp
	call	jt
	cmpl	$1, %eax
	je	1f
	cmpl	$3, %eax
	je	1f
	cmpl	$0, jpure(%rip)
	jne	jno
	movl	$40, %edi
	call	jnew
	movq	%rax, %r14
	movq	%rbx, %rdi
	movq	%r14, %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x8d, 7, W
	CALLS	nat_truth
	jmp	2f
1:	movq	%rbx, %rdi
	call	ji
2:	EM	0x48,0x85,0xc0
	movl	$5, %eax			/* ne */
.Ljn_go:					/* eax the condition of true */
	testl	%r13d, %r13d
	jne	3f
	xorl	$1, %eax
3:	movl	%r12d, %esi
	call	jjump
.Ljn_out:
	movl	%r15d, jtmp(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljn_cmp:
	movzbl	64(%rbx), %eax
	xorl	%r14d, %r14d
	cmpb	$'&', %al
	je	4f
	cmpb	$'|', %al
	jne	6f
	incl	%r14d
4:	cmpl	%r13d, %r14d			/* `and` to false, `or` to true: either side goes there */
	jne	5f
	movq	48(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	jcond
	jmp	51f
5:	call	jnewl				/* the other way round: the first may settle it, and then we go on */
	pushq	%rax
	pushq	%rax
	movq	48(%rbx), %rdi
	movl	%eax, %esi
	movl	%r14d, %edx
	call	jcond
	movq	56(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	jcond
	popq	%rdi
	popq	%rdi
	call	jhere
	jmp	.Ljn_out
51:	movq	56(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	jcond
	jmp	.Ljn_out
6:	movq	48(%rbx), %rdi
	call	jt
	movl	%eax, %r14d
	movq	56(%rbx), %rdi
	call	jt
	cmpl	$4, %r14d
	ja	.Ljn_any
	cmpl	$4, %eax
	ja	.Ljn_any
	je	7f
	cmpl	$4, %r14d
	je	8f
	call	jtwo
	EM	0x48,0x39,0xc8
	leaq	jc_int(%rip), %rsi
	jmp	.Ljn_cc
7:	cmpl	$3, %r14d			/* a Float with a Bool: as the evaluator has it */
	je	.Ljn_any
	jmp	9f
8:	cmpl	$3, %eax
	je	.Ljn_any
9:	call	jftwo
	EM	0x66,0x0f,0x2e,0xc1
	leaq	jc_flo(%rip), %rsi
.Ljn_cc:
	movzbl	64(%rbx), %eax
1:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	jno
	addq	$2, %rsi
	cmpl	%ecx, %eax
	jne	1b
	movzbl	-1(%rsi), %eax
	jmp	.Ljn_go
.Ljn_any:
	cmpl	$0, jpure(%rip)
	jne	jno
	movl	$80, %edi
	call	jnew
	movq	%rax, %r14
	movq	48(%rbx), %rdi
	movq	%r14, %rsi
	call	jval
	movq	56(%rbx), %rdi
	leaq	40(%r14), %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x8d, 7, W
	leaq	40(%r14), %rsi
	JM	0x8d, 6, W
	EM	0xba
	movzbl	64(%rbx), %eax
	call	je4
	CALLS	nat_cmp
	EM	0x85,0xc0
	movl	$5, %eax
	jmp	.Ljn_go
	.section .rodata
jc_int:	.byte	'=',4,'!',5,'<',12,'>',15,'L',14,'G',13,0
jc_flo:	.byte	'=',4,'!',5,'<',2,'>',7,'L',6,'G',3,0
jdead:	.string	""
jk_range: .string "range"
	.text

/* any expression, as a value at the place rsi */
	.type	jval, @function
jval:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	jtmp(%rip), %r15d
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	(%rbx), %eax
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$1, %eax
	je	.Ljv_str
	cmpl	$2, %eax
	je	.Ljv_var
	cmpl	$7, %eax
	je	.Ljv_list
	call	jt
	cmpl	$4, %eax
	je	.Ljv_f
	cmpl	$1, %eax
	je	.Ljv_i
	cmpl	$3, %eax
	je	.Ljv_i
	movl	(%rbx), %eax
	cmpl	$3, %eax
	je	.Ljv_call
	cmpl	$4, %eax
	je	.Ljv_bin
.Ljv_ask:
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	%rbx, 0xbe
	CALLS	eval_expr
.Ljv_out:
	movl	%r15d, jtmp(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljv_i:	movl	%eax, %r13d
	movq	%rbx, %rdi
	call	ji
	movl	%r13d, %edi
	movq	%r12, %rsi
	call	jstore
	jmp	.Ljv_out
.Ljv_f:	cmpl	$3, (%rbx)
	jne	1f
	movq	%rbx, %rdi
	call	jmath
	testl	%eax, %eax
	jne	12f
	movq	%rbx, %rdi
	call	jquick
	testl	%eax, %eax
	jne	11f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jcall
	movl	$4, %edi
	movq	%r12, %rsi
	call	jguard
	jmp	.Ljv_out
1:	movq	%rbx, %rdi
	call	jf
12:	EM	0x66,0x48,0x0f,0x7e,0xc0
11:	movl	$5, %edi
	movq	%r12, %rsi
	call	jstore
	jmp	.Ljv_out
.Ljv_str:
	PTR	16(%rbx), 0xb8
	EM	0x0f,0x57,0xc9
	movq	%r12, %rsi
	JM	0x11, 1, OF
	leaq	24(%r12), %rsi
	JM	0x11, 1, OF
	movq	%r12, %rsi
	JM	0xc7, 0
	movl	$2, %eax
	call	je4
	leaq	16(%r12), %rsi
	JM	0x89, 0, W
	jmp	.Ljv_out
.Ljv_var:
	movq	16(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Ljv_ask
	movl	%eax, %r13d
	movq	%rbx, %rdi
	movq	%r12, %rdx
	call	jbound
	movl	%eax, %r14d
	testl	%eax, %eax
	js	2f
	call	jnewl
	xchgl	%eax, %r14d
	pushq	%rax
	pushq	%rax
	movl	%r14d, %esi
	movl	$-1, %eax
	call	jjump
	popq	%rdi
	popq	%rdi
	call	jhere
2:	movl	%r13d, %eax
	SLOT
	movq	%rsi, %rdi
	movq	%r12, %rsi
	call	jcopy
	testl	%r14d, %r14d
	js	.Ljv_out
	movl	%r14d, %edi
	call	jhere
	jmp	.Ljv_out
.Ljv_bin:
	movl	$80, %edi
	call	jnew
	movq	%rax, %r14
	movq	48(%rbx), %rdi
	movq	%r14, %rsi
	call	jval
	movq	56(%rbx), %rdi
	leaq	40(%r14), %rsi
	call	jval
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r14, %rsi
	JM	0x8d, 6, W
	leaq	40(%r14), %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movzbl	64(%rbx), %eax
	call	je4
	CALLS	nat_bin
	jmp	.Ljv_out
.Ljv_list:
	movslq	80(%rbx), %r13
	cmpl	$400, %r13d
	ja	.Ljv_ask
	movq	72(%rbx), %rdi
	movl	%r13d, %esi
	call	jmany
	movq	%rax, %r14
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r14, %rsi
	JM	0x8d, 6, W
	EM	0xba
	movl	%r13d, %eax
	call	je4
	CALLS	nat_list
	jmp	.Ljv_out
.Ljv_call:
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jcall
	jmp	.Ljv_out

/* esi expressions at rdi, one after another in the frame > rax where */
	.type	jmany, @function
jmany:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	imull	$40, %esi, %edi
	call	jnew
	movq	%rax, %r13
	xorl	%r14d, %r14d
1:	cmpl	%r12d, %r14d
	jge	2f
	movq	(%rbx,%r14,8), %rdi
	imulq	$40, %r14, %rsi
	addq	%r13, %rsi
	call	jval
	incl	%r14d
	jmp	1b
2:	movq	%r13, %rax
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- calls ------------------------------------------------------------------------------------------------------------------ */

/* can the function rdi be called the fast way? > eax 1: six numbers at most, and it gives one or nothing */
jsign:	movl	36(%rdi), %eax
	cmpl	$4, %eax
	ja	8f
	cmpl	$2, %eax
	je	8f
	movl	32(%rdi), %ecx
	cmpl	$6, %ecx
	ja	8f
	movq	24(%rdi), %rdx
1:	decl	%ecx
	js	9f
	movl	8(%rdx), %eax
	addq	$16, %rdx
	cmpl	$1, %eax
	je	1b
	cmpl	$3, %eax
	je	1b
	cmpl	$4, %eax
	je	1b
8:	xorl	%eax, %eax
	ret
9:	movl	$1, %eax
	ret

/* the call rdi the fast way, its answer in rax > eax 1; 0 when it cannot be */
	.type	jquick, @function
jquick:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	movl	jtmp(%rip), %r15d
	movq	%rdi, %rbx
	cmpl	$3, (%rbx)
	jne	.Ljq_no
	movq	24(%rbx), %rdi
	call	juser
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Ljq_no
	movl	40(%rbx), %r12d
	cmpl	32(%rax), %r12d
	jne	.Ljq_no
	movq	%rax, %rdi
	call	jsign
	testl	%eax, %eax
	je	.Ljq_no
	xorl	%r14d, %r14d
1:	cmpl	%r12d, %r14d			/* each argument is of the kind that it wants */
	jge	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	call	jt
	movl	%r14d, %ecx
	shlq	$4, %rcx
	addq	24(%r13), %rcx
	cmpl	8(%rcx), %eax
	jne	.Ljq_no
	incl	%r14d
	jmp	1b
2:	leal	(,%r12,8), %edi
	call	jnew
	movq	%rax, %r14
	xorl	%ebp, %ebp
3:	cmpl	%r12d, %ebp
	jge	6f
	movq	32(%rbx), %rax
	movq	(%rax,%rbp,8), %rdi
	call	jbits
	leal	1(%rbp), %eax
	cmpl	%r12d, %eax			/* the last one is in rax already */
	je	5f
	leaq	(%r14,%rbp,8), %rsi
	JM	0x89, 0, W
4:	incl	%ebp
	jmp	3b
5:	leaq	jq_mov(%rip), %rcx
	movl	(%rcx,%rbp,4), %eax		/* mov reg,rax: 3 bytes */
	call	je4
	decq	jp(%rip)
	movl	%ebp, %r12d
	jmp	6f
	.section .rodata
	.balign	4
jq_mov:	.long	0xc78948, 0xc68948, 0xc28948, 0xc18948, 0xc08949, 0xc18949
jq_reg:	.long	7, 6, 2, 1
	.text
6:	decl	%r12d				/* and the others are brought */
	js	8f
	leaq	(%r14,%r12,8), %rsi
	cmpl	$4, %r12d
	jae	7f
	leaq	jq_reg(%rip), %rcx
	movl	(%rcx,%r12,4), %edi
	shll	$8, %edi
	orl	$W|0x8b, %edi
	call	jmem
	jmp	6b
7:	movl	%r12d, %eax			/* r8 r9: mov r,[rbp+d32] */
	subl	$4, %eax
	EM	0x4c,0x8b
	movq	jp(%rip), %r11
	leal	0x85(,%rax,8), %eax
	movb	%al, (%r11)
	incq	jp(%rip)
	movl	%esi, %eax
	call	je4
	jmp	6b
8:	EM	0xb8				/* its number, for who has to make it */
	movq	%r13, %rax
	call	jindex
	movl	%eax, %r14d
	call	je4
	EM	0xff,0x14,0x25
	movq	jfast(%rip), %rax
	leaq	(%rax,%r14,8), %rax
	call	je4
	movl	$1, %eax
	jmp	.Ljq_ret
.Ljq_no:
	xorl	%eax, %eax
.Ljq_ret:
	movl	%r15d, jtmp(%rip)
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* any expression that is a number, in rax: of a Float its bits */
jbits:
	pushq	%rdi
	call	jt
	popq	%rdi
	cmpl	$4, %eax
	jne	ji
	subq	$8, %rsp
	call	jf
	EM	0x66,0x48,0x0f,0x7e,0xc0
	addq	$8, %rsp
	ret

/* the call rdi with its answer at the place rsi */
	.type	jcall, @function
jcall:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	jtmp(%rip), %r15d
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	24(%rbx), %rdi
	call	juser
	movq	%rax, %r13
	testq	%rax, %rax
	je	.Ljl_kit
	movl	40(%rbx), %esi
	cmpl	32(%rax), %esi
	jne	.Ljl_ask
	movq	32(%rbx), %rdi
	call	jmany
	movq	%rax, %r14
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	%r13, 0xbe
	movq	%r14, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	40(%rbx), %eax
	call	je4
	movq	%r13, %rax
	call	jindex
	movq	jtab(%rip), %rcx
	leaq	(%rcx,%rax,8), %rax
	EM	0xff,0x14,0x25
	call	je4
	jmp	.Ljl_out
.Ljl_ask:					/* by the evaluator, with what the program says */
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	24(%rbx), 0xbe
	PTR	32(%rbx), 0xba
	EM	0xb9
	movl	40(%rbx), %eax
	call	je4
	CALLS	eval_call
.Ljl_out:
	movl	%r15d, jtmp(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljl_kit:
	movq	%rbx, %rdi
	call	jkind
	testl	%eax, %eax
	je	.Ljl_ask
	movq	24(%rbx), %rdi
	call	jkit
	cmpl	$K_AT, %eax
	je	.Ljl_at
	cmpl	$K_LEN, %eax
	je	.Ljl_num
	cmpl	$K_STRLEN, %eax
	je	.Ljl_num
	leal	-K_CALL(%rax), %ecx
	cmpl	$1, %ecx
	jbe	.Ljl_num
	cmpl	$K_SYM, %eax
	jbe	.Ljl_num
.Ljl_strict:					/* its arguments as expressions of kind 16: a value that is there already */
	movl	40(%rbx), %esi
	testl	%esi, %esi
	je	.Ljl_ask
	cmpl	$64, %esi
	ja	.Ljl_ask
	movq	32(%rbx), %rdi
	call	jnodes
	movq	%rax, %r14
	movq	24(%rbx), %rdi
	call	jrow
	movq	%rax, %r13
	movq	%r12, %rsi
	JM	0x8d, 7, W
	testq	%r13, %r13
	jne	1f
	PTR	24(%rbx), 0xbe
	jmp	2f
1:	PTR	%r13, 0xbe
2:	movq	%r14, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	40(%rbx), %eax
	call	je4
	testq	%r13, %r13
	jne	3f
	CALLS	eval_call
	jmp	.Ljl_out
3:	CALLS	nat_kit
	jmp	.Ljl_out
.Ljl_num:					/* one that jinl makes, but its value is wanted */
	movq	%rbx, %rdi
	call	jinl
	testl	%eax, %eax
	je	.Ljl_strict
	movl	$1, %edi
	movq	%r12, %rsi
	call	jstore
	jmp	.Ljl_out
.Ljl_at:					/* get(list, i) */
	cmpl	$2, 40(%rbx)
	jne	.Ljl_ask
	movq	32(%rbx), %r14
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	jplace
	movq	%rax, %r13
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc2
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r13, %rsi
	JM	0x8d, 6, W
	CALLS	nat_get
	jmp	.Ljl_out

/* where the value of rdi is: its variable, or a new place > rax */
	.type	jplace, @function
jplace:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpl	$2, (%rdi)
	jne	1f
	movq	16(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	js	1f
	SLOT
	testl	$1, 12(%r11)
	je	1f
	movq	%rsi, %rax
	jmp	2f
1:	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	jval
	movq	%r12, %rax
2:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* esi arguments at rdi > rax the place of a list of expressions with their values */
	.type	jnodes, @function
jnodes:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	%esi, %r12d
	imull	$24, %esi, %edi			/* list, then kind and place of each */
	call	jnew
	movq	%rax, %r13
	xorl	%r14d, %r14d
1:	cmpl	%r12d, %r14d
	jge	9f
	movq	(%rbx,%r14,8), %r15
	movl	(%r15), %eax
	cmpl	$1, %eax			/* as they are: numbers, texts, functions, what is not a variable of ours */
	jbe	3f
	cmpl	$8, %eax
	je	3f
	cmpl	$9, %eax
	je	3f
	cmpl	$12, %eax
	je	3f
	cmpl	$2, %eax
	jne	2f
	movq	16(%r15), %rdi
	call	jslot
	testl	%eax, %eax
	js	3f
2:	movq	%r15, %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 0, W
	movslq	%r12d, %r15
	addq	%r14, %r15
	addq	%r14, %r15
	leaq	(%r13,%r15,8), %r15		/* the expression */
	movq	%r15, %rsi
	JM	0xc7, 0
	movl	$16, %eax
	call	je4
	leaq	8(%r15), %rsi
	JM	0x89, 0, W
	movq	%r15, %rsi
	JM	0x8d, 0, W
	jmp	4f
3:	PTR	%r15, 0xb8
4:	leaq	(%r13,%r14,8), %rsi
	JM	0x89, 0, W
	incl	%r14d
	jmp	1b
9:	movq	%r13, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a call of a kit that gives a number: made here, its answer in rax. > eax 1 done, 0 not one of those */
	.type	jinl, @function
jinl:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	jtmp(%rip), %r15d
	movq	%rdi, %rbx
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	.Ljk_no
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	.Ljk_no
	movq	24(%rbx), %rdi
	call	jkit
	movl	%eax, %r12d
	movq	32(%rbx), %r14
	cmpl	$K_BE, %eax
	je	.Ljk_be
	cmpl	$K_GET, %eax
	je	.Ljk_get
	cmpl	$K_PUT, %eax
	je	.Ljk_put
	cmpl	$K_LEN, %eax
	je	.Ljk_len
	cmpl	$K_STRLEN, %eax
	je	.Ljk_len
	cmpl	$K_SYM, %eax
	je	.Ljk_sym
	cmpl	$K_CALL, %eax
	je	.Ljk_call
	cmpl	$K_INT, %eax
	je	.Ljk_call
.Ljk_no:
	xorl	%eax, %eax
	jmp	.Ljk_ret
.Ljk_yes:
	movl	$1, %eax
.Ljk_ret:
	movl	%r15d, jtmp(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* ecx arguments, all Int, the third a number in the program (> eax it) or we go */
.Ljk_ints:
	cmpl	40(%rbx), %ecx
	jne	2f
	pushq	%rcx
1:	movl	(%rsp), %ecx
	decl	%ecx
	js	3f
	movl	%ecx, (%rsp)
	movq	(%r14,%rcx,8), %rdi
	call	jt
	cmpl	$1, %eax
	je	1b
	popq	%rcx
2:	popq	%rcx
	jmp	.Ljk_no
3:	popq	%rcx
	movq	16(%r14), %rdi
	cmpl	$0, (%rdi)
	jne	2b
	movq	8(%rdi), %rax
	ret
/* the first two, added, in rax; the first is a place of memory and may not be 0 */
.Ljk_at:
	movq	8(%r14), %rdi
	call	jeasy
	testl	%eax, %eax
	je	1f
	movq	(%r14), %rdi
	call	ji
	EM	0x48,0x85,0xc0,0x0f,0x84
	leaq	nat_null(%rip), %rdi
	call	jrel
	movq	8(%r14), %rdi
	call	jrcx
	EM	0x48,0x01,0xc8
	ret
1:	movl	$8, %edi
	call	jnew
	pushq	%rax
	movq	(%r14), %rdi
	call	ji
	EM	0x48,0x85,0xc0,0x0f,0x84
	leaq	nat_null(%rip), %rdi
	call	jrel
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	8(%r14), %rdi
	call	ji
	popq	%rsi
	JM	0x03, 0, W
	ret
.Ljk_be:
	movl	$3, %ecx
	call	.Ljk_ints
	movq	%rax, %r13
	cmpq	$8, %rax
	ja	.Ljk_no
	testq	%rax, %rax
	je	.Ljk_no
	call	.Ljk_at
	cmpl	$1, %r13d
	jne	1f
	EM	0x0f,0xb6,0x00
	jmp	.Ljk_yes
1:	cmpl	$2, %r13d
	jne	2f
	EM	0x0f,0xb7,0x00,0x86,0xc4	/* movzwl; xchg al,ah */
	jmp	.Ljk_yes
2:	cmpl	$4, %r13d
	jne	3f
	EM	0x8b,0x00,0x0f,0xc8
	jmp	.Ljk_yes
3:	cmpl	$8, %r13d
	jne	4f
	EM	0x48,0x8b,0x00,0x48,0x0f,0xc8
	jmp	.Ljk_yes
4:	EM	0xb9
	movl	%r13d, %eax
	call	je4
	CALLS	nat_be
	jmp	.Ljk_yes
.Ljk_get:
	movl	$3, %ecx
	call	.Ljk_ints
	movq	%rax, %r13
	call	.Ljk_size
	call	.Ljk_at
	cmpl	$1, %r13d
	jne	1f
	EM	0x48,0x0f,0xbe,0x00
1:	cmpl	$2, %r13d
	jne	2f
	EM	0x48,0x0f,0xbf,0x00
2:	cmpl	$4, %r13d
	jne	3f
	EM	0x48,0x63,0x00
3:	cmpl	$8, %r13d
	jne	4f
	EM	0x48,0x8b,0x00
4:	jmp	.Ljk_yes
.Ljk_size:					/* 1 2 4 8, or we go */
	cmpq	$8, %r13
	ja	1f
	leaq	-1(%r13), %rax
	testq	%rax, %r13
	jne	1f
	testq	%r13, %r13
	je	1f
	ret
1:	popq	%rcx
	jmp	.Ljk_no
.Ljk_put:
	movl	$4, %ecx
	call	.Ljk_ints
	movq	%rax, %r13
	call	.Ljk_size
	movq	24(%r14), %rdi
	call	jeasy
	testl	%eax, %eax
	je	1f
	call	.Ljk_at
	movq	24(%r14), %rdi
	call	jrcx
	jmp	2f
1:	movl	$8, %edi
	call	jnew
	movq	%rax, %r12
	call	.Ljk_at
	movq	%r12, %rsi
	JM	0x89, 0, W
	movq	24(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	movq	%r12, %rsi
	JM	0x8b, 0, W
2:	cmpl	$1, %r13d
	jne	3f
	EM	0x88,0x08
3:	cmpl	$2, %r13d
	jne	4f
	EM	0x66,0x89,0x08
4:	cmpl	$4, %r13d
	jne	5f
	EM	0x89,0x08
5:	cmpl	$8, %r13d
	jne	6f
	EM	0x48,0x89,0x08
6:	jmp	.Ljk_yes
.Ljk_len:
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$1, 40(%rbx)
	jne	.Ljk_no
	movq	(%r14), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 7, W
	cmpl	$K_LEN, %r12d
	jne	1f
	CALLS	nat_len
	jmp	.Ljk_yes
1:	CALLS	nat_strlen
	jmp	.Ljk_yes
.Ljk_sym:					/* ffi_sym(0,"name"), when it is there already */
	cmpl	$2, 40(%rbx)
	jne	.Ljk_no
	movq	(%r14), %rax
	cmpl	$0, (%rax)
	jne	.Ljk_no
	cmpq	$0, 8(%rax)
	jne	.Ljk_no
	movq	8(%r14), %rax
	cmpl	$1, (%rax)
	jne	.Ljk_no
	movq	16(%rax), %r13
	movq	jsyms(%rip), %r12
	cmpq	$JT+JTSIZE-8, %r12
	jae	.Ljk_no
	addq	$8, jsyms(%rip)
	EM	0x48,0x8b,0x04,0x25		/* the place that keeps it */
	movq	%r12, %rax
	call	je4
	EM	0x48,0x85,0xc0
	call	jnewl
	movl	%eax, %ebx
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	PTR	%r12, 0xbf
	PTR	%r13, 0xbe
	CALLS	nat_sym
	movl	%ebx, %edi
	call	jhere
	jmp	.Ljk_yes
.Ljk_call:
	cmpl	$0, jpure(%rip)
	jne	jno				/* ffi_call(function, list) */
	cmpl	$2, 40(%rbx)
	jne	.Ljk_no
	movq	(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
	movl	$8, %edi
	call	jnew
	movq	%rax, %r13
	movq	(%r14), %rdi
	call	ji
	movq	%r13, %rsi
	JM	0x89, 0, W
	movq	8(%r14), %rdi
	cmpl	$7, (%rdi)
	jne	1f
	movl	80(%rdi), %esi
	cmpl	$64, %esi
	ja	1f
	movq	72(%rdi), %rdi
	call	jmany
	movq	%rax, %rsi
	JM	0x8d, 6, W
	EM	0xba
	movq	8(%r14), %rax
	movl	80(%rax), %eax
	call	je4
	jmp	2f
1:	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	EM	0xba,0xff,0xff,0xff,0xff
2:	movq	%r13, %rsi
	JM	0x8b, 7, W
	CALLS	nat_ffi
	cmpl	$K_INT, %r12d
	jne	3f
	EM	0x48,0x98
3:	jmp	.Ljk_yes

/* ---- statements ---------------------------------------------------------------------------------------------------------------- */

/* what is sure of the variables: kept on the stack of who asks, one byte each */
	.macro	KEEP to
	leaq	jv+12(%rip), %rsi
	xorl	%ecx, %ecx
77:	movl	(%rsi), %eax
	movb	%al, \to(%rsp,%rcx)
	addq	$32, %rsi
	incl	%ecx
	cmpl	jn(%rip), %ecx
	jb	77b
	.endm
	.macro	BACK from
	leaq	jv+12(%rip), %rsi
	xorl	%ecx, %ecx
77:	movzbl	\from(%rsp,%rcx), %eax
	movl	%eax, (%rsi)
	addq	$32, %rsi
	incl	%ecx
	cmpl	jn(%rip), %ecx
	jb	77b
	.endm

/* the answer is nothing, as when statements begin */
	.type	jzero, @function
jzero:
	cmpl	$0, jlast(%rip)
	jne	1f
	ret
1:	cmpl	$0, jpure(%rip)
	jne	jno
	EM	0x31,0xc0
	xorl	%edi, %edi
	movq	$RET, %rsi
	jmp	jstore

/* rdi statements, esi how many */
	.type	jstmts, @function
	.set	JF, 8+2*SLOTS			/* 8: two sets of what is sure */
jstmts:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$JF+8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
.Ljs_next:
	decl	%r12d
	js	.Ljs_out
	movl	jtmp(%rip), %r15d
	movq	jp(%rip), %rax			/* 1 MB is left, or the function is too big */
	subq	jb(%rip), %rax
	cmpq	$JSIZE-1048576, %rax
	ja	jno
	EM	0x41,0xc7,0x45,0x00		/* its line */
	movl	4(%rbx), %eax
	call	je4
	movl	(%rbx), %eax
	leaq	.Ljs_t(%rip), %rdx
	movslq	(%rdx,%rax,4), %rax
	addq	%rdx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Ljs_t:	.long	.Ljs_ex-.Ljs_t, .Ljs_set-.Ljs_t, .Ljs_as-.Ljs_t, .Ljs_ret-.Ljs_t, .Ljs_if-.Ljs_t, .Ljs_wh-.Ljs_t, .Ljs_m-.Ljs_t
	.long	.Ljs_for-.Ljs_t, .Ljs_brk-.Ljs_t, .Ljs_con-.Ljs_t
	.text
.Ljs_done:
	movl	%r15d, jtmp(%rip)
	subq	$-128, %rbx
	jmp	.Ljs_next
.Ljs_out:
	addq	$JF+8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljs_brk:
	movl	jbrk(%rip), %esi
	jmp	1f
.Ljs_con:
	movl	jcon(%rip), %esi
1:	testl	%esi, %esi
	js	jno
	movl	$-1, %eax
	call	jjump
	jmp	.Ljs_done
.Ljs_ex:
	cmpl	$0, jpure(%rip)
	je	3f
	movq	16(%rbx), %rdi
	movl	(%rdi), %eax
	cmpl	$3, %eax
	jne	2f
	call	jt				/* a call may give nothing */
	cmpl	$4, %eax
	jbe	2f
	movq	16(%rbx), %rdi
	call	jquick
	testl	%eax, %eax
	je	jno
	jmp	.Ljs_done
2:	movq	16(%rbx), %rdi
	call	jbits
	jmp	.Ljs_done
3:	movq	$RET, %rsi
	cmpl	$0, jlast(%rip)
	jne	1f
	movl	$40, %edi
	call	jnew
	movq	%rax, %rsi
1:	movq	16(%rbx), %rdi
	call	jval
	jmp	.Ljs_done
.Ljs_ret:
	movq	16(%rbx), %rdi
	cmpl	$0, jpure(%rip)
	je	1f
	call	jt
	movq	jfn(%rip), %rcx
	cmpl	36(%rcx), %eax
	jne	jno
	movq	16(%rbx), %rdi
	call	jbits
	jmp	2f
1:	movq	$RET, %rsi
	call	jval
2:	xorl	%esi, %esi			/* the label 0: the end */
	movl	$-1, %eax
	call	jjump
	jmp	.Ljs_done
.Ljs_as:
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Ljs_ask			/* one of who called us */
	SLOT
	testl	$1, 12(%r11)
	je	.Ljs_ask
.Ljs_set:					/* name := expression */
	movq	8(%rbx), %rdi
	call	jslot
	movl	%eax, %r13d
	cmpl	$0, jpure(%rip)
	je	9f
	call	jpay
	orl	$1, 12(%r11)
	movq	%rsi, %r14
	movl	8(%r11), %eax
	cmpl	$4, %eax
	ja	jno
	movq	16(%rbx), %rdi
	je	8f
	call	jt				/* it is of the kind of its variable */
	cmpl	$4, %eax
	jae	jno
	movq	16(%rbx), %rdi
	call	ji
	movq	%r14, %rsi
	JM	0x89, 0, W
	jmp	.Ljs_done
8:	call	jt
	cmpl	$4, %eax
	jne	jno
	movq	16(%rbx), %rdi
	call	jf
	movq	%r14, %rsi
	JM	0x11, 0, 0xf2000000|OF
	jmp	.Ljs_done
9:	movl	%r13d, %eax
	SLOT
	movq	%rsi, %r14
	movl	8(%r11), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$3, %eax
	je	1f
	cmpl	$4, %eax
	je	1f
	movq	16(%rbx), %rdi			/* a call of ours, or a text, does not read it once it writes it */
	cmpl	$1, (%rdi)
	je	3f
	cmpl	$3, (%rdi)
	jne	2f
	movq	24(%rdi), %rdi
	call	juser
	testq	%rax, %rax
	jne	3f
2:	movl	$40, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	16(%rbx), %rdi
	movq	%rax, %rsi
	call	jval
	popq	%rdi
	popq	%rdi
	movq	%r14, %rsi
	call	jcopy
	jmp	5f
1:	testl	$1, 12(%r11)			/* the kind is there already */
	je	3f
	cmpl	$4, %eax
	je	3f
	movq	16(%rbx), %rdi
	call	ji
	leaq	8(%r14), %rsi
	JM	0x89, 0, W
	jmp	5f
3:	movq	16(%rbx), %rdi
	movq	%r14, %rsi
	call	jval
5:	movl	%r13d, %eax
	SLOT
	testl	$1, 12(%r11)
	jne	.Ljs_done
	orl	$1, 12(%r11)
	movl	%r13d, %eax
	movq	8(%rbx), %rdx
	call	jname
	jmp	.Ljs_done
/* the variable eax is called rdx */
jname:	pushq	%rax
	PTR	%rdx, 0xb8
	popq	%rsi
	movslq	%esi, %rsi
	imulq	$48, %rsi, %rsi
	JM	0x89, 0, W
	ret
.Ljs_if:
	call	jnewl
	movl	%eax, %r13d
	movq	24(%rbx), %rdi
	movl	%eax, %esi
	xorl	%edx, %edx
	call	jcond
	KEEP	8
	call	jzero
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jstmts
	cmpq	$0, 48(%rbx)
	jne	1f
	BACK	8
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljs_done
1:	call	jnewl
	movl	%eax, %r14d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r13d, %edi
	call	jhere
	KEEP	8+SLOTS
	BACK	8
	call	jzero
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	jstmts
	movl	%r14d, %edi
	call	jhere
	/* sure is what both ways did; one that ends in ^ says nothing */
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	jends
	testl	%eax, %eax
	je	2f
	BACK	8+SLOTS
	jmp	.Ljs_done
2:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jends
	testl	%eax, %eax
	jne	.Ljs_done
	leaq	jv+12(%rip), %rsi
	xorl	%ecx, %ecx
3:	movzbl	8+SLOTS(%rsp,%rcx), %eax
	andl	%eax, (%rsi)
	addq	$32, %rsi
	incl	%ecx
	cmpl	jn(%rip), %ecx
	jb	3b
	jmp	.Ljs_done
/* do these statements end the function for sure? */
jends:	testl	%esi, %esi
	je	1f
	movslq	%esi, %rsi
	shlq	$7, %rsi
	movl	-128(%rdi,%rsi), %ecx
	cmpl	$3, %ecx
	je	2f
	cmpl	$8, %ecx
	jae	2f
1:	xorl	%eax, %eax
	ret
2:	movl	$1, %eax
	ret
.Ljs_wh:
	pushq	jbrk(%rip)			/* and jcon */
	pushq	%rax
	call	jnewl
	movl	%eax, %r13d			/* the condition */
	movl	%eax, jcon(%rip)
	call	jnewl
	movl	%eax, %r14d			/* the body */
	call	jnewl
	movl	%eax, jbrk(%rip)
	movl	%r13d, %esi
	movl	$-1, %eax
	call	jjump
	KEEP	24
	movl	%r14d, %edi
	call	jhere
	call	jzero
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jstmts
	BACK	24
	movl	%r13d, %edi
	call	jhere
	movq	24(%rbx), %rdi
	movl	%r14d, %esi
	movl	$1, %edx
	call	jcond
	movl	jbrk(%rip), %edi
	call	jhere
	popq	%rax
	popq	jbrk(%rip)
	jmp	.Ljs_done
.Ljs_for:
	pushq	jbrk(%rip)
	pushq	%rax
	movq	%rbx, %rdi
	call	jloopv
	movl	%eax, %r13d
	SLOT
	cmpl	$1, 8(%r11)
	je	.Ljs_count
	cmpl	$0, jpure(%rip)
	jne	jno
	movl	$48, %edi			/* the list, and where we are */
	call	jnew
	movq	%rax, %r14
	movq	120(%rbx), %rdi
	movq	%rax, %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x83, 7
	EM	4
	EM	0x0f,0x85
	leaq	nat_nolist(%rip), %rdi
	call	jrel
	leaq	40(%r14), %rsi
	JM	0xc7, 0, W
	xorl	%eax, %eax
	call	je4
	KEEP	24
	call	jnewl
	movl	%eax, jcon(%rip)
	call	jnewl
	movl	%eax, jbrk(%rip)
	call	jnewl
	pushq	%rax				/* again */
	pushq	%rax
	movl	%eax, %edi
	call	jhere
	leaq	40(%r14), %rsi
	JM	0x8b, 0, W
	leaq	32(%r14), %rsi
	JM	0x3b, 0
	movl	jbrk(%rip), %esi
	movl	$13, %eax
	call	jjump
	EM	0x48,0x6b,0xc0,40		/* its element: rax*40 + the first */
	leaq	24(%r14), %rsi
	JM	0x03, 0, W
	EM	0x0f,0x10,0x00,0x0f,0x10,0x48,0x10,0x48,0x8b,0x40,0x20
	movl	%r13d, %eax
	SLOT
	JM	0x11, 0, OF
	addq	$16, %rsi
	JM	0x11, 1, OF
	addq	$16, %rsi
	JM	0x89, 0, W
	jmp	.Ljs_body
.Ljs_count:					/* for each number from a to b: no list */
	movl	$16, %edi
	call	jnew
	movq	%rax, %r14
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	(%rax), %rdi
	call	ji
	movq	%r14, %rsi
	JM	0x89, 0, W
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
	call	ji
	leaq	8(%r14), %rsi
	JM	0x89, 0, W
	KEEP	24
	call	jnewl
	movl	%eax, jcon(%rip)
	call	jnewl
	movl	%eax, jbrk(%rip)
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %edi
	call	jhere
	movq	%r14, %rsi
	JM	0x8b, 0, W
	leaq	8(%r14), %rsi
	JM	0x3b, 0, W
	movl	jbrk(%rip), %esi
	movl	$13, %eax
	call	jjump
	movl	%r13d, %eax
	cmpl	$0, jpure(%rip)
	je	1f
	call	jpay
	orl	$3, 12(%r11)
	JM	0x89, 0, W
	jmp	2f
1:	SLOT
	movl	$1, %edi
	call	jstore
.Ljs_body:
	movl	%r13d, %eax
	SLOT
	orl	$3, 12(%r11)
	movq	112(%rbx), %rdx
	call	jname
2:
	call	jzero
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jstmts
	movl	jcon(%rip), %edi
	call	jhere
	movq	%r14, %rsi
	movl	%r13d, %eax
	movq	%rsi, %rdi
	SLOT
	cmpl	$1, 8(%r11)
	movq	%rdi, %rsi
	je	1f
	addq	$40, %rsi
1:	JM	0xff, 0, W			/* incq */
	popq	%rsi
	popq	%rsi
	movl	$-1, %eax
	call	jjump
	movl	jbrk(%rip), %edi
	call	jhere
	BACK	24
	movl	%r13d, %eax			/* it is not seen after the loop */
	leaq	jdead(%rip), %rdx
	cmpl	$0, jpure(%rip)
	jne	1f
	call	jname
1:	popq	%rax
	popq	jbrk(%rip)
	jmp	.Ljs_done
.Ljs_m:
	/* numbers, names and `_` are for us; what takes a value apart is not */
	movslq	104(%rbx), %rcx
	movq	80(%rbx), %rdx
1:	decq	%rcx
	js	2f
	movq	(%rdx,%rcx,8), %rax
	cmpl	$14, (%rax)
	jb	1b
	jmp	.Ljs_names
2:	movl	$40, %edi
	call	jnew
	movq	%rax, %r14
	movq	24(%rbx), %rdi
	cmpl	$0, jpure(%rip)
	je	1f
	call	jt				/* fast: only an Int, that goes without its kind */
	cmpl	$1, %eax
	jne	jno
	movq	24(%rbx), %rdi
	call	ji
	leaq	8(%r14), %rsi
	JM	0x89, 0, W
	jmp	3f
1:	movq	%rax, %rsi
	call	jval
3:
	KEEP	8
	leaq	8+SLOTS(%rsp), %rdi		/* what all arms do */
	movl	$SLOTS, %ecx
	movb	$-1, %al
	rep stosb
	call	jnewl
	movl	%eax, (%rsp)			/* the end */
	xorl	%r13d, %r13d
	movl	$0, 4(%rsp)			/* 1 when one takes anything */
3:	cmpl	104(%rbx), %r13d
	jge	7f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movl	(%rdi), %eax
	testl	%eax, %eax
	je	4f
	movq	16(%rdi), %rdx
	cmpl	$1, %eax
	je	56f				/* a text */
	cmpl	$2, %eax
	jne	6f				/* never the case */
	movq	16(%rdi), %rax
	cmpw	$'_', (%rax)
	je	5f
	pushq	%rax
	pushq	%rax
	movq	%rax, %rdi
	leaq	jk_else(%rip), %rsi
	call	qcmp
	popq	%rdx
	popq	%rdx
	testl	%eax, %eax
	je	5f
56:	cmpl	$0, jpure(%rip)
	jne	6f				/* an Int is no text */
	movq	%r14, %rsi
	JM	0x8d, 7, W
	PTR	%rdx, 0xbe
	CALLS	nat_case
	EM	0x85,0xc0
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	jmp	8f
4:	pushq	8(%rdi)
	call	jnewl
	pushq	%rax
	cmpl	$0, jpure(%rip)
	jne	41f
	movq	%r14, %rsi
	JM	0x83, 7
	EM	1
	movl	(%rsp), %esi
	movl	$5, %eax
	call	jjump
41:	popq	%rcx
	popq	%rax
	pushq	%rcx
	pushq	%rcx
	call	jnum
	leaq	8(%r14), %rsi
	JM	0x3b, 0, W
	movl	(%rsp), %esi
	movl	$5, %eax
	call	jjump
	jmp	8f
5:	movl	$1, 4(%rsp)
	call	jnewl
	pushq	%rax
	pushq	%rax
8:	call	jzero
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jstmts
	movl	16(%rsp), %esi
	movl	$-1, %eax
	call	jjump
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jends
	testl	%eax, %eax
	jne	82f
	leaq	jv+12(%rip), %rsi
	xorl	%ecx, %ecx
81:	movl	(%rsi), %eax
	andb	%al, 24+SLOTS(%rsp,%rcx)
	addq	$32, %rsi
	incl	%ecx
	cmpl	jn(%rip), %ecx
	jb	81b
82:	popq	%rdi
	popq	%rdi
	call	jhere
	BACK	8
	cmpl	$0, 4(%rsp)
	jne	7f
6:	incl	%r13d
	jmp	3b
7:	movl	(%rsp), %edi
	call	jhere
	cmpl	$0, 4(%rsp)
	je	.Ljs_done
	BACK	8+SLOTS
	leaq	jv+12(%rip), %rsi		/* seen is as before, also when no arm said it */
	xorl	%ecx, %ecx
9:	movzbl	8(%rsp,%rcx), %eax
	andl	$2, %eax
	movl	(%rsi), %edx
	andl	$1, %edx
	orl	%eax, %edx
	movl	%edx, (%rsi)
	addq	$32, %rsi
	incl	%ecx
	cmpl	jn(%rip), %ecx
	jb	9b
	jmp	.Ljs_done

/* a statement of the evaluator that may bind variables of ours: they have their names from here on */
.Ljs_names:
	cmpl	$0, jpure(%rip)
	jne	jno
	xorl	%r13d, %r13d
1:	cmpl	jn(%rip), %r13d
	jge	.Ljs_ask
	movl	%r13d, %eax
	SLOT
	cmpl	$2, 12(%r11)
	jne	2f
	movl	$3, 12(%r11)
	pushq	(%r11)
	pushq	%rax
	subq	$8, %rsi
	JM	0x81, 7, W			/* unless it has it */
	leaq	jdead(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r14d
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	popq	%rax
	popq	%rdx
	call	jname
	movl	%r14d, %edi
	call	jhere
2:	incl	%r13d
	jmp	1b
.Ljs_ask:
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$0, jbrk(%rip)			/* it cannot leave a loop of ours */
	jns	jno_if_leaves
.Ljs_ask2:
	movq	$RET, %rsi
	JM	0x8d, 7, W
	PTR	%rbx, 0xbe
	CALLS	nat_stmt
	EM	0x85,0xc0
	xorl	%esi, %esi
	movl	$5, %eax
	call	jjump
	jmp	.Ljs_done
jno_if_leaves:
	movq	%rbx, %rdi
	movl	$1, %esi
	call	jleaves
	testl	%eax, %eax
	jne	jno
	jmp	.Ljs_ask2

/* is there a break or continue in these arms? (a match asked of the evaluator, inside of a loop of ours) */
	.type	jleaves, @function
jleaves:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	8f
	movl	(%rbx), %eax
	cmpl	$8, %eax
	jae	7f
	cmpl	$4, %eax
	je	2f
	cmpl	$6, %eax
	je	3f
5:	subq	$-128, %rbx
	jmp	1b
2:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jleaves
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	5b
	call	jleaves
	testl	%eax, %eax
	jne	9f
	jmp	5b
3:	movslq	104(%rbx), %r13
4:	decq	%r13
	js	5b
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jleaves
	testl	%eax, %eax
	jne	9f
	jmp	4b
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- a function ------------------------------------------------------------------------------------------------------------------- */

/* rax a function > rax its number: 96 bytes each */
	.type	jindex, @function
jindex:
	subq	fns(%rip), %rax
	shrq	$5, %rax
	imull	$0xaaaaaaab, %eax, %eax
	ret

/* the jumps, now that everything has its place */
jlink:
	xorl	%ecx, %ecx
	leaq	jfixs(%rip), %rsi
	leaq	jlabs(%rip), %rdi
	movq	jb(%rip), %r8
8:	cmpl	jfix(%rip), %ecx
	jge	9f
	movl	(%rsi,%rcx,8), %eax
	movl	4(%rsi,%rcx,8), %edx
	movl	(%rdi,%rdx,4), %edx
	subl	%eax, %edx
	subl	$4, %edx
	movl	%edx, (%r8,%rax)
	incl	%ecx
	jmp	8b
9:	ret

/* rdi a function of the program > rax its code, 0 when it stays with the evaluator */
	.type	jcompile, @function
jcompile:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsp, jsp(%rip)
	movq	%rsp, jsp_all(%rip)
	movq	%rbp, jrbp(%rip)
	movq	jp(%rip), %r12
	movq	(%rbx), %rax			/* names are looked for from its module */
	movq	%rax, chk_mod(%rip)
	movq	%rbx, jfn(%rip)
	cmpq	$0, 48(%rbx)			/* requires, ensures, fuel */
	jne	jno
	cmpq	$0, 56(%rbx)
	jne	jno
	cmpb	$0, 72(%rbx)
	jne	jno
	xorl	%eax, %eax
	movl	%eax, jn(%rip)
	movl	%eax, jpass(%rip)
	movl	%eax, jfix(%rip)
	movq	%rax, jway(%rip)
	movl	%eax, jpure(%rip)
	movl	$1, jlab(%rip)
	movl	$-RET, %eax
	movl	%eax, jtmp(%rip)
	movl	%eax, jmax(%rip)
	movl	$-1, jbrk(%rip)
	movl	$-1, jcon(%rip)
	xorl	%r13d, %r13d
1:	cmpl	32(%rbx), %r13d
	jge	2f
	movslq	%r13d, %rax
	shlq	$4, %rax
	addq	24(%rbx), %rax
	movl	8(%rax), %r14d
	movq	(%rax), %rdi
	xorl	%esi, %esi
	movl	$3, %edx
	call	jadd
	SLOT
	cmpl	$1, %r14d
	je	11f
	cmpl	$3, %r14d
	je	11f
	cmpl	$4, %r14d
	je	11f
	movl	$6, %r14d
11:	movl	%r14d, 8(%r11)
	incl	%r13d
	jmp	1b
2:	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jwalk
	movl	$1, jpass(%rip)
3:	movl	$0, jchg(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jwalk
	cmpl	$0, jchg(%rip)
	jne	3b
	leaq	jv+8(%rip), %rcx		/* what nobody knows is anything */
	movl	$SLOTS, %eax
4:	cmpl	$7, (%rcx)
	jne	5f
	movl	$6, (%rcx)
5:	addq	$32, %rcx
	decl	%eax
	jne	4b
	movl	88(%rbx), %esi			/* does the last value matter? */
	movq	80(%rbx), %rdi
	call	jends
	xorl	$1, %eax
	cmpl	$0, 36(%rbx)
	jne	6f
	xorl	%eax, %eax
6:	movl	%eax, jlast(%rip)
	movq	%rbx, %rdi			/* the fast way in, when it can have one */
	call	jsign
	testl	%eax, %eax
	je	.Ljc_usual
	leaq	nat_slowly(%rip), %rax
	movq	%rax, jway(%rip)
	cmpl	$0, jlast(%rip)
	jne	.Ljc_usual
	call	jquickly
	testq	%rax, %rax
	je	.Ljc_usual
	movq	%rax, jway(%rip)
	movq	jp(%rip), %r12			/* and the usual one goes there */
	EM	0xb8
	movq	%rbx, %rax
	call	jindex
	call	je4
	EM	0xe9
	leaq	nat_values(%rip), %rdi
	call	jrel
	jmp	9f
.Ljc_usual:
	/* in */
	EM	0x55,0x48,0x89,0xe5,0x41,0x54,0x41,0x55,0x53,0x52,0x48,0x81,0xec
	movq	jp(%rip), %r14
	call	je4
	EM	0x48,0x89,0xfb,0xb8
	movl	jn(%rip), %eax
	call	je4
	CALLS	nat_enter
	EM	0x89,0x4d,0xd8,0x85,0xc0
	call	jnewl
	movl	%eax, %r15d
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	movl	$1, jlast(%rip)			/* the answer starts as nothing, always */
	movl	jlast(%rip), %eax
	call	jzero
	movl	88(%rbx), %esi
	movq	80(%rbx), %rdi
	call	jends
	xorl	$1, %eax
	cmpl	$0, 36(%rbx)
	jne	7f
	xorl	%eax, %eax
7:	movl	%eax, jlast(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jstmts
	/* out */
	xorl	%edi, %edi
	call	jhere
	movq	$RET, %rsi
	JM	0x10, 0, OF
	movq	$RET+16, %rsi
	JM	0x10, 1, OF
	movq	$RET+32, %rsi
	JM	0x8b, 0, W
	EM	0x0f,0x11,0x03,0x0f,0x11,0x4b,0x10,0x48,0x89,0x43,0x20
	EM	0x8b,0x45,0xd8,0x89,0x04,0x25
	leaq	env_n(%rip), %rax
	call	je4
	EM	0xff,0x0c,0x25
	leaq	eval_depth(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r13d
	movl	%r13d, %edi
	call	jhere
	EM	0x48,0x89,0xd8,0x48,0x8d,0x65,0xe8,0x5b,0x41,0x5d,0x41,0x5c,0x5d,0xc3
	/* the arguments are not what it says: by the evaluator */
	movl	%r15d, %edi
	call	jhere
	EM	0x48,0x89,0xdf,0x48,0x8b,0x55,0xe0,0xb9
	movl	32(%rbx), %eax
	call	je4
	PTR	%rbx, 0xbe
	CALLS	eval_fn_body
	movl	%r13d, %esi
	movl	$-1, %eax
	call	jjump
	movl	jmax(%rip), %eax
	subl	$32, %eax
	addl	$15, %eax
	andl	$-16, %eax
	movl	%eax, (%r14)
	call	jlink
9:	movq	%r12, %rax
	jmp	10f
.Ljc_no:
	cmpl	$0, jpure(%rip)
	jne	jquickly_no
	cmpl	$0, nat_why(%rip)
	je	1f
	movq	jfn(%rip), %rcx
	movq	(%rcx), %rdx
	movq	8(%rcx), %rcx
	movl	$2, %edi
	leaq	n_whyt(%rip), %rsi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	dprintf@PLT
	movq	jsp(%rip), %rsp
1:	xorl	%eax, %eax
	movq	%rax, jno_v(%rip)
	jmp	12f
10:	movq	%rax, jno_v(%rip)
12:	movq	$0, chk_mod(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	/* its fast way in, for who calls it like that */
	leaq	nat_slowly(%rip), %rcx
	cmpq	$0, jway(%rip)
	cmovne	jway(%rip), %rcx
	movq	jfn(%rip), %rax
	popq	%rbx
	subq	fns(%rip), %rax
	shrq	$5, %rax
	imull	$0xaaaaaaab, %eax, %eax
	movq	jfast(%rip), %rdx
	movq	%rcx, (%rdx,%rax,8)
	movq	jno_v(%rip), %rax
	ret
	.local	jno_v
	.comm	jno_v, 8, 8
	.section .rodata
jk_else: .string "else"
	.text

/* the fast kind of rbx, analysed already > rax its code, 0 when it cannot be. jno comes back to jquickly_no */
	.type	jquickly, @function
jquickly:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rsp, jsp(%rip)
	movq	jp(%rip), %r12
	movq	%r12, jfrom(%rip)
	movl	$1, jpure(%rip)
	leaq	jv(%rip), %r11			/* all of its variables are numbers */
	xorl	%ecx, %ecx
1:	cmpl	jn(%rip), %ecx
	jge	2f
	cmpl	$4, 8(%r11)
	ja	jno
	movl	$0, 24(%r11)
	addq	$32, %r11
	incl	%ecx
	jmp	1b
2:	movl	$1, jmul(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	juses
	/* the four that are used most get a register */
	movl	$0, jregs(%rip)
	xorl	%ecx, %ecx
	leaq	jv(%rip), %r11
3:	cmpl	jn(%rip), %ecx
	jge	4f
	movl	$-1, 28(%r11)
	addq	$32, %r11
	incl	%ecx
	jmp	3b
4:	cmpl	$4, jregs(%rip)
	jge	7f
	leaq	jv(%rip), %r11
	xorl	%ecx, %ecx
	xorl	%edx, %edx			/* most so far, and who */
	xorl	%eax, %eax
5:	cmpl	jn(%rip), %ecx
	jge	6f
	cmpl	$4, 8(%r11)
	je	51f
	cmpl	$-1, 28(%r11)
	jne	51f
	cmpl	%edx, 24(%r11)
	jbe	51f
	movl	24(%r11), %edx
	movq	%r11, %rax
51:	addq	$32, %r11
	incl	%ecx
	jmp	5b
6:	testq	%rax, %rax
	je	7f
	movl	jregs(%rip), %ecx
	incl	jregs(%rip)
	leaq	jr_n(%rip), %rdx
	movzbl	(%rdx,%rcx), %ecx
	movl	%ecx, 28(%rax)
	jmp	4b
	.section .rodata
jr_n:	.byte	3, 12, 14, 15
jr_push: .byte	0x53,0x90, 0x41,0x54, 0x41,0x56, 0x41,0x57
jr_pop:	.byte	0x5b,0x90, 0x41,0x5c, 0x41,0x5e, 0x41,0x5f
	.text
7:	movl	jregs(%rip), %eax		/* r13 and those are kept under rbp; then the other variables */
	leal	8(,%rax,8), %eax
	movl	%eax, jtmp(%rip)
	movl	%eax, jmax(%rip)
	leaq	jv(%rip), %r13
	xorl	%r14d, %r14d
8:	cmpl	jn(%rip), %r14d
	jge	9f
	cmpl	$-1, 28(%r13)
	jne	81f
	movl	$8, %edi
	call	jnew
	movl	%eax, 28(%r13)
81:	addq	$32, %r13
	incl	%r14d
	jmp	8b
9:	EM	0x55,0x48,0x89,0xe5,0x41,0x55
	leaq	jr_push(%rip), %rsi
	call	jr_all
	EM	0x48,0x81,0xec
	movq	jp(%rip), %r15
	call	je4
	EM	0xff,0x04,0x25
	leaq	sp_res(%rip), %rax
	call	je4
	EM	0x8b,0x04,0x25
	leaq	eval_depth(%rip), %rax
	call	je4
	EM	0xff,0xc0,0x3b,0x04,0x25
	leaq	nat_lim(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r14d
	movl	%eax, %esi
	movl	$15, %eax
	call	jjump
	EM	0x89,0x04,0x25
	leaq	eval_depth(%rip), %rax
	call	je4
	EM	0x49,0xbb				/* mov r11, the function */
	movq	%rbx, %rax
	call	je8
	EM	0x4c,0x89,0x1c,0xc5
	leaq	run_fn_arr(%rip), %rax
	call	je4
	EM	0x4c,0x8d,0x2c,0x85
	leaq	run_loc_arr(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %edi
	call	jhere
	/* its arguments go to their places */
	movl	32(%rbx), %ebx
10:	decl	%ebx
	js	12f
	cmpl	$4, %ebx
	jb	11f
	leal	-4(%rbx), %eax			/* mov rax,r8|r9 */
	EM	0x4c,0x89
	movq	jp(%rip), %r11
	leal	0xc0(,%rax,8), %eax
	movb	%al, (%r11)
	incq	jp(%rip)
	movl	%ebx, %eax
	call	jpay
	JM	0x89, 0, W
	jmp	10b
11:	movl	%ebx, %eax
	call	jpay
	leaq	jq_reg(%rip), %rcx
	movl	(%rcx,%rbx,4), %edi
	shll	$8, %edi
	orl	$W|0x89, %edi
	call	jmem
	jmp	10b
12:	movq	jfn(%rip), %rbx
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jstmts
	xorl	%edi, %edi
	call	jhere
	EM	0xff,0x0c,0x25
	leaq	eval_depth(%rip), %rax
	call	je4
	movl	jregs(%rip), %eax		/* lea rsp,[rbp-8*(1+registers)] */
	EM	0x48,0x8d,0x65
	notl	%eax
	shll	$3, %eax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	call	jr_back
	EM	0x41,0x5d,0x5d,0xc3
	movl	%r14d, %edi			/* too deep, or somebody counts */
	call	jhere
	EM	0x49,0xbb
	movq	%rbx, %rax
	call	je8
	CALLS	nat_deeper
	movl	%r13d, %esi
	movl	$-1, %eax
	call	jjump
	movl	jregs(%rip), %ecx		/* the frame, so that rsp is a multiple of 16 */
	leal	8(,%rcx,8), %ecx
	movl	jmax(%rip), %eax
	addl	$15, %eax
	andl	$-16, %eax
	subl	%ecx, %eax
	movl	%eax, (%r15)
	call	jlink
	movq	%r12, %rax
	jmp	13f
jquickly_no:
	movq	jfrom(%rip), %rax
	movq	%rax, jp(%rip)
	xorl	%eax, %eax
13:	movl	$0, jpure(%rip)
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	/* as it was before, for the usual one */
	pushq	%rax
	movl	$0, jfix(%rip)
	movl	$1, jlab(%rip)
	movl	$-RET, %eax
	movl	%eax, jtmp(%rip)
	movl	%eax, jmax(%rip)
	movl	$-1, jbrk(%rip)
	movl	$-1, jcon(%rip)
	leaq	jv(%rip), %r11
	xorl	%ecx, %ecx
14:	cmpl	jn(%rip), %ecx
	jge	15f
	movl	$3, %eax
	cmpl	32(%rbx), %ecx
	jl	141f
	movl	$2, %eax
	cmpq	$0, 16(%r11)
	je	141f
	xorl	%eax, %eax
141:	movl	%eax, 12(%r11)
	addq	$32, %r11
	incl	%ecx
	jmp	14b
15:	movq	jsp_all(%rip), %rax
	movq	%rax, jsp(%rip)
	popq	%rax
	ret
	.local	jfrom, jway, jsp_all, jrbp
	.comm	jrbp, 8, 8
	.comm	jfrom, 8, 8
	.comm	jway, 8, 8
	.comm	jsp_all, 8, 8

/* two bytes for each register that is used, from rsi (0x90 is nothing); back: the last one first */
jr_all:	xorl	%ecx, %ecx
1:	cmpl	jregs(%rip), %ecx
	jge	2f
	movzwl	(%rsi,%rcx,2), %eax
	call	jr_one
	incl	%ecx
	jmp	1b
2:	ret
jr_back: leaq	jr_pop(%rip), %rsi
	movl	jregs(%rip), %ecx
1:	decl	%ecx
	js	2b
	movzwl	(%rsi,%rcx,2), %eax
	call	jr_one
	jmp	1b
jr_one:	movq	jp(%rip), %r11
	movw	%ax, (%r11)
	addq	$2, jp(%rip)
	cmpb	$0x90, %ah
	jne	1f
	decq	jp(%rip)
1:	ret

/* how many times each variable is used: rdi statements, esi how many */
	.type	juses, @function
juses:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	jmul(%rip)
	movq	%rdi, %rbx
	movl	%esi, %r12d
.Lju_next:
	decl	%r12d
	js	.Lju_out
	movl	(%rsp), %eax
	movl	%eax, jmul(%rip)
	movl	(%rbx), %eax
	cmpl	$2, %eax
	ja	1f
	testl	%eax, %eax
	je	2f
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	jno
	SLOT
	movl	jmul(%rip), %eax
	addl	%eax, 24(%r11)
2:	movq	16(%rbx), %rdi
	call	jusex
	jmp	.Lju_n
1:	cmpl	$3, %eax
	je	2b
	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	je	4f
	cmpl	$6, %eax
	je	5f
	cmpl	$7, %eax
	jne	.Lju_n
	movq	120(%rbx), %rdi			/* for: only over a range */
	call	jusex
	movq	%rbx, %rdi
	call	jloopv
	SLOT
	cmpl	$1, 8(%r11)
	jne	jno
	orl	$2, 12(%r11)
	shll	$3, jmul(%rip)
	movl	jmul(%rip), %ecx
	addl	%ecx, 24(%r11)
	pushq	%r11
	pushq	%r11
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	juses
	popq	%r11
	popq	%r11
	andl	$-3, 12(%r11)
	jmp	.Lju_n
3:	movq	24(%rbx), %rdi
	call	jusex
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	juses
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	.Lju_n
	call	juses
	jmp	.Lju_n
4:	shll	$3, jmul(%rip)
	movq	24(%rbx), %rdi
	call	jusex
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	juses
	jmp	.Lju_n
5:	movq	24(%rbx), %rdi
	call	jusex
	movslq	104(%rbx), %r13
6:	decq	%r13
	js	.Lju_n
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	juses
	jmp	6b
.Lju_n:	subq	$-128, %rbx
	jmp	.Lju_next
.Lju_out:
	popq	%rax
	movl	%eax, jmul(%rip)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.type	jusex, @function
jusex:					/* the same of an expression. What cannot be fast ends it */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	cmpl	$8, %eax
	je	9f
	cmpl	$9, %eax
	je	9f
	cmpl	$2, %eax
	je	1f
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	cmpl	$3, %eax
	jne	jno
	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
3:	decq	%r12
	js	9f
	movq	(%r13,%r12,8), %rdi
	call	jusex
	jmp	3b
1:	movq	16(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	jno
	SLOT
	movl	jmul(%rip), %eax
	addl	%eax, 24(%r11)
	jmp	9f
2:	movq	48(%rbx), %rdi
	call	jusex
	movq	56(%rbx), %rdi
	call	jusex
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the first calls of a function come here: rdi rsi rdx ecx as for eval_fn */
	.type	nat_first, @function
nat_first:
	pushq	%rbx
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	subq	$8, %rsp
	movq	%rsi, %rbx
	movq	%rsi, %rax
	call	jindex
	movl	%eax, %r12d
	movq	jcnt(%rip), %rcx
	incb	(%rcx,%r12)
	cmpb	$3, (%rcx,%r12)
	jae	1f
	cmpb	$1, (%rcx,%r12)
	jne	2f
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jhas
	testl	%eax, %eax
	je	2f
1:	call	nat_make
	movq	jtab(%rip), %rcx
	movq	(%rcx,%r12,8), %rax
	jmp	4f
2:	leaq	eval_fn_body(%rip), %rax
4:	addq	$8, %rsp
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbx
	jmp	*%rax
/* the code of the function rbx, that is number r12 */
nat_make:
	movl	$3, %esi			/* write */
	subq	$8, %rsp
	call	nat_pages
	movq	jp(%rip), %rax
	pushq	%rax
	pushq	%rax
	movq	%rbx, %rdi
	call	jcompile
	popq	%rdx
	popq	%rdx
	testq	%rax, %rax
	jne	3f
	movq	%rdx, jp(%rip)
	leaq	eval_fn_body(%rip), %rax
3:	movq	jtab(%rip), %rcx
	movq	%rax, (%rcx,%r12,8)
	movl	$5, %esi			/* run */
	call	nat_pages
	addq	$8, %rsp
	ret

/* the first fast call of a function: eax its number, its arguments where they go */
	.type	nat_fast1, @function
nat_fast1:
	pushq	%rbx
	pushq	%r12
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	pushq	%r8
	pushq	%r9
	pushq	%rax
	movl	%eax, %r12d
	imulq	$96, %r12, %rbx
	addq	fns(%rip), %rbx
	call	nat_make
	popq	%rax
	popq	%r9
	popq	%r8
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	popq	%r12
	popq	%rbx
	movq	jfast(%rip), %r11
	jmp	*(%r11,%rax,8)

/* the fast way into a function that only has the usual one: its arguments become values, and its answer a number */
	.type	nat_slowly, @function
nat_slowly:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	subq	$336, %rsp			/* 0 the answer  48 the arguments  288 their numbers */
	movq	%rdi, 288(%rsp)
	movq	%rsi, 296(%rsp)
	movq	%rdx, 304(%rsp)
	movq	%rcx, 312(%rsp)
	movq	%r8, 320(%rsp)
	movq	%r9, 328(%rsp)
	movl	%eax, %r12d
	imulq	$96, %r12, %rbx
	addq	fns(%rip), %rbx
	movl	32(%rbx), %ecx
	movq	24(%rbx), %rsi
	leaq	48(%rsp), %rdx
	xorl	%edi, %edi
	pxor	%xmm0, %xmm0
1:	cmpl	%ecx, %edi
	jge	2f
	movl	8(%rsi), %eax
	cmpl	$4, %eax
	sete	%r8b
	movzbl	%r8b, %r8d
	addl	%r8d, %eax
	movl	%eax, (%rdx)
	movq	288(%rsp,%rdi,8), %rax
	movq	%rax, 8(%rdx)
	movups	%xmm0, 16(%rdx)
	movl	$0, 32(%rdx)
	addq	$40, %rdx
	addq	$16, %rsi
	incl	%edi
	jmp	1b
2:	movq	%rsp, %rdi
	movq	%rbx, %rsi
	leaq	48(%rsp), %rdx
	movq	jtab(%rip), %rax
	call	*(%rax,%r12,8)
	movl	36(%rbx), %eax
	testl	%eax, %eax
	je	3f
	cmpl	$4, %eax
	sete	%cl
	movzbl	%cl, %ecx
	addl	%ecx, %eax
	cmpl	(%rsp), %eax
	je	3f
	movq	%rsp, %rdi
	movq	8(%rbx), %rsi
	call	nat_guard
3:	movq	8(%rsp), %rax
	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret

/* the usual way into a function that is fast: eax its number, rdi rsi rdx ecx as for eval_fn */
	.type	nat_values, @function
nat_values:
	movq	24(%rsi), %r8
	movl	32(%rsi), %r9d
	movq	%rdx, %r10
1:	decl	%r9d
	js	2f
	movl	8(%r8), %r11d
	cmpl	$4, %r11d
	jne	11f
	incl	%r11d
11:	cmpl	(%r10), %r11d
	jne	eval_fn_body			/* not what it says it takes */
	addq	$16, %r8
	addq	$40, %r10
	jmp	1b
2:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r10
	movl	32(%rsi), %r11d			/* no further than there are */
	testl	%r11d, %r11d
	je	3f
	movq	8(%r10), %rdi
	decl	%r11d
	je	3f
	movq	48(%r10), %rsi
	decl	%r11d
	je	3f
	movq	88(%r10), %rdx
	decl	%r11d
	je	3f
	movq	128(%r10), %rcx
	decl	%r11d
	je	3f
	movq	168(%r10), %r8
	decl	%r11d
	je	3f
	movq	208(%r10), %r9
3:	movq	jfast(%rip), %r11
	call	*(%r11,%rax,8)
	movl	36(%r12), %ecx
	pxor	%xmm0, %xmm0
	xorl	%edx, %edx
	testl	%ecx, %ecx
	cmove	%rdx, %rax
	cmpl	$4, %ecx
	jne	4f
	incl	%ecx
4:	movl	%ecx, (%rbx)
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movl	$0, 32(%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* a fast call that is deep, or one of a program that counts its calls: eax how deep, r11 the function > r13 its line. Its arguments
 * are not touched */
	.type	nat_deeper, @function
nat_deeper:
	movl	%eax, eval_depth(%rip)
	movl	sp_recl(%rip), %r13d
	testl	%r13d, %r13d
	jg	1f
	movl	$1024, %r13d
1:	cmpl	%r13d, %eax
	jg	nat_deep
	cmpl	$0, sp_qon(%rip)
	je	2f
	cmpl	$0, sp_quota(%rip)
	jle	nat_quota
	decl	sp_quota(%rip)
2:	leaq	jdummy(%rip), %r13
	cmpl	$4095, %eax
	ja	3f
	leaq	run_fn_arr(%rip), %r13
	movq	%r11, (%r13,%rax,8)
	leaq	run_loc_arr(%rip), %r13
	leaq	(%r13,%rax,4), %r13
3:	ret
	.data
	.balign	4
	.globl	nat_lim
nat_lim: .long	1024				/* 0 when somebody set a limit or counts: then every call asks */
	.text

/* esi how the pages from the last code on may be used: 1 MB, more when it is done writing */
nat_pages:
	movq	jp(%rip), %rdi
	cmpl	$5, %esi
	jne	1f
	movq	nat_from(%rip), %rdi
1:	andq	$-4096, %rdi
	movq	%rdi, nat_from(%rip)
	movl	%esi, %edx
	movq	jb(%rip), %rsi
	addq	$JSIZE, %rsi
	subq	%rdi, %rsi
	jmp	mprotect@PLT
	.local	nat_from
	.comm	nat_from, 8, 8

/* once: is it for this run? */
	.globl	nat_boot
	.type	nat_boot, @function
nat_boot:
	pushq	%rbx
	movl	$2, nat_state(%rip)
	cmpl	$0, dbg_on(%rip)
	jne	9f
	cmpl	$0, prof_on(%rip)
	jne	9f
	leaq	n_nat0(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	1f
	cmpb	$'0', (%rax)
	je	9f
	cmpb	$'w', (%rax)
	sete	nat_why(%rip)
1:	cmpq	$0, jb(%rip)			/* it came with an image */
	jne	3f
	cmpl	$50000, nfns(%rip)
	ja	9f
	call	nat_room
	testl	%eax, %eax
	jne	9f
	movslq	nfns(%rip), %rbx
	movl	$JT, %eax
	leaq	nat_first(%rip), %rcx
	movq	jfast(%rip), %rdx
	leaq	nat_fast1(%rip), %rsi
2:	decq	%rbx
	js	3f
	movq	%rcx, (%rax,%rbx,8)
	movq	%rsi, (%rdx,%rbx,8)
	jmp	2b
3:	movl	$1, nat_state(%rip)
9:	popq	%rbx
	ret
/* the places for code and for the table > eax 0 */
nat_room:
	subq	$8, %rsp
	movl	$JB, %edi
	movl	$JSIZE, %esi
	movl	$1, %edx
	movl	$0x104022, %ecx			/* PRIVATE ANONYMOUS NORESERVE, never over something */
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$JB, %rax
	jne	9f
	movl	$JT, %edi
	movl	$JTSIZE, %esi
	movl	$3, %edx
	movl	$0x104022, %ecx
	movl	$-1, %r8d
	xorl	%r9d, %r9d
	call	mmap@PLT
	cmpq	$JT, %rax
	jne	9f
	movq	%rax, jtab(%rip)
	movslq	nfns(%rip), %rcx
	movl	%ecx, nat_n(%rip)
	leaq	(%rax,%rcx,8), %rax
	movq	%rax, jfast(%rip)
	leaq	(%rax,%rcx,8), %rax
	movq	%rax, jcnt(%rip)
	leaq	7(%rax,%rcx), %rax
	andq	$-8, %rax
	movq	%rax, jsyms(%rip)
	movl	$JB, %eax
	movq	%rax, jb(%rip)
	movq	%rax, jp(%rip)
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
9:	movl	$1, %eax
	addq	$8, %rsp
	ret

/* the code of every function, for an image: rdi where it says how much: 0 bytes of the table  8 of the code (0 none) */
	.globl	nat_all
	.type	nat_all, @function
nat_all:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r13
	movq	$0, (%r13)
	movq	$0, 8(%r13)
	call	nat_boot
	cmpl	$1, nat_state(%rip)
	jne	9f
	movl	$3, %esi
	call	nat_pages
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	3f
	movq	jp(%rip), %r12
	imulq	$96, %rbx, %rdi
	addq	fns(%rip), %rdi
	call	jcompile
	testq	%rax, %rax
	jne	2f
	movq	%r12, jp(%rip)
	leaq	eval_fn_body(%rip), %rax
2:	movq	jtab(%rip), %rcx
	movq	%rax, (%rcx,%rbx,8)
	incl	%ebx
	jmp	1b
3:	movq	jsyms(%rip), %rax
	subq	jtab(%rip), %rax
	movq	%rax, (%r13)
	movq	jp(%rip), %rax
	addq	$15, %rax
	andq	$-16, %rax
	subq	jb(%rip), %rax
	movq	%rax, 8(%r13)
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the code of an image: edi its file, rsi 0 bytes of the table  8 of the code  16 where the table is in the file  24 the code */
	.globl	nat_take
	.type	nat_take, @function
nat_take:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %ebx
	movq	%rsi, %r12
	cmpq	$0, 8(%r12)
	je	9f
	call	nat_room
	testl	%eax, %eax
	jne	8f
	movl	$JB, %edi
	movq	8(%r12), %rsi
	movl	$5, %edx
	movl	$0x12, %ecx
	movl	%ebx, %r8d
	movq	24(%r12), %r9
	call	mmap@PLT
	cmpq	$JB, %rax
	jne	8f
	movl	$JT, %edi
	movq	(%r12), %rsi
	movl	$3, %edx
	movl	$0x12, %ecx
	movl	%ebx, %r8d
	movq	16(%r12), %r9
	call	mmap@PLT
	cmpq	$JT, %rax
	jne	8f
	movq	8(%r12), %rax
	addq	%rax, jp(%rip)
	movq	(%r12), %rax
	addq	jtab(%rip), %rax
	movq	%rax, jsyms(%rip)
	jmp	9f
8:	movl	$2, nat_state(%rip)
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* rdi the place for a function of C, rsi its name > rax its address; kept there when it has one */
	.type	nat_sym, @function
nat_sym:
	pushq	%rbx
	movq	%rdi, %rbx
	xorl	%edi, %edi
	call	ffi_find
	movq	%rax, (%rbx)
	popq	%rbx
	ret
	.globl	nat_go
/* from eval_fn: rdi rsi rdx ecx are its own. Goes to the code, or to eval_fn_body */
	.type	nat_go, @function
nat_go:
	cmpl	$1, nat_state(%rip)
	je	1f
	ja	eval_fn_body
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	subq	$8, %rsp
	call	nat_boot
	addq	$8, %rsp
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	jmp	nat_go
1:	cmpl	$0, dbg_on(%rip)
	jne	eval_fn_body
	movq	%rsi, %rax
	subq	fns(%rip), %rax
	jb	eval_fn_body
	shrq	$5, %rax
	imull	$0xaaaaaaab, %eax, %eax
	cmpl	nat_n(%rip), %eax
	jae	eval_fn_body
	testq	%rdx, %rdx
	jne	2f
	testl	%ecx, %ecx
	jne	eval_fn_body
2:	movq	jtab(%rip), %r11
	jmp	*(%r11,%rax,8)
	.local	nat_n
	.comm	nat_n, 4, 4
	.section .rodata
n_nat0:	.string	"LYN_NAT"			/* 0: no code; why: names what stays with the evaluator */
n_whyt:	.string	"%s.%s stays with the evaluator\n"
	.local	nat_why
	.comm	nat_why, 4, 4
	.text

/* ---- what the code calls --------------------------------------------------------------------------------------------------------------- */

/* a call begins: rsi the function, rdx its arguments, eax variables > r12 r13, ecx env_n as it was; eax 1 when an argument is not
 * of the kind that it says (and nothing was done) */
	.type	nat_enter, @function
nat_enter:
	movl	%eax, %r9d
	movl	32(%rsi), %r8d
	movq	24(%rsi), %rdi
	movq	%rdx, %r10
1:	decl	%r8d
	js	3f
	movl	8(%rdi), %eax
	movl	(%r10), %ecx
	addq	$16, %rdi
	addq	$40, %r10
	cmpl	$1, %eax
	je	2f
	cmpl	$3, %eax
	je	2f
	cmpl	$4, %eax
	jne	1b
	incl	%eax
2:	cmpl	%eax, %ecx
	je	1b
	movl	$1, %eax
	ret
3:	movl	eval_depth(%rip), %edi
	incl	%edi
	movl	%edi, eval_depth(%rip)
	movl	sp_recl(%rip), %eax
	testl	%eax, %eax
	jg	4f
	movl	$1024, %eax
4:	cmpl	%eax, %edi
	jg	nat_deep
	cmpl	$0, sp_qon(%rip)
	je	5f
	cmpl	$0, sp_quota(%rip)
	jle	nat_quota
	decl	sp_quota(%rip)
5:	incl	sp_res(%rip)
	xorl	%eax, %eax
	movq	%rax, chk_mod(%rip)
	movq	%rax, chk_fn(%rip)
	cmpl	$0, env_cap(%rip)
	je	nat_env
6:	movslq	env_n(%rip), %rcx
	leaq	jdummy(%rip), %r13
	cmpl	$4095, %edi
	ja	7f
	movq	(%rsi), %rax
	leaq	run_mod_arr(%rip), %r8
	movq	%rax, (%r8,%rdi,8)
	leaq	run_fn_arr(%rip), %r8
	movq	%rsi, (%r8,%rdi,8)
	leaq	run_env_arr(%rip), %r8
	movl	%ecx, (%r8,%rdi,4)
	leaq	run_loc_arr(%rip), %r8
	leaq	(%r8,%rdi,4), %r13
	leaq	sp_fuelarr(%rip), %r8
	movq	$0, -8(%r8,%rdi,8)
7:	leal	(%rcx,%r9), %eax
	cmpl	env_cap(%rip), %eax
	jge	nat_full
	movl	%eax, env_n(%rip)
	leaq	(%rcx,%rcx,2), %r12
	shlq	$4, %r12
	addq	env(%rip), %r12
	movl	32(%rsi), %r8d
	movq	24(%rsi), %rdi
	movq	%r12, %r10
	subl	%r8d, %r9d
	pxor	%xmm2, %xmm2
	jmp	9f
8:	movups	(%rdx), %xmm0			/* arguments */
	movups	16(%rdx), %xmm1
	movq	32(%rdx), %rax
	movups	%xmm0, 8(%r10)
	movups	%xmm1, 24(%r10)
	movq	%rax, 40(%r10)
	movq	(%rdi), %rax
	movq	%rax, (%r10)
	addq	$40, %rdx
	addq	$16, %rdi
	addq	$48, %r10
9:	decl	%r8d
	jns	8b
	leaq	jdead(%rip), %rax		/* and the rest, without a name yet */
	jmp	11f
10:	movq	%rax, (%r10)
	movups	%xmm2, 8(%r10)
	movups	%xmm2, 24(%r10)
	movq	$0, 40(%r10)
	addq	$48, %r10
11:	decl	%r9d
	jns	10b
	xorl	%eax, %eax
	ret
nat_env:					/* the env stack is made by the first that pushes */
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%r9
	subq	$48+8, %rsp
	movl	env_n(%rip), %eax
	movl	%eax, 48(%rsp)
	leaq	jdead(%rip), %rdi
	call	env_push
	movl	48(%rsp), %eax
	movl	%eax, env_n(%rip)
	addq	$48+8, %rsp
	popq	%r9
	popq	%rdx
	popq	%rsi
	popq	%rdi
	jmp	6b

	.macro	DIE label, text
\label:	leaq	98f(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
	.section .rodata
98:	.string	"\text"
	.text
	.endm
	DIE	nat_ovf, "E513: integer overflow"
	DIE	nat_null, "ffi: null pointer"
	DIE	nat_nolist, "for needs list"
nat_deep: andq	$-16, %rsp
	jmp	nat_e506
nat_quota: andq	$-16, %rsp
	jmp	nat_e505
nat_full: andq	$-16, %rsp
	jmp	nat_e507

/* rax / rcx > rax */
nat_div:
	testq	%rcx, %rcx
	je	nat_div0
	cmpq	$-1, %rcx
	je	1f
	movq	%rax, %rdx
	orq	%rcx, %rdx
	shrq	$32, %rdx
	jne	2f
	divl	%ecx				/* small ones are three times faster */
	ret
2:	cqto
	idivq	%rcx
	ret
1:	negq	%rax
	jo	nat_ovf
	ret
	DIE	nat_div0, "E514: division by zero"

/* rdi a value > rax is it true, as `?` sees it */
nat_truth:
	movl	(%rdi), %ecx
	movq	8(%rdi), %rax
	cmpl	$1, %ecx
	je	1f
	cmpl	$3, %ecx
	je	1f
	xorl	%eax, %eax
	cmpl	$2, %ecx
	jne	1f
	movq	16(%rdi), %rcx
	testq	%rcx, %rcx
	je	1f
	movzbl	(%rcx), %eax
1:	ret

/* rdi rsi two values, edx the sign > eax 1 or 0 */
	.type	nat_cmp, @function
nat_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$48, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
	cmpl	$2, (%rbx)
	jne	1f
	cmpl	$2, (%r12)
	jne	1f
	movq	16(%rbx), %rdi
	movq	16(%r12), %rsi
	call	qcmp
	movslq	%eax, %rax
	xorl	%ecx, %ecx
	jmp	3f
1:	movq	%rsp, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	movl	%r13d, %ecx
	call	surf_cmp
	testl	%eax, %eax
	je	2f
	movl	8(%rsp), %eax
	jmp	9f
2:	xorl	%eax, %eax			/* a text beside something else counts as 0 */
	xorl	%ecx, %ecx
	cmpl	$2, (%rbx)
	je	21f
	movq	8(%rbx), %rax
	cmpl	$2, (%r12)
	je	3f
21:	movq	8(%r12), %rcx
3:	cmpq	%rcx, %rax
	setl	%dl
	setg	%dh
	sete	%al
	movzbl	%dl, %ecx
	movzbl	%dh, %edx
	movzbl	%al, %eax
	cmpl	$'=', %r13d
	je	9f
	xorl	$1, %eax
	cmpl	$'!', %r13d
	je	9f
	movl	%ecx, %eax
	cmpl	$'<', %r13d
	je	9f
	movl	%edx, %eax
	cmpl	$'>', %r13d
	je	9f
	xorl	$1, %eax
	cmpl	$'L', %r13d
	je	9f
	movl	%ecx, %eax
	xorl	$1, %eax
	cmpl	$'G', %r13d
	je	9f
	xorl	%eax, %eax
9:	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi where, rsi rdx two values, ecx the sign */
	.type	nat_bin, @function
nat_bin:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	8(%rsi), %r12
	movq	8(%rdx), %r13
	pushq	%rcx
	subq	$8, %rsp
	call	surf_bin
	addq	$8, %rsp
	popq	%rdx
	testl	%eax, %eax
	jne	9f
	movq	%r12, %rax
	cmpb	$'+', %dl
	je	1f
	cmpb	$'-', %dl
	je	2f
	cmpb	$'*', %dl
	je	3f
	movq	%r13, %rcx
	call	nat_div
	jmp	4f
1:	addq	%r13, %rax
	jo	nat_ovf
	jmp	4f
2:	subq	%r13, %rax
	jo	nat_ovf
	jmp	4f
3:	imulq	%r13, %rax
	jo	nat_ovf
4:	pxor	%xmm0, %xmm0
	movl	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movl	$0, 32(%rbx)
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi where, rsi edx values > a list of them */
	.type	nat_list, @function
nat_list:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movslq	%edx, %r13
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, %rdi
	movq	%rax, 24(%rbx)
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%r13d, 32(%rbx)
	movq	%r12, %rsi
	leaq	(%r13,%r13,4), %rcx
	rep movsq
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a value, rsi the name of the case: is it that text, or that variant? */
nat_case:
	cmpl	$2, (%rdi)
	je	1f
	cmpl	$8, (%rdi)
	jne	2f
	cmpl	$0, 32(%rdi)
	jne	2f
1:	subq	$8, %rsp
	movq	16(%rdi), %rdi
	call	qcmp
	addq	$8, %rsp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	ret
2:	xorl	%eax, %eax
	ret

/* rdi where the last value goes, rsi a statement > eax 1 when it ended the function */
	.type	nat_stmt, @function
nat_stmt:
	subq	$24, %rsp
	movb	$0, (%rsp)
	movq	%rsp, %rcx
	movl	$1, %edx
	call	eval_stmts
	movzbl	(%rsp), %eax
	addq	$24, %rsp
	ret

/* rdi a value, rsi what gave it: it is not of the kind that is written there */
nat_guard:
	andq	$-16, %rsp
	movl	(%rdi), %eax
	leaq	ng_names(%rip), %rcx
	movl	$12, %edx
	cmpl	%edx, %eax
	cmova	%edx, %eax
	leaq	(%rcx,%rax,8), %rdx
	leaq	ng_text(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
ng_text: .string "E312: %s gave %s, and that is not what it says it gives"
ng_names: .ascii "nothing\0Int\0\0\0\0\0Str\0\0\0\0\0Bool\0\0\0\0List\0\0\0\0Float\0\0\0a record\0"
	.skip	64
	.text

/* a kit: rdi where, rsi its row, rdx expressions, ecx how many */
	.type	nat_kit, @function
nat_kit:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r15
	movq	%rsi, %rbx
	movq	%rdx, %r13
	movl	%ecx, %r12d
	movq	(%rsi), %r14
	pushq	%r15
	subq	$8, %rsp
	call	*8(%rbx)
	addq	$8, %rsp
	popq	%r15
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* get: rdi where, rsi a list, rdx which */
nat_get:
	cmpl	$4, (%rsi)
	jne	1f
	movslq	32(%rsi), %rax
	cmpq	%rax, %rdx
	jae	2f
	leaq	(%rdx,%rdx,4), %rax
	shlq	$3, %rax
	addq	24(%rsi), %rax
	movups	(%rax), %xmm0
	movups	16(%rax), %xmm1
	movq	32(%rax), %rcx
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rcx, 32(%rdi)
	ret
1:	pxor	%xmm0, %xmm0
	movl	$1, (%rdi)
	movq	$0, 8(%rdi)
	movups	%xmm0, 16(%rdi)
	movl	$0, 32(%rdi)
	ret
2:	movq	%rdx, %rdi
	movq	%rax, %rsi
	jmp	get_out

/* len of a list, a map or a text; of anything else as the evaluator says it */
nat_len:
	movl	(%rdi), %ecx
	movslq	32(%rdi), %rax
	cmpl	$4, %ecx
	je	1f
	cmpl	$12, %ecx
	je	1f
	cmpl	$2, %ecx
	jne	2f
	movq	16(%rdi), %rdi
	jmp	strlen@PLT
1:	ret
2:	leaq	jn_len(%rip), %rsi
	jmp	3f
nat_strlen:
	leaq	jn_slen(%rip), %rsi
	cmpl	$2, (%rdi)
	jne	3f
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	jne	strlen@PLT
	xorl	%eax, %eax
	ret
3:	subq	$88, %rsp
	movl	$16, 48(%rsp)
	movq	%rdi, 56(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 40(%rsp)
	movq	%rsp, %rdi
	leaq	40(%rsp), %rdx
	movl	$1, %ecx
	call	eval_call
	movq	8(%rsp), %rax
	addq	$88, %rsp
	ret
	.section .rodata
jn_len:	.string	"len"
jn_slen: .string "str_len"
	.text

/* rcx bytes at rax, the first the highest > rax */
nat_be:
	movq	%rax, %rsi
	xorl	%eax, %eax
1:	shlq	$8, %rax
	movzbl	(%rsi), %edx
	orq	%rdx, %rax
	incq	%rsi
	decl	%ecx
	jne	1b
	ret

/* rdi a function, rsi edx values (edx -1: rsi is a list) > rax what it gave */
	.type	nat_ffi, @function
nat_ffi:
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r14
	pushq	%r15
	testq	%rdi, %rdi
	je	nat_null
	movq	%rdi, %r14
	movq	%rsi, %rbx
	movslq	%edx, %r12
	testq	%r12, %r12
	jns	1f
	cmpl	$4, (%rsi)
	jne	.Lnf_need
	movslq	32(%rsi), %r12
	movq	24(%rsi), %rbx
1:	jmp	ffi_go
	.size	nat_ffi, .-nat_ffi
.Lnf_need:
	jmp	ffi_bad
