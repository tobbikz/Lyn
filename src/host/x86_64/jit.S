/* The functions of a program, as machine code made while it runs: no assembler, no linker, no files.
 *
 * A function is made the first time it is called. Its variables live in the env stack, with their names (so that `lyn debug` can show
 * them), and a value is 40 bytes. What is known to be Int, Bool or Float goes through registers; records, variants, closures and kits
 * are calls of what is at the end of this file and of the kits, always with values that are there already.
 *
 * A closure is a function too: its first parameters are the variables that it takes along (jclos). A function that is called with
 * something that is not of the kind it says (values of json) is made once more, without believing in kinds (nat_loose).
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
	.set	SLOTS, 2048
	.globl	jpackable, jpk, nat_grows, nat_pushi, nat_pushf
	.globl	jrange, nat_packed, nat_getout_c
	.globl	jem, jnewl, jhere, jjump, jindex, jcallq, jrel, je4, jt, jslot, juser, jres, jkit, jsign, jadd, jloopv, jwalk, jwrites, juses, jc_int
	.globl	jc_flo, jk_range, jk_else, jp, jb, jline, jlined, jfast, jsp, jfix, jlab, jn, jv, jfn, jpass, jchg, jmul, jno, nat_ovf_c, nat_toint_c, nat_null_c, nat_div0_c, nat_shift_c
	.set	RET, -88
	.set	jdummy, run_loc_arr+16384	/* the line of a call that is deeper than there are lines */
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
jforp:	.skip	4				/* the loop that is made goes over the numbers of a variable as they are */
jwants:	.skip	4				/* the next call of a function may answer with numbers of 8 bytes: who asks takes them (jgives) */
	.globl	nat_state
nat_state: .skip 4				/* 0 not known yet  1 on  2 off */
	.balign	16
	.pushsection .bss.zz,"aw",@nobits
	.globl	jz_from, jz_to			/* the same as oz_from */
	.balign	64
jz_from:
jv:	.skip	32*SLOTS	/* 0 name  8 type  12 1 bound here for sure, 2 seen  16 the statement of a loop variable  24 uses  28 its place, when fast */
	.popsection
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
jlabs:	.skip	4*65536	
	.popsection
	.pushsection .bss.zz,"aw",@nobits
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
	.globl	je8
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
	testl	$OF, %edi
	je	12f
	incq	%r11
	movb	$0x0f, (%r11)
12:	movl	%edi, %eax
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
/* #796: lyn cover marks which way a branch went, from the code */
	.macro	COVER f
	cmpl	$0, cover_on(%rip)
	je	77f
	PTR	%rbx, 0xbf
	CALLS	\f
77:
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

/* rax a name as it was written somewhere > rax the one copy of it that the code uses, so that who looks for a field or a case compares an address and not letters.
 * Nothing else changes, rcx and r11 apart. When there are too many names, one is its own copy: it is found by its letters, as always */
	.type	jsame, @function
jsame:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	movl	$0x811c9dc5, %edx
	movq	%rax, %rdi
1:	movzbl	(%rdi), %ecx
	testl	%ecx, %ecx
	je	2f
	xorl	%ecx, %edx
	imull	$16777619, %edx, %edx
	incq	%rdi
	jmp	1b
2:	movl	%edx, %ecx
	shrl	$16, %ecx
	xorl	%ecx, %edx
3:	andl	$2047, %edx
	leaq	jnmtab(%rip), %r11
	movq	(%r11,%rdx,8), %rsi
	testq	%rsi, %rsi
	je	5f
	xorl	%ecx, %ecx
4:	movzbl	(%rsi,%rcx), %edi
	cmpb	(%rax,%rcx), %dil
	jne	6f
	incq	%rcx
	testl	%edi, %edi
	jne	4b
	movq	%rsi, %rax
	jmp	9f
5:	cmpl	$1536, jnmn(%rip)
	jge	9f
	incl	jnmn(%rip)
	movq	%rax, (%r11,%rdx,8)
	jmp	9f
6:	incl	%edx
	jmp	3b
9:	popq	%rdx
	popq	%rsi
	popq	%rdi
	ret
/* the names of the pattern rdi, and of those in it: each one is changed for its one copy */
	.type	jpnames, @function
jpnames:
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	1f
	cmpl	$15, %eax
	jne	9f
1:	movq	16(%rbx), %rax
	call	jsame
	movq	%rax, 16(%rbx)
	xorl	%r12d, %r12d
2:	cmpl	40(%rbx), %r12d
	jge	9f
	movq	24(%rbx), %rdi
	leaq	(%rdi,%r12,8), %rdi
	incl	%r12d
	cmpl	$14, (%rbx)
	je	3f
	movq	(%rdi), %rdi
	call	jpnames
	jmp	2b
3:	movq	(%rdi), %rax			/* a record has the names of its fields there */
	call	jsame
	movq	%rax, (%rdi)
	jmp	2b
9:	popq	%r12
	popq	%r12
	popq	%rbx
	ret
	.bss
	.balign	8
jnmtab:	.skip	2048*8
jnmn:	.skip	4
	.text
	.macro	PTRN r, code				/* PTR of a name */
	movq	\r, %rax
	call	jsame
	movl	$\code, %edi
	call	jptr
	.endm

/* ---- labels: > eax a new one; edi goes here; a jump to esi, eax its condition (-1 always) ------------------------------- */

jnewl:	movl	jlab(%rip), %eax
	incl	jlab(%rip)
	cmpl	$65535, %eax
	jae	jno
	leaq	jlabs(%rip), %r11
	movl	$-1, (%r11,%rax,4)		/* it is nowhere yet */
	ret
jhere:	cmpl	$0, jone(%rip)			/* from more than one place: no line is sure, unless there is only one */
	jne	1f
	movl	$-1, jlined(%rip)
1:
	leaq	jlabs(%rip), %r11
	movq	jp(%rip), %rax
	subq	jb(%rip), %rax
	movl	%eax, (%r11,%rdi,4)
	ret
	.type	jjump, @function
jjump:
	testl	%esi, %esi			/* back, and near: two bytes. A loop that is short takes less room in the processor */
	je	3f
	leaq	jlabs(%rip), %r11
	movslq	(%r11,%rsi,4), %rcx
	testl	%ecx, %ecx
	js	3f
	movq	jp(%rip), %r11
	addq	jb(%rip), %rcx
	subq	%r11, %rcx
	subq	$2, %rcx
	cmpq	$-128, %rcx
	jl	3f
	movb	%cl, 1(%r11)
	movb	$0xeb, %cl
	testl	%eax, %eax
	js	4f
	leal	0x70(%rax), %ecx
4:	movb	%cl, (%r11)
	addq	$2, jp(%rip)
	ret
3:	testl	%eax, %eax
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

/* rdi a name > eax its variable, -1 when it has none here. That of a loop or a pattern that we are in goes first, the innermost one */
	.type	jslot, @function
jslot:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %r12
	movl	jn(%rip), %ebx
	movl	$-1, %r14d
	movslq	%ebx, %r13
	shlq	$5, %r13
	leaq	jv(%rip), %rax
	addq	%rax, %r13
1:	subq	$32, %r13
	decl	%ebx
	js	3f
	testl	$2, 12(%r13)
	je	1b
	movq	(%r13), %rdi
	cmpq	%rdi, %r12
	je	2f
	movzwl	(%r12), %eax
	cmpw	(%rdi), %ax
	jne	1b
	xorl	%ecx, %ecx
11:	movzbl	(%rdi,%rcx), %eax
	cmpb	(%r12,%rcx), %al
	jne	1b
	incl	%ecx
	testl	%eax, %eax
	jne	11b
2:	cmpq	$0, 16(%r13)
	jne	4f
	testl	%r14d, %r14d
	jns	1b
	movl	%ebx, %r14d
	jmp	1b
3:	movl	%r14d, %ebx
4:	movl	%ebx, %eax
	addq	$8, %rsp
	popq	%r14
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
 * 0 when it is not one (as kit_call does)  24 its row in sp_tab  32 number of the kit  36 strict  40 type */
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
	leaq	n_grad(%rip), %rsi		/* these two have more than one owner: kit_call knows */
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	11f
	leaq	n_jvp(%rip), %rsi
	movq	%r12, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	12f
11:	movq	$0, 24(%rbx)
12:	leaq	n_resource(%rip), %rsi		/* calls are counted from here on */
	movq	%r12, %rdi
	movl	$16, %edx
	call	strncmp@PLT
	testl	%eax, %eax
	jne	13f
	movl	$0, nat_lim(%rip)
13:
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
	cmpl	$K_BIT, %ecx
	jae	42f
	cmpl	$K_STRICT, %ecx
	je	5f
	cmpl	$K_CODE, %ecx
	je	42f
	cmpl	$K_FI, %ecx
	je	42f
	cmpl	$K_IS, %ecx
	je	43f
	cmpl	$K_OK, %ecx
	je	43f
	cmpl	$K_FB, %ecx
	je	43f
	cmpl	$K_FF, %ecx
	je	44f
	cmpl	$K_BYPUT, %ecx
	je	5f
	cmpl	$K_BOX, %ecx
	jae	5f
	cmpl	$K_BYAT, %ecx
	jae	42f
	cmpl	$K_SLICE, %ecx
	jae	5f
42:	movl	$1, %eax
	jmp	5f
43:	movl	$3, %eax
	jmp	5f
44:	movl	$4, %eax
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
	.pushsection .bss.zz,"aw",@nobits
	.balign	16
jnames:	.skip	49152	
	.popsection

/* is the expression rdi ffi_str(an Int)? > eax 1 */
	.type	jmemq, @function
jmemq:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpl	$3, (%rdi)
	jne	8f
	cmpl	$1, 40(%rdi)
	jne	8f
	movq	24(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	jns	8f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	8f
	movq	24(%rbx), %rdi
	call	jrow
	testq	%rax, %rax
	je	8f
	leaq	h_ffi_str(%rip), %rcx
	cmpq	%rcx, 8(%rax)
	jne	8f
	movq	32(%rbx), %rdi
	movq	(%rdi), %rdi
	call	jt
	cmpl	$1, %eax
	jne	8f
	popq	%rbx
	ret
8:	xorl	%eax, %eax
	popq	%rbx
	ret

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
	.set	K_SLICE, 12				/* from here on: texts and maps (words.S) */
	.set	K_CAT, 13
	.set	K_CODE, 14
	.set	K_MSET, 15
	.set	K_MOR, 16
	.set	K_MGET, 17
	.set	K_SINT, 18
	.set	K_CHR, 19
	.set	K_MAT, 20
	.set	K_MDEL, 21
	.set	K_VGET, 22				/* values.S */
	.set	K_VPUT, 23
	.set	K_IS, 24				/* and those of recs.S, that no program can name */
	.set	K_OK, 25
	.set	K_FI, 26
	.set	K_FB, 27
	.set	K_FF, 28
	.set	K_COL, 29
	.set	K_ROW, 30
	.set	K_ROWS, 31
	.set	K_BYAT, 32				/* bytes.S */
	.set	K_BYBIG, 33
	.set	K_BYLIT, 34
	.set	K_BYPUT, 35
	.set	K_BOXAT, 36				/* box.S: those that give an Int, */
	.set	K_BOXGET, 37
	.set	K_BOXLEN, 38
	.set	K_BOX, 39				/* and the others, in the order of jboxes: from here on */
	.set	K_BIT, 0x80				/* bits and what is left of a division: from here on, by which one: 0 or 1 xor 2 and 3 shl 4 shr 5 shr0 6 mod 7 not */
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
	JK	K_SLICE, str_slice
	JK	K_CAT, str_concat
	JK	K_CODE, str_packed
	JK	K_MSET, map_set
	JK	K_MOR, map_or
	JK	K_MGET, map_get
	JK	K_MAT, map_at
	JK	K_MDEL, map_del
	JK	K_BYAT, byte_at
	JK	K_BYBIG, big_at
	JK	K_BYLIT, little_at
	JK	K_BYPUT, byte_put
	JK	K_BOX+0, box
	JK	K_BOX+1, box_get
	JK	K_BOX+2, box_set
	JK	K_BOX+3, box_at
	JK	K_BOX+4, box_put
	JK	K_BOX+5, box_push
	JK	K_BOXAT, box//at
	JK	K_BOXGET, box//get
	JK	K_BOXLEN, box_len
	JK	K_BOX+6, box_find
	JK	K_BOX+7, box_or
	JK	K_VGET, v//get
	JK	K_VPUT, v//put
	JK	K_STRICT, str_contains
	JK	K_SINT, str_int
	JK	K_CHR, str_chr
	JK	K_STRICT, print
	JK	K_STRICTI, abs
	JK	K_STRICT, json_parse
	JK	K_STRICTI, now_ms
	JK	K_BIT+0, bit_or
	JK	K_BIT+1, bit_xor
	JK	K_BIT+2, bit_and
	JK	K_BIT+3, shl
	JK	K_BIT+4, shr
	JK	K_BIT+5, shr0
	JK	K_BIT+6, mod
	JK	K_BIT+7, bit_not
	.macro	JKR n, name
10:	.byte	\n, 1
	.ascii	"\name"
	.skip	14-(.-10b), 0
	.endm
	JKR	K_IS, is
	JKR	K_OK, ok
	JKR	K_FI, int
	JKR	K_FB, bool
	JKR	K_FF, float
	JKR	K_COL, col
	JKR	K_ROW, row
	JKR	K_ROWS, rows
	JK	0, ""
	.text

/* rdi a call of a kit > eax 1 when it is strict, edx its type (1 3 4, 6 not known) */
	.type	jkind, @function
jkind:
	pushq	%rdi
	movq	24(%rdi), %rdi
	pushq	%rdi
	call	jslot
	popq	%rdi
	testl	%eax, %eax
	popq	%rax				/* the call */
	jns	1f
	pushq	%rax
	call	jres
	popq	%rcx
	movl	36(%r11), %eax
	movl	40(%r11), %edx
	cmpl	$K_AT, 32(%r11)			/* get, in a loop of opt.S: what its lists have */
	jne	2f
	cmpl	$0, opt_elem(%rip)
	je	2f
	pushq	%rax
	movq	32(%rcx), %rdi
	movq	(%rdi), %rdi
	call	opt_listk
	movl	%eax, %edx
	popq	%rax
2:	ret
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
	cmpl	$0, jgeneric(%rip)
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

/* Lists of numbers that are made here (range, and push to itself) keep 8 bytes for each and not 40: the value of the variable has the
 * kind PKI or PKF, 24 where they are, 32 how many, 8 for how many there is room. Only a variable ever has that kind, one of those in jpk:
 * who wants it as a value finds a list like any other (junpack), and from then on it is one. */
	.set	PKI, 44
	.set	NUMISH, 1<<1|1<<3		/* what counts as a number where one is wanted: I and B. Not None, that is null, nor another option */
	.set	NOTHING, 1<<0|1<<8		/* what is nothing, or an option */
	.set	ISF, 1<<5|1<<11|1<<13		/* and what an F is: it, and one with its derivative */
	.set	INSIDE, 1<<4|1<<6|1<<7|1<<8|1<<9|1<<10|1<<12	/* what has something inside, and functions */
	.set	NQ_DEEP, 20000
	.set	PKF, 45
	.set	PKT, 47				/* a text and a map that only this variable has (words.S) */
	.set	PKM, 48
	.set	PKR, 49				/* and a list of records (recs.S) */
	.set	PKV, 50				/* and a list of anything, that list_set changes where it is: 24 the values, 32 how many, 8 for how many there is room, 16 1. Its
						 * values are never those of a list that somebody else had: they are copied when it becomes this, and when it is a list like
						 * any other again (nat_unpack) nobody writes there any more. With jlent in 16 it is of who calls */
	.set	PKS, 46				/* whole numbers of 4 bytes: what a long range gives. Who wants 8 asks nat_wide */
/* rdi an expression, esi the variable that gets it > eax 1 range(a,b)  2 push(itself,x)  3 str_concat(itself,x), or
 * with another one in the place of itself  4 map_set(itself,k,v)  7 list_set(itself,i,v)  0 another thing */
jpackable:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	cmpl	$3, (%rbx)
	jne	8f
	cmpl	$0, dbg_on(%rip)
	jne	8f
	cmpl	$0, opt_off(%rip)
	jne	8f
	cmpl	$3, 40(%rbx)
	jne	11f
	movq	24(%rbx), %rdi
	leaq	k_col(%rip), %rsi		/* 5: a field of all of the records of a list (recs.S) */
	call	qcmp
	movl	%eax, %edx
	movl	$5, %eax
	testl	%edx, %edx
	je	9f
	movq	24(%rbx), %rdi
	leaq	n_listset(%rip), %rsi
	call	qcmp
	movl	$7, %edx
	testl	%eax, %eax
	leaq	n_listset(%rip), %rsi
	je	12f
	leaq	n_mapset(%rip), %rsi
	movl	$4, %edx
	jmp	12f
11:	cmpl	$2, 40(%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	leaq	k_rows(%rip), %rsi		/* 6: what some lists have, as records (recs.S) */
	call	qcmp
	movl	%eax, %edx
	movl	$6, %eax
	testl	%edx, %edx
	je	9f
	movq	24(%rbx), %rdi
	leaq	n_concat(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	13f
	call	jpkkit
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$3, (%rdi)
	jne	2f
	movl	%r12d, %esi			/* s = str_concat(str_concat(s,a),b) */
	call	jpackable
	cmpl	$3, %eax
	je	9f
	jmp	8f
2:	movl	$3, %edx
	jmp	14f
12:	pushq	%rdx
	pushq	%rdx
	movq	24(%rbx), %rdi
	call	qcmp
	popq	%rdx
	popq	%rdx
	testl	%eax, %eax
	jne	8f
	pushq	%rdx
	pushq	%rdx
	call	jpkkit
	popq	%rdx
	popq	%rdx
	jne	8f
14:	movq	32(%rbx), %rax			/* the first one: is it itself? */
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	8f
	pushq	%rdx
	pushq	%rdx
	movq	16(%rdi), %rdi
	call	jslot
	popq	%rdx
	popq	%rdx
	cmpl	%eax, %r12d
	jne	8f
	movl	%edx, %eax
	jmp	9f
13:
	movq	24(%rbx), %rdi
	leaq	jk_range(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	1f
	call	jpkkit
	jne	8f
	movl	$1, %eax
	jmp	9f
1:	movq	24(%rbx), %rdi
	leaq	n_push(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	call	jpkkit
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	8f
	movq	16(%rdi), %rdi
	call	jslot
	cmpl	%eax, %r12d
	jne	8f
	movl	$2, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
jpkkit:						/* ZF: the call rbx is of a kit */
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	1f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	ret
1:	orl	$1, %eax
	ret
/* the variable eax is a list like any other, if it was not. Its registers are kept */
junpack:
	leaq	jpk(%rip), %r11
	movslq	%eax, %rcx
	cmpb	$0, (%r11,%rcx)
	je	9f
	pushq	%rax
	SLOT
	JM	0x83, 7
	EM	PKI
	call	jnewl
	pushq	%rax
	movl	%eax, %esi
	movl	$2, %eax
	call	jjump
	movl	8(%rsp), %eax
	SLOT
	JM	0x8d, 7, W
	CALLS	nat_unpack
	popq	%rdi
	call	jhere
	popq	%rax
9:	ret
	.pushsection .bss.zz,"aw",@nobits
jpk:	.skip	SLOTS
	.balign	8
jz_to:
	.popsection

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
	cmpl	$0, opt_on(%rip)
	jne	1f
	movq	16(%rbx), %rdi
	movl	%eax, %esi
	call	jpackable
	testl	%eax, %eax
	jne	11f
	movq	16(%rbx), %rdi
	call	jasks
	testl	%eax, %eax
	jne	11f
	movq	16(%rbx), %rdi			/* a text that goes on growing: of who gets it */
	cmpl	$3, (%rdi)
	jne	12f
	call	jgbase
	testl	%eax, %eax
	js	12f
	movl	$1, %eax
	jmp	11f
12:	movq	16(%rbx), %rdi			/* another variable that may: both have the same numbers (nat_share) */
	call	jpkname
	js	1f
	movl	$1, %eax
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	jne	1f
	incl	jchg(%rip)
11:	leaq	jpk(%rip), %rcx
	orb	%al, (%rcx,%r13)
1:
	movq	16(%rbx), %rdi
	call	jt
	movl	%eax, %r14d
	movl	%r13d, %eax
	SLOT
	movl	8(%r11), %eax
	cmpl	$8, %eax			/* a list, in a loop of opt.S */
	je	.Ljw_n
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
	movq	(%rax,%r13,8), %r14		/* what it binds is seen in its arm only */
	cmpl	$0, jpass(%rip)
	jne	3f
	movq	%r14, %rdi
	movl	$1, %esi
	call	jpat
3:	movq	%r14, %rdi
	movl	$2, %esi
	call	jpat
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jwalk
	movq	%r14, %rdi
	movl	$3, %esi
	call	jpat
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
	cmpl	$0, opt_elem(%rip)		/* opt.S knows */
	jne	4f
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

/* ---- expressions ---------------------------------------------------------------------------------------------------------- */

/* is the variable eax bound? When that is not sure: what is made looks, and asks by its name when it is not. rdi the expression,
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
	cmpl	$0, nat_checks(%rip)
	je	1f
	call	jperhaps
1:	movq	%rdi, %rbx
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
	PTR	16(%rbx), 0xbe
	leaq	nat_unbound(%rip), %rdi
	leaq	nat_name(%rip), %rax
	cmpl	$-1, jplain(%rip)		/* a closure may name itself: it is a variable of who calls it */
	cmove	%rax, %rdi
	call	jcallq
	movl	%r13d, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* `lyn --check`: the expression rdi asks for a variable that is not bound here for sure. When nothing before it binds it, that is what the program would
 * say when it got there (E311). When something does, in a block that may not be gone into, it may be right, and it is a warning. Nothing is lost */
	.type	jperhaps, @function
jperhaps:
	cmpl	$1, jplain(%rip)		/* a closure is run later than where it is written */
	jne	9f
	cmpl	$0, jpure(%rip)
	jne	9f
	pushq	%rax
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	pushq	%r11
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	movq	16(%rdi), %rdi
	pushq	%rdi
	pushq	%rdi
	call	jslot
	popq	%rdi
	popq	%rdi
	leaq	jmade(%rip), %rcx
	cltq
	cmpb	$0, (%rcx,%rax)
	je	jnobody				/* it does not come back */
	testb	$2, (%rcx,%rax)			/* once for each variable of a function */
	jne	8f
	orb	$2, (%rcx,%rax)
	movl	jline(%rip), %eax
	movl	%eax, chk_loc(%rip)
	movq	jfn(%rip), %rax
	movq	%rax, chk_fn(%rip)
	movq	(%rax), %rcx
	movq	8(%rax), %r8
	movq	%rdi, %rdx
	movq	stderr(%rip), %rdi
	leaq	n_perhaps(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	call	dbg_die_ctx
	movl	$10, %edi
	movq	stderr(%rip), %rsi
	call	fputc@PLT
	movq	$0, chk_fn(%rip)
8:	movq	%rbp, %rsp
	popq	%rbp
	popq	%r11
	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rcx
	popq	%rax
9:	ret
/* the variables that the statements rdi, esi of them, bind: something before what comes next binds them */
jmarks:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
8:	subq	$-128, %rbx
	jmp	1b
2:	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	8b
	leaq	jmade(%rip), %rcx
	cltq
	orb	$1, (%rcx,%rax)
	jmp	8b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jmarks
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	jmarks
	jmp	8b
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jmarks
	jmp	8b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jmarks
	jmp	61b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.section .rodata
n_perhaps: .string "lyn: warning: `%s` may have no value here: only a block before it gives it one (in fn %s.%s)"
	.text
	.local	jmade
	.comm	jmade, SLOTS, 16		/* for each variable: 1 something before binds it  2 it was said (only --check asks) */

/* a value of the kind edi (tag) and with rax of what is made, at the place rsi */
	.type	jstore, @function
jstore:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	movl	%edi, %r12d
	JM	0xc7, 0, W
	movl	%r12d, %eax
	call	je4
	leaq	8(%rbx), %rsi
	JM	0x89, 0, W
	EM	0x0f,0x57,0xc9			/* xorps xmm1 */
	leaq	16(%rbx), %rsi
	JM	0x11, 1, OF
	leaq	32(%rbx), %rsi
	JM	0xc7, 0, W
	xorl	%eax, %eax
	call	je4
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* 40 bytes from rdi to rsi. By eights where the value was written by eights: the processor makes a wider read wait for them */
	.type	jcopy, @function
jcopy:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rbx, %rsi
	JM	0x8b, 0, W
	movq	%r12, %rsi
	JM	0x89, 0, W
	leaq	8(%rbx), %rsi
	JM	0x8b, 0, W
	leaq	8(%r12), %rsi
	JM	0x89, 0, W
	leaq	16(%rbx), %rsi
	JM	0x10, 1, OF
	leaq	16(%r12), %rsi
	JM	0x11, 1, OF
	leaq	32(%rbx), %rsi
	JM	0x8b, 0, W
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
	jne	.Lji_gen
	movq	%rbx, %rdi
	call	opt_conv
	cmpl	$2, %eax
	jne	.Lji_call
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jf
	EM	0xf2,0x48,0x0f,0x2c,0xc0	/* cvttsd2si rax,xmm0 */
	/* NaN or out of range gives -2^63: cmp rax,1; jno +24; movq rcx,xmm0; mov rdx,-2^63 as F; cmp rcx,rdx; jne E513 */
	EM	0x48,0x83,0xf8,0x01,0x71,24,0x66,0x48,0x0f,0x7e,0xc1,0x48,0xba
	EM	0,0,0,0,0,0,0xe0,0xc3,0x48,0x39,0xd1,0x0f,0x85
	leaq	nat_toint_c(%rip), %rdi
	call	jrel
	jmp	.Lji_out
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
	movl	%eax, %edi			/* not bound here: what its name gives goes to the same end */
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
	movzbl	64(%rbx), %ecx
	xorl	%eax, %eax
	cmpb	$'+', %cl
	je	6f
	incl	%eax
	cmpb	$'-', %cl
	je	6f
	incl	%eax
	cmpb	$'*', %cl
	je	6f
	movq	56(%rbx), %rdi
	cmpl	$0, (%rdi)
	jne	7f
	movq	8(%rdi), %rax
	cmpq	$1, %rax
	jl	7f
	cmpq	$0x40000000, %rax
	jg	7f
	movq	48(%rbx), %rdi			/* by a number of the program: 0 and 0-1 need no question */
	call	ji
	movq	56(%rbx), %rdi
	movq	8(%rdi), %rax
	leaq	-1(%rax), %rcx
	testq	%rax, %rcx
	jne	61f
	testq	%rcx, %rcx
	je	.Lji_out
	EM	0x48,0x8d,0x88			/* a power of 2: lea rcx,[rax+n-1]; test rax,rax; cmovs rax,rcx; sar rax,k */
	movl	%ecx, %eax
	call	je4
	EM	0x48,0x85,0xc0,0x48,0x0f,0x48,0xc1,0x48,0xc1,0xf8
	movq	56(%rbx), %rdi
	bsfl	8(%rdi), %eax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	jmp	.Lji_out
61:	EM	0xb9
	call	je4
	/* small ones are three times faster: mov rdx,rax; shr rdx,32; jne 1f; div ecx; jmp 2f; 1: cqo; idiv rcx; 2: */
	EM	0x48,0x89,0xc2,0x48,0xc1,0xea,32,0x75,4,0xf7,0xf1,0xeb,5,0x48,0x99,0x48,0xf7,0xf9
	jmp	.Lji_out
7:	call	jtwo
	CALLS	nat_div_c
	jmp	.Lji_out
6:	call	jop
	EM	0x0f,0x80
	leaq	nat_ovf_c(%rip), %rdi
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

/* rbx is left op right, both numbers; eax: 0 +  1 -  2 *  3 compare. Left goes to rax, and the operation is done with what right is */
	.type	jop, @function
jop:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movl	%eax, %r12d
	movq	56(%rbx), %r13
	cmpl	$0, (%r13)
	jne	5f
	movq	8(%r13), %rax
	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	jne	8f
	cmpl	$3, %r12d			/* a variable against a number of the program: where it is */
	jne	1f
	movq	48(%rbx), %rdi
	cmpl	$2, (%rdi)
	jne	1f
	call	jeasy
	testl	%eax, %eax
	je	1f
	movq	48(%rbx), %rdi
	movq	16(%rdi), %rdi
	call	jslot
	call	jpay
	movq	8(%r13), %rax
	movsbq	%al, %rcx
	cmpq	%rcx, %rax
	jne	11f
	JM	0x83, 7, W
	movq	8(%r13), %rax
	jmp	4f
11:	JM	0x81, 7, W
	movq	8(%r13), %rax
	call	je4
	jmp	9f
1:	movq	48(%rbx), %rdi
	call	ji
	movq	8(%r13), %rax
	movsbq	%al, %rcx
	cmpq	%rcx, %rax
	jne	2f
	leaq	jop_b(%rip), %rcx
	movl	(%rcx,%r12,4), %eax
	call	je4
	decq	jp(%rip)
	movq	8(%r13), %rax
4:	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	jmp	9f
2:	leaq	jop_l(%rip), %rcx
	movl	(%rcx,%r12,4), %eax
	call	je4
	decq	jp(%rip)
	movq	8(%r13), %rax
	call	je4
	jmp	9f
5:	cmpl	$2, (%r13)			/* a variable: from where it is */
	jne	8f
	movq	%r13, %rdi
	call	jeasy
	testl	%eax, %eax
	je	8f
	movq	48(%rbx), %rdi
	call	ji
	movq	16(%r13), %rdi
	call	jslot
	call	jpay
	leaq	jop_m(%rip), %rcx
	movl	(%rcx,%r12,4), %edi
	call	jmem
	jmp	9f
8:	cmpl	$2, %r12d			/* + and *: the right side with the left one, from the frame */
	je	81f
	testl	%r12d, %r12d
	jne	82f
81:	movq	%r13, %rdi
	call	jeasy
	testl	%eax, %eax
	jne	82f
	movl	$8, %edi
	call	jnew
	movq	%rax, %r13
	movq	48(%rbx), %rdi
	call	ji
	movq	%r13, %rsi
	JM	0x89, 0, W
	movq	56(%rbx), %rdi
	call	ji
	movq	%r13, %rsi
	leaq	jop_m(%rip), %rcx
	movl	(%rcx,%r12,4), %edi
	call	jmem
	jmp	9f
82:	call	jtwo
	leaq	jop_r(%rip), %rcx
	movl	(%rcx,%r12,4), %eax
	call	je4
	cmpl	$2, %r12d
	je	9f
	decq	jp(%rip)
9:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret
	.section .rodata
	.balign	4
jop_b:	.long	0xc08348, 0xe88348, 0xc06b48, 0xf88348	/* op rax, 8 bits */
jop_l:	.long	0xc08148, 0xe88148, 0xc06948, 0xf88148	/* 32 bits */
jop_m:	.long	W|0x03, W|0x2b, W|OF|0xaf, W|0x3b
jop_r:	.long	0xc80148, 0xc82948, 0xc1af0f48, 0xc83948
	.text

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
	call	opt_conv
	cmpl	$1, %eax
	jne	11f
	movq	32(%rbx), %rax			/* a whole number is one also as it is */
	movq	(%rax), %rbx
	jmp	.Ljf_int
11:	movq	%rbx, %rdi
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
/* is the expression rdi to_float of a whole number (eax 1), or to_int of a Float (2)? > eax */
	.globl	opt_conv
opt_conv:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%r12d, %r12d
	cmpl	$3, (%rbx)
	jne	8f
	cmpl	$1, 40(%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	cmpl	$0x695f6f74, (%rdi)		/* to_i */
	jne	1f
	cmpw	$0x746e, 4(%rdi)
	jne	8f
	cmpb	$0, 6(%rdi)
	jne	8f
	movl	$2, %r12d
	jmp	2f
1:	cmpl	$0x665f6f74, (%rdi)		/* to_f */
	jne	8f
	cmpl	$0x74616f6c, 4(%rdi)		/* loat */
	jne	8f
	cmpb	$0, 8(%rdi)
	jne	8f
	movl	$1, %r12d
2:	call	jslot
	testl	%eax, %eax
	jns	8f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jt
	cmpl	$1, %r12d
	je	3f
	cmpl	$4, %eax
	jne	8f
	movl	%r12d, %eax
	jmp	9f
3:	cmpl	$1, %eax
	jne	8f
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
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
	cmpl	$3, 40(%rbx)
	jne	11f
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	.Ljm_ok
	jne	8f
	movl	$16, %edi			/* three: the first two wait in memory */
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jf
	movq	(%rsp), %rsi
	JM	0x11, 0, 0xf2000000|OF
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jf
	movq	(%rsp), %rsi
	addq	$8, %rsi
	JM	0x11, 0, 0xf2000000|OF
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	jf
	EM	0x0f,0x28,0xd0			/* movaps xmm2,xmm0 */
	movq	(%rsp), %rsi
	addq	$8, %rsi
	JM	0x10, 1, 0xf2000000|OF
	popq	%rsi
	popq	%rsi
	JM	0x10, 0, 0xf2000000|OF
	jmp	2f
11:	movl	$8, %edi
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
	movl	$3, %eax
	call	jop
	leaq	jc_int(%rip), %rsi
	jmp	.Ljn_cc
7:	cmpl	$3, %r14d			/* a Float with a Bool: as the evaluator has it */
	je	.Ljn_any
	jmp	9f
8:	cmpl	$3, %eax
	je	.Ljn_any
9:	call	jftwo				/* in xmm0 and xmm1. With what is no number (NaN) every one is false but != : a < b is asked as b > a, */
	movzbl	64(%rbx), %eax			/* whose flags say no then, and also when it is turned round */
	movl	$7, %ecx
	cmpl	$'<', %eax
	je	91f
	movl	$3, %ecx
	cmpl	$'L', %eax
	jne	92f
91:	pushq	%rcx
	EM	0x66,0x0f,0x2e,0xc8		/* ucomisd xmm1,xmm0 */
	popq	%rax
	jmp	.Ljn_go
92:	EM	0x66,0x0f,0x2e,0xc1
	cmpl	$'=', %eax
	je	93f
	cmpl	$'!', %eax
	jne	94f
93:	EM	0x0f,0x95,0xc0,0x0f,0x9a,0xc4,0x08,0xe0	/* setne al; setp ah; or al,ah: 0 is only the same number */
94:	leaq	jc_flo(%rip), %rsi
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
	call	jints
	leaq	48(%r14), %rsi
	JM	0x3b, 0, W
	movzbl	64(%rbx), %eax
	leaq	jc_int(%rip), %rsi
1:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	jno
	addq	$2, %rsi
	cmpl	%ecx, %eax
	jne	1b
	movzbl	-1(%rsi), %ecx
	EM	0x0f
	movq	jp(%rip), %r11
	orl	$0x90, %ecx			/* setcc al; movzbl al, eax */
	movb	%cl, (%r11)
	incq	jp(%rip)
	EM	0xc0,0x0f,0xb6,0xc0
	call	jnewl
	pushq	%rax
	pushq	jbin_l(%rip)
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	popq	%rdi
	call	jhere
	movq	%r14, %rsi
	JM	0x8d, 7, W
	leaq	40(%r14), %rsi
	JM	0x8d, 6, W
	EM	0xba
	movzbl	64(%rbx), %eax
	movl	$'N', %ecx			/* `not` */
	cmpb	$0, 65(%rbx)
	cmovnel	%ecx, %eax
	call	je4
	CALLS	nat_cmp
	popq	%rdi
	call	jhere
	EM	0x85,0xc0
	movl	$5, %eax
	jmp	.Ljn_go
	.section .rodata
jc_int:	.byte	'=',4,'!',5,'<',12,'>',15,'L',14,'G',13,0
jc_flo:	.byte	'=',4,'!',5,'<',2,'>',7,'L',6,'G',3,0	/* opt.S turns 2 and 6 round (ocond) */
jdead:	.string	""
jk_range: .string "range"
	.text

/* two values at r14: when both are Int the first is in rax, else the program goes on at jbin_l */
	.type	jints, @function
jints:
	call	jnewl
	movl	%eax, jbin_l(%rip)
	movq	%r14, %rsi
	JM	0x83, 7
	EM	1
	movl	jbin_l(%rip), %esi
	movl	$5, %eax
	call	jjump
	leaq	40(%r14), %rsi
	JM	0x83, 7
	EM	1
	movl	jbin_l(%rip), %esi
	movl	$5, %eax
	call	jjump
	leaq	8(%r14), %rsi
	JM	0x8b, 0, W
	ret
	.local	jbin_l
	.comm	jbin_l, 8, 8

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
	je	.Ljv_call0
	cmpl	$4, %eax
	je	.Ljv_bin
	cmpl	$10, %eax
	je	.Ljv_rec
	cmpl	$11, %eax
	je	.Ljv_field
	cmpl	$12, %eax
	je	.Ljv_clos
	cmpl	$13, %eax
	je	.Ljv_apply
	cmpl	$15, %eax
	je	.Ljv_try
	jmp	jno
.Ljv_name:					/* not a variable of ours: Name or a function */
	movq	16(%rbx), %rdi
	call	surf_is_ctor
	movl	$8, %r13d
	movq	16(%rbx), %rcx
	testl	%eax, %eax
	jne	.Ljv_tag
	movq	16(%rbx), %rdi
	call	find_fn
	movl	$10, %r13d
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi			/* with its module: who calls it may have another one with that name */
	call	jfull
	movq	%rax, %rcx
	jmp	.Ljv_tag
1:	movq	16(%rbx), %rdi
	call	jnobody
	jmp	.Ljv_out
.Ljv_call0:
	leaq	n_asf(%rip), %rax
	cmpq	%rax, 24(%rbx)
	jne	.Ljv_call
	movq	32(%rbx), %rax			/* what may be an I where an F was declared: rk_later_f of fe_surface.S put it */
	movq	(%rax), %rdi
	movq	%r12, %rsi
	call	jval
	movq	%r12, %rsi
	JM	0x83, 7
	EM	5				/* cmp dword [it], 5: a Float, nearly always */
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	movq	%r12, %rsi
	JM	0x8d, 7, W
	EM	0xbe
	movl	8(%rbx), %eax
	call	je4
	CALLS	nat_asf
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljv_out
.Ljv_rec:					/* T{a: 1, b: 2} */
	call	jfields
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	16(%rbx), 0xbe
	movq	%r14, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	%r13d, %eax
	call	je4
	CALLS	nat_rec
	jmp	.Ljv_out
/* the fields of the record rbx, with their names > r14 where, r13 how many */
jfields:
	movslq	40(%rbx), %r13
	leaq	(%r13,%r13,2), %rdi
	shll	$4, %edi
	call	jnew
	movq	%rax, %r14
	pushq	%r15
	pushq	%r15
	xorl	%r15d, %r15d
1:	cmpq	%r13, %r15
	jge	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	leaq	(%r15,%r15,2), %rsi
	shlq	$4, %rsi
	leaq	8(%r14,%rsi), %rsi
	call	jval
	movq	24(%rbx), %rax
	movq	(%rax,%r15,8), %rcx
	PTRN	%rcx, 0xb8
	leaq	(%r15,%r15,2), %rsi
	shlq	$4, %rsi
	addq	%r14, %rsi
	JM	0x89, 0, W
	incq	%r15
	jmp	1b
2:	popq	%r15
	popq	%r15
	ret
.Ljv_field:					/* e.name */
	movq	48(%rbx), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTRN	16(%rbx), 0xba
	CALLS	nat_field
	jmp	.Ljv_out
.Ljv_clos:					/* |x| ... */
	movq	%rbx, %rdi
	call	jclos
	movq	%rax, %r14
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	%r14, 0xbe
	EM	0x4c,0x89,0xe2			/* mov rdx,r12 */
	CALLS	nat_clos
	jmp	.Ljv_out
.Ljv_apply:					/* e(a, b) */
	movq	48(%rbx), %rax
	cmpl	$2, (%rax)
	jne	1f
	movl	$88, %edi			/* a name: a call like the others */
	call	jalloc
	movq	%rax, %rdi
	movl	$3, (%rdi)
	movq	48(%rbx), %rax
	movq	16(%rax), %rax
	movq	%rax, 24(%rdi)
	movq	32(%rbx), %rax
	movq	%rax, 32(%rdi)
	movl	40(%rbx), %eax
	movl	%eax, 40(%rdi)
	movq	%r12, %rsi
	call	jcall
	jmp	.Ljv_out
1:	movl	$40, %edi
	call	jnew
	movq	%rax, %r13
	movq	48(%rbx), %rdi
	movq	%rax, %rsi
	call	jval
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jmany
	movq	%rax, %rsi
	JM	0x8d, 2, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r13, %rsi
	JM	0x8d, 6, W
	EM	0xb9
	movl	40(%rbx), %eax
	call	je4
	CALLS	nat_callv
	jmp	.Ljv_out
.Ljv_try:					/* e?  Err and None are the answer of the function, at once */
	movq	48(%rbx), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	cmpq	$0, 56(%rbx)
	jne	1f
	CALLS	surf_try
	EM	0x85,0xc0
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	movq	%r12, %rdi
	movq	$RET, %rsi
	call	jcopy
	xorl	%esi, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljv_out
1:	CALLS	surf_or				/* or_else(x,other): other is only worked out when there is nothing in x */
	EM	0x85,0xc0
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	movq	56(%rbx), %rdi
	movq	%r12, %rsi
	call	jval
	movl	%r13d, %edi
	call	jhere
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
	movl	$2, %r13d
	movq	16(%rbx), %rcx
.Ljv_tag:					/* of the kind r13d, with the text rcx */
	PTR	%rcx, 0xb8
	EM	0x0f,0x57,0xc9
	movq	%r12, %rsi
	JM	0x11, 1, OF
	leaq	24(%r12), %rsi
	JM	0x11, 1, OF
	movq	%r12, %rsi
	JM	0xc7, 0, W
	movl	%r13d, %eax
	call	je4
	leaq	16(%r12), %rsi
	JM	0x89, 0, W
	jmp	.Ljv_out
.Ljv_var:
	movq	16(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Ljv_name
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
	call	junpack
	movl	%r13d, %eax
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
	movq	56(%rbx), %rdi			/* and a number of the program: only the long way needs it as a value */
	cmpl	$0, (%rdi)
	jne	5f
	movslq	8(%rdi), %rax
	cmpq	8(%rdi), %rax
	jne	5f
	movzbl	64(%rbx), %eax
	cmpl	$'+', %eax
	je	4f
	cmpl	$'-', %eax
	jne	5f
4:	call	jnewl
	movl	%eax, jbin_l(%rip)
	movq	%r14, %rsi
	JM	0x83, 7
	EM	1
	movl	jbin_l(%rip), %esi
	movl	$5, %eax
	call	jjump
	leaq	8(%r14), %rsi
	JM	0x8b, 0, W
	EM	0x48
	movl	$0x05, %eax			/* add rax,it  or sub */
	cmpb	$'+', 64(%rbx)
	je	41f
	movl	$0x2d, %eax
41:	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	movq	56(%rbx), %rdi
	movl	8(%rdi), %eax
	call	je4
	movl	jbin_l(%rip), %esi
	xorl	%eax, %eax
	call	jjump
	movl	$1, %edi
	movq	%r12, %rsi
	call	jstore
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	jbin_l(%rip), %edi
	call	jhere
	movq	56(%rbx), %rdi
	leaq	40(%r14), %rsi
	call	jval
	call	.Ljv_bincall
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljv_out
5:	movq	56(%rbx), %rdi
	leaq	40(%r14), %rsi
	call	jval
	movzbl	64(%rbx), %eax
	cmpl	$'+', %eax
	je	1f
	cmpl	$'-', %eax
	je	1f
	cmpl	$'*', %eax
	jne	.Ljv_binc
1:	call	jints				/* two Ints need no call; what does not fit goes the long way, that says it */
	cmpb	$'*', 64(%rbx)
	je	2f
	leaq	48(%r14), %rsi
	cmpb	$'+', 64(%rbx)
	jne	1f
	JM	0x03, 0, W
	jmp	3f
1:	JM	0x2b, 0, W
	jmp	3f
2:	leaq	48(%r14), %rsi
	JM	0xaf, 0, W|OF
3:	movl	jbin_l(%rip), %esi
	xorl	%eax, %eax
	call	jjump
	movl	$1, %edi
	movq	%r12, %rsi
	call	jstore
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	jbin_l(%rip), %edi
	call	jhere
	call	.Ljv_bincall
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljv_out
.Ljv_binc:
	call	.Ljv_bincall
	jmp	.Ljv_out
.Ljv_bincall:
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
	ret
.Ljv_list:
	movslq	80(%rbx), %r13
	cmpl	$64, %r13d
	ja	.Ljv_long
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
.Ljv_long:					/* one after another: no such frame */
	movl	$80, %edi
	call	jnew
	movq	%rax, %r14
	movq	%r14, %rsi
	JM	0x8d, 7, W
	EM	0xbe
	movl	%r13d, %eax
	call	je4
	CALLS	nat_room4
	movq	72(%rbx), %rbx
1:	movq	(%rbx), %rdi
	leaq	40(%r14), %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x8d, 7, W
	leaq	40(%r14), %rsi
	JM	0x8d, 6, W
	CALLS	nat_put
	addq	$8, %rbx
	decl	%r13d
	jne	1b
	movq	%r14, %rdi
	movq	%r12, %rsi
	call	jcopy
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
	pushq	jmfn(%rip)			/* the function of the program that gets them, or 0 */
	movq	$0, jmfn(%rip)
	movq	%rdi, %rbx
	movl	%esi, %r12d
	imull	$40, %esi, %edi
	call	jnew
	movq	%rax, %r13
	xorl	%r14d, %r14d
1:	cmpl	%r12d, %r14d
	jge	2f
	movq	(%rbx,%r14,8), %rdi
	cmpq	$0, (%rsp)			/* a list of numbers that it only reads goes as it is */
	je	3f
	movq	(%rsp), %rsi			/* and a text that it makes longer, that nobody else has */
	movl	%r14d, %edx
	call	jgoes
	testl	%eax, %eax
	je	32f
	movq	(%rbx,%r14,8), %rdi
	imulq	$40, %r14, %rsi
	addq	%r13, %rsi
	call	jgrow
	jmp	4f
32:	movq	(%rbx,%r14,8), %rdi
	call	jpkvar
	testl	%eax, %eax
	js	31f
	pushq	%rax
	pushq	%rax
	movq	16(%rsp), %rdi
	movl	%r14d, %esi
	call	jreads
	movl	%eax, %ecx
	popq	%rax
	popq	%rax
	testl	%ecx, %ecx
	je	3f
	SLOT
	JM	0x8d, 6, W
	imulq	$40, %r14, %rsi
	addq	%r13, %rsi
	JM	0x8d, 7, W
	CALLS	nat_lend
	jmp	4f
31:	movq	(%rbx,%r14,8), %rdi		/* what another function gives: it is of who gets it now */
	call	jasks
	testl	%eax, %eax
	je	3f
	movq	(%rsp), %rdi
	movl	%r14d, %esi
	call	jreads
	movl	%eax, jwants(%rip)
3:	movq	(%rbx,%r14,8), %rdi
	imulq	$40, %r14, %rsi
	addq	%r13, %rsi
	call	jval
	movl	$0, jwants(%rip)
4:	incl	%r14d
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
8:	cmpq	%r13, jself(%rip)		/* itself: where it is, is known */
	jne	81f
	EM	0xe8
	movq	jfrom(%rip), %rdi
	call	jrel
	movl	$1, %eax
	jmp	.Ljq_ret
81:	EM	0xb8				/* its number, for who has to make it */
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
	pushq	jwants(%rip)
	movl	$0, jwants(%rip)
	subq	$8, %rsp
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
	je	1f
	PTR	%r13, 0xbf			/* not as many as it takes */
	PTR	%rbx, 0xbe
	CALLS	ty_die_arity
	jmp	.Ljl_out
1:
	movq	32(%rbx), %rdi
	movq	%r13, jmfn(%rip)
	call	jmany
	movq	%rax, %r14
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	%r13, 0xbe
	movq	%r14, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	40(%rbx), %eax
	cmpl	$1, 48(%rsp)			/* jwants */
	jne	11f
	orl	$1<<31, %eax
11:	call	je4
	cmpl	$2, 48(%rsp)			/* ^f(x): as whoever called us wants it */
	jne	12f
	EM	0x0b,0x4d,0xdc			/* or ecx,[rbp-36] */
12:	movq	%r13, %rax
	call	jindex
	movq	jtab(%rip), %rcx
	leaq	(%rcx,%rax,8), %rax
	EM	0xff,0x14,0x25
	call	je4
	jmp	.Ljl_out
.Ljl_out:
	movl	%r15d, jtmp(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	addq	$16, %rsp
	ret
.Ljl_kit:
	movq	24(%rbx), %rdi			/* a variable that is called */
	call	jslot
	testl	%eax, %eax
	jns	.Ljl_value
	movq	24(%rbx), %rdi
	call	jrow
	testq	%rax, %rax
	jne	2f
	movq	24(%rbx), %rdi			/* Name(a, b) */
	call	surf_is_ctor
	testl	%eax, %eax
	jne	.Ljl_ctor
	movq	24(%rbx), %rdi			/* a.m(b), a a variable */
	call	jprefix
	testq	%rax, %rax
	je	2f
	movq	%rax, %r13
	movq	%rax, %rdi
	call	jslot
	testl	%eax, %eax
	jns	.Ljl_method
2:
	movq	24(%rbx), %rdi
	call	jkit
	cmpl	$K_BIT, %eax
	jae	.Ljl_num
	cmpl	$K_SLICE, %eax
	jae	.Ljl_words
	cmpl	$K_AT, %eax
	je	.Ljl_at
	cmpl	$K_LEN, %eax
	je	.Ljl_num
	cmpl	$K_STRLEN, %eax
	je	.Ljl_num
	leal	-K_CALL(%rax), %ecx
	cmpl	$1, %ecx
	jbe	.Ljl_num
	testl	%eax, %eax
	je	.Ljl_strict
	cmpl	$K_SYM, %eax
	jbe	.Ljl_num
	jmp	.Ljl_strict
.Ljl_value:
	movl	$2, %r13d
	jmp	1f
.Ljl_method:
	movl	$3, %r13d
1:	movl	$88, %edi			/* the variable, as an expression */
	call	jalloc
	movl	$2, (%rax)
	movq	24(%rbx), %rcx
	cmpl	$3, %r13d
	jne	2f
	movq	jpre_is(%rip), %rcx
2:	movq	%rcx, 16(%rax)
	movq	%rax, %rdi
	call	jplace
	movq	%rax, %r14
	jmp	3f
.Ljl_ctor:
	movl	$1, %r13d
3:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jmany
	movq	%rax, %rsi
	JM	0x8d, 2, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	EM	0xb9
	movl	40(%rbx), %eax
	call	je4
	cmpl	$1, %r13d
	je	5f
	movq	%r14, %rsi
	JM	0x8d, 6, W
	cmpl	$2, %r13d
	je	4f
	EM	0x49,0xb8			/* mov r8, the whole name */
	movq	24(%rbx), %rax
	call	je8
	CALLS	nat_method
	jmp	.Ljl_out
4:	CALLS	nat_callv
	jmp	.Ljl_out
5:	PTRN	24(%rbx), 0xbe
	CALLS	nat_ctor
	jmp	.Ljl_out
.Ljl_strict:					/* its arguments as expressions of kind 16: a value that is there already */
	movq	24(%rbx), %rdi
	leaq	ja_name(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Ljl_strict0
	cmpl	$1, 40(%rbx)
	jne	.Ljl_strict0
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$5, (%rdi)
	jne	.Ljl_strict0
	movzbl	64(%rdi), %eax
	cmpl	$'=', %eax
	je	.Ljl_assert_cmp
	cmpl	$'!', %eax
	je	.Ljl_assert_cmp
	cmpl	$'<', %eax
	je	.Ljl_assert_cmp
	cmpl	$'>', %eax
	je	.Ljl_assert_cmp
	cmpl	$'L', %eax
	je	.Ljl_assert_cmp
	cmpl	$'G', %eax
	jne	.Ljl_strict0
.Ljl_assert_cmp:
	call	ja_cmp
	jmp	.Ljl_out
.Ljl_strict0:
	movl	40(%rbx), %esi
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
	leaq	jtexts(%rip), %rsi		/* these believe that they get texts */
	movq	24(%rbx), %rdi
	call	rk_in
	testl	%eax, %eax
	je	21f
	CALLS	nat_texts
	jmp	.Ljl_out
21:	CALLS	kit_call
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
.Ljl_recs:
	cmpl	$K_FF, %eax
	jb	.Ljl_num
	movq	32(%rbx), %r14
	movl	%eax, %r13d
	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	pushq	%rax
	pushq	%rax
	cmpl	$K_FF, %r13d
	je	1f
	leaq	nat_listrow(%rip), %r13
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	2f
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc2
	jmp	3f
1:	leaq	nat_rfld(%rip), %r13
	EM	0xba
	movq	8(%r14), %rax
	movl	8(%rax), %eax
	call	je4
	jmp	3f
2:	leaq	nat_rowv(%rip), %r13
	movq	8(%r14), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 2, W
3:	popq	%rsi
	popq	%rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r13, %rdi
	call	jcallq
	jmp	.Ljl_out
.Ljl_words:
	cmpl	$K_CODE, %eax
	je	.Ljl_num
	cmpl	$K_BOX, %eax
	jae	.Ljl_box
	cmpl	$K_BYPUT, %eax
	je	.Ljl_byput
	cmpl	$K_BYAT, %eax
	jae	.Ljl_num
	cmpl	$K_IS, %eax
	jae	.Ljl_recs
	cmpl	$K_VGET, %eax
	jae	.Ljl_kept
	movl	40(%rbx), %ecx
	movq	32(%rbx), %r14
	leaq	nat_strint(%rip), %rdx
	cmpl	$K_SINT, %eax
	je	4f
	leaq	nat_chr(%rip), %rdx
	cmpl	$K_CHR, %eax
	je	4f
	cmpl	$K_SLICE, %eax
	je	5f
	leaq	nat_mapset(%rip), %rdx
	cmpl	$K_MSET, %eax
	je	1f
	leaq	nat_mapor(%rip), %rdx
	cmpl	$K_MOR, %eax
	je	1f
	leaq	nat_mapget(%rip), %rdx
	cmpl	$K_MGET, %eax
	je	2f
	leaq	nat_mapat(%rip), %rdx
	cmpl	$K_MAT, %eax
	je	2f
	leaq	nat_mapdel(%rip), %rdx
	cmpl	$K_MDEL, %eax
	je	2f
	leaq	nat_cat1(%rip), %rdx
	jmp	2f
1:	decl	%ecx
2:	cmpl	$2, %ecx
	jne	.Ljl_strict
	pushq	%rdx
	subq	$24, %rsp
	xorl	%r13d, %r13d
3:	movq	(%r14,%r13,8), %rdi
	testl	%r13d, %r13d
	jne	31f
	cmpl	$K_MSET, %eax
	je	31f
	cmpl	$K_MDEL, %eax			/* what it gives may be the same map: it is not only of the variable any more */
	je	31f
	call	jraw1				/* they look at the first one where it is */
31:	call	jplace
	movq	%rax, (%rsp,%r13,8)
	incl	%r13d
	cmpl	40(%rbx), %r13d
	jb	3b
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	(%rsp), %rsi
	JM	0x8d, 6, W
	movq	8(%rsp), %rsi
	JM	0x8d, 2, W
	cmpl	$3, %r13d
	jb	32f
	movq	16(%rsp), %rsi
	JM	0x8d, 1, W
32:	addq	$24, %rsp
	popq	%rdi
	call	jcallq
	jmp	.Ljl_out
4:	movq	%rdx, %r13			/* str_int(n) str_chr(n) */
	cmpl	$1, %ecx
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc6
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	%r13, %rdi
	call	jcallq
	jmp	.Ljl_out
.Ljl_box:					/* box(v) and the others: their arguments are places of memory */
	subl	$K_BOX, %eax
	leaq	jboxes(%rip), %rcx
	shll	$4, %eax
	addq	%rax, %rcx
	movl	8(%rcx), %eax
	cmpl	%eax, 40(%rbx)
	jne	.Ljl_strict
	pushq	(%rcx)
	subq	$24, %rsp
	movq	32(%rbx), %r14
	xorl	%r13d, %r13d
1:	movq	(%r14,%r13,8), %rdi
	call	jplace
	movq	%rax, (%rsp,%r13,8)
	incl	%r13d
	cmpl	40(%rbx), %r13d
	jb	1b
	movq	%r12, %rsi
	JM	0x8d, 7, W
	movq	(%rsp), %rsi
	JM	0x8d, 6, W
	cmpl	$2, %r13d
	jb	2f
	movq	8(%rsp), %rsi
	JM	0x8d, 2, W
	cmpl	$3, %r13d
	jb	2f
	movq	16(%rsp), %rsi
	JM	0x8d, 1, W
	EM	0x49,0x89,0xc9			/* mov r9,rcx */
2:	addq	$24, %rsp
	popq	%rdi
	call	jcallq
	jmp	.Ljl_out
	.section .data.rel.ro,"aw"
	.balign	8
jboxes:	.quad	nat_box, 1, nat_boxget, 1, nat_boxset, 2, nat_boxat, 2, nat_boxput, 3, nat_boxpush, 2, nat_boxfind, 2, nat_boxor, 3
	.text
.Ljl_byput:					/* byte_put(b, i, x) */
	cmpl	$3, 40(%rbx)
	jne	.Ljl_strict
	movq	32(%rbx), %r14
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	16(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %r13
	movl	$8, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	8(%r14), %rdi
	call	ji
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	16(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	popq	%rsi
	popq	%rsi
	JM	0x8b, 2, W
	movq	%r13, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_byput
	jmp	.Ljl_out
.Ljl_kept:					/* what a module remembers: its first value is only worked out when nothing is there yet */
	movq	32(%rbx), %r14
	movq	(%r14), %rcx
	movslq	8(%rcx), %r14			/* which one */
	cmpl	$K_VPUT, %eax
	je	1f
	movq	%r12, %rsi
	JM	0x8d, 7, W
	EM	0xbe
	movl	%r14d, %eax
	call	je4
	CALLS	nat_vget
	EM	0x85,0xc0
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	movq	%r12, %rsi
	call	jval
	movq	%r12, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	EM	0xba
	movl	%r14d, %eax
	call	je4
	CALLS	nat_vset
	movl	%r13d, %edi
	call	jhere
	jmp	.Ljl_out
1:	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	EM	0xba
	movl	%r14d, %eax
	call	je4
	CALLS	nat_vput
	jmp	.Ljl_out
5:	cmpl	$3, %ecx			/* str_slice(s, a, b) */
	jne	.Ljl_strict
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	16(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	jmemq
	testl	%eax, %eax
	jne	6f
	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %r13
	movl	$8, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	8(%r14), %rdi
	call	ji
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	16(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	popq	%rsi
	popq	%rsi
	JM	0x8b, 2, W
	movq	%r13, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_slice
	jmp	.Ljl_out
6:	movl	$16, %edi			/* str_slice(ffi_str(p), a, b): of what is there, only that is looked at */
	call	jnew
	movq	%rax, %r13
	movq	(%r14), %rdi
	movq	32(%rdi), %rdi
	movq	(%rdi), %rdi
	call	ji
	movq	%r13, %rsi
	JM	0x89, 0, W
	movq	8(%r14), %rdi
	call	ji
	leaq	8(%r13), %rsi
	JM	0x89, 0, W
	movq	16(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	leaq	8(%r13), %rsi
	JM	0x8b, 2, W
	movq	%r13, %rsi
	JM	0x8b, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_cut
	jmp	.Ljl_out
.Ljl_at:					/* get(list, i) */
	cmpl	$2, 40(%rbx)
	jne	.Ljl_strict
	movq	32(%rbx), %r14
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljl_strict
	movq	(%r14), %rdi
	call	jraw1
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

jraw1:	xorl	%eax, %eax			/* a variable, as it is */
	cmpl	$2, (%rdi)
	sete	%al
	movl	%eax, jraw(%rip)
	ret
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
	movq	%rsi, %r12
	cmpl	$0, jraw(%rip)			/* who asked knows both */
	jne	3f
	call	junpack
3:	movq	%r12, %rax
	jmp	2f
1:	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	jval
	movq	%r12, %rax
2:	movl	$0, jraw(%rip)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.local	jraw
	.comm	jraw, 4, 4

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
	cmpl	$2, %eax
	jne	2f
	movq	16(%r15), %rdi
	call	jslot
	testl	%eax, %eax
	js	21f
	jmp	2f
21:	cmpl	$0, nat_checks(%rip)		/* --check: is it a function or a variant, or nothing? */
	je	3f
	subq	$48, %rsp
	movq	%rsp, %rdi
	movq	16(%r15), %rsi
	call	surf_unbound
	addq	$48, %rsp
	testl	%eax, %eax
	jne	3f
	movq	16(%r15), %rdi
	call	jnobody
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
	cmpl	$K_CODE, %eax
	je	.Ljk_code
	cmpl	$K_BIT, %eax
	jae	.Ljk_bit
	cmpl	$K_BYAT, %eax
	jae	.Ljk_byte
	cmpl	$K_IS, %eax
	jae	.Ljk_recs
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
.Ljk_at:				/* rax where it is: of r13 bytes, in what ffi_mem gave when it comes from there */
	movq	8(%r14), %rdi
	call	jeasy
	testl	%eax, %eax
	je	1f
	movq	(%r14), %rdi
	call	ji
	movq	8(%r14), %rdi
	call	jrcx
	jmp	2f
1:	movl	$8, %edi
	call	jnew
	pushq	%rax
	movq	(%r14), %rdi
	call	ji
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	popq	%rsi
	JM	0x8b, 0, W
2:	EM	0xba
	movl	%r13d, %eax
	call	je4
	CALLS	nat_at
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
	EM	0x0f,0xb6,0x00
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
.Ljk_bit:					/* of whole numbers, and nothing else: another thing goes by h_bit */
	movl	$2, %r13d
	cmpl	$K_BIT+7, %r12d
	jne	1f
	decl	%r13d
1:	cmpl	%r13d, 40(%rbx)
	jne	.Ljk_no
2:	decl	%r13d
	js	3f
	movq	(%r14,%r13,8), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
	jmp	2b
3:	cmpl	$K_BIT+7, %r12d
	jne	4f
	movq	(%r14), %rdi
	call	ji
	EM	0x48,0xf7,0xd0
	jmp	.Ljk_yes
4:	movl	$8, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	(%r14), %rdi
	call	ji
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc1
	popq	%rsi
	popq	%rsi
	JM	0x8b, 0, W
	subl	$K_BIT, %r12d
	cmpl	$6, %r12d
	jne	5f
	CALLS	nat_mod_c
	jmp	.Ljk_yes
5:	cmpl	$3, %r12d
	jae	6f
	movl	$0x09, %eax			/* or xor and rax,rcx */
	cmpl	$1, %r12d
	jb	51f
	movl	$0x31, %eax
	je	51f
	movl	$0x21, %eax
51:	pushq	%rax
	EM	0x48
	popq	%rax
	call	je1
	EM	0xc8
	jmp	.Ljk_yes
6:	EM	0x48,0x83,0xf9,63,0x0f,0x87
	leaq	nat_shift_c(%rip), %rdi
	call	jrel
	EM	0x48,0xd3
	movl	$0xe0, %eax			/* shl sar shr rax,cl */
	cmpl	$4, %r12d
	jb	61f
	movl	$0xf8, %eax
	je	61f
	movl	$0xe8, %eax
61:	call	je1
	jmp	.Ljk_yes
je1:	movq	jp(%rip), %r11			/* the byte al */
	movb	%al, (%r11)
	incq	jp(%rip)
	ret
.Ljk_len:
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$1, 40(%rbx)
	jne	.Ljk_no
	movq	(%r14), %rdi
	call	jraw1				/* both know them all */
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 7, W
	cmpl	$K_LEN, %r12d
	jne	1f
	CALLS	nat_len
	jmp	.Ljk_yes
1:	CALLS	nat_strlen
	jmp	.Ljk_yes
.Ljk_recs:
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$K_FF, %r12d
	jae	.Ljk_no
	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %rsi
	cmpl	$K_OK, %r12d
	ja	2f
	JM	0x8d, 7, W
	cmpl	$K_OK, %r12d
	je	1f
	movq	8(%r14), %rax
	movq	8(%rax), %rcx
	PTR	%rcx, 0xbe
	CALLS	nat_recis
	jmp	.Ljk_yes
1:	JM	0x8b, 1				/* its tag: a list of any kind? */
	EM	0x48,0xb8
	movabsq	$1<<4|7<<44|1<<PKR|1<<PKV, %rax	/* PKI PKF PKS */
	call	je8
	EM	0x48,0x0f,0xa3,0xc8,0x0f,0x92,0xc0,0x0f,0xb6,0xc0
	jmp	.Ljk_yes
2:	addq	$24, %rsi			/* mov rax,[p+24]; mov rax,[rax+48*i+16] */
	JM	0x8b, 0, W
	EM	0x48,0x8b,0x80
	movq	8(%r14), %rax
	movl	8(%rax), %eax
	leal	(%rax,%rax,2), %eax
	shll	$4, %eax
	addl	$16, %eax
	call	je4
	jmp	.Ljk_yes
.Ljk_box:					/* box//at(b, i) box//get(b) box_len(b) */
	xorl	%ecx, %ecx
	cmpl	$K_BOXAT, %eax
	sete	%cl
	incl	%ecx
	cmpl	%ecx, 40(%rbx)
	jne	.Ljk_no
	cmpl	$K_BOXAT, %eax
	jne	1f
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
1:	movq	(%r14), %rdi
	call	jplace
	movq	%rax, %r13
	cmpl	$K_BOXAT, %r12d
	jne	2f
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc6
2:	movq	%r13, %rsi
	JM	0x8d, 7, W
	cmpl	$K_BOXGET, %r12d
	jb	3f
	je	4f
	CALLS	nat_boxleni
	jmp	.Ljk_yes
3:	CALLS	nat_boxati
	jmp	.Ljk_yes
4:	CALLS	nat_boxgeti
	jmp	.Ljk_yes
.Ljk_byte:					/* byte_at(b, i) big_at(b, i, n) little_at(b, i, n) */
	cmpl	$K_BYPUT, %eax
	je	.Ljk_no
	cmpl	$K_BOX, %eax
	jae	.Ljk_no
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$K_BOXAT, %eax
	jae	.Ljk_box
	xorl	%ecx, %ecx
	cmpl	$K_BYAT, %eax
	setne	%cl
	addl	$2, %ecx
	cmpl	%ecx, 40(%rbx)
	jne	.Ljk_no
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
	cmpl	$K_BYAT, %r12d
	je	1f
	movq	16(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
1:	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %r13
	cmpl	$K_BYAT, %r12d
	je	2f
	movl	$8, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	8(%r14), %rdi
	call	ji
	movq	(%rsp), %rsi
	JM	0x89, 0, W
	movq	16(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc2
	popq	%rsi
	popq	%rsi
	JM	0x8b, 6, W
	movq	%r13, %rsi
	JM	0x8d, 7, W
	cmpl	$K_BYBIG, %r12d
	jne	3f
	CALLS	nat_bybig
	jmp	.Ljk_yes
3:	CALLS	nat_bylit
	jmp	.Ljk_yes
2:	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc6
	movq	%r13, %rsi
	JM	0x8d, 7, W
	CALLS	nat_byat
	jmp	.Ljk_yes
.Ljk_code:					/* str_packed(s, i) */
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$2, 40(%rbx)
	jne	.Ljk_no
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Ljk_no
	movq	(%r14), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %r13
	movq	8(%r14), %rdi
	call	ji
	EM	0x48,0x89,0xc6
	movq	%r13, %rsi
	JM	0x8d, 7, W
	CALLS	nat_code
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

/* rdi a call, rsi the function > eax 1 when it is that function, by its name */
	.type	jtail_same, @function
jtail_same:
	movq	24(%rdi), %rdi
	movq	8(%rsi), %rsi
	jmp	qcmp

/* rdi the expression of a return > eax 1 when it became a jump to the start of this function */
	.type	jtail, @function
jtail:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	xorl	%eax, %eax
	movq	jfn(%rip), %rcx
	cmpq	$0, 56(%rcx)
	jne	9f
	cmpb	$0, 72(%rcx)
	jne	9f
	cmpl	$-1, jplain(%rip)
	je	9f
	cmpl	$3, (%rdi)
	jne	9f
	movq	%rdi, %rbx
	movq	%rbx, %rdi
	movq	jfn(%rip), %rsi
	call	jtail_same
	testl	%eax, %eax
	jne	7f
	movl	40(%rbx), %eax
	movq	jfn(%rip), %rcx
	cmpl	32(%rcx), %eax
	jne	7f
	cmpl	$16, %eax
	ja	7f
	movl	%eax, %r12d
	xorl	%r13d, %r13d
	subq	$128, %rsp
	cmpl	$0, jpure(%rip)
	jne	1f
	movq	jgst(%rip), %rdi
	call	jgvalid
	movl	%eax, jgv(%rip)
1:	cmpl	%r12d, %r13d
	jge	2f
	movl	$40, %edi
	call	jnew
	movq	%rax, (%rsp,%r13,8)
	movq	32(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	cmpl	$0, jpure(%rip)
	jne	11f
	pushq	%rax
	pushq	%rdi
	movq	jfn(%rip), %rsi
	movl	%r13d, %edx
	call	jgoes
	popq	%rdi
	popq	%rsi
	testl	%eax, %eax
	je	13f
	call	jgrow
	jmp	12f
13:	call	jval
	jmp	12f
11:	pushq	%rax
	call	jbits
	popq	%rsi
	JM	0x89, 0, W
12:	incl	%r13d
	jmp	1b
2:	xorl	%r13d, %r13d
	movl	$0, jgv(%rip)
3:	cmpl	%r12d, %r13d
	jge	4f
	movq	jfn(%rip), %rcx
	movslq	%r13d, %rax
	shlq	$4, %rax
	addq	24(%rcx), %rax
	movq	(%rax), %rdi
	call	jslot
	testl	%eax, %eax
	js	8f
	cmpl	$0, jpure(%rip)
	jne	31f
	SLOT
	movq	(%rsp,%r13,8), %rdi
	call	jcopy
	jmp	32f
31:	pushq	%rax
	movq	8(%rsp,%r13,8), %rsi
	JM	0x8b, 0, W
	popq	%rax
	call	jpay
	JM	0x89, 0, W
32:	incl	%r13d
	jmp	3b
4:	addq	$128, %rsp
	movl	jtailgo(%rip), %esi
	movl	$-1, %eax
	call	jjump
	movl	$1, %eax
	jmp	9f
8:	addq	$128, %rsp
7:	xorl	%eax, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.size	jtail, .-jtail

/* rdi statements, esi how many */
	.type	jstmts, @function
	.set	JF, 24+2*SLOTS			/* 8: two sets of what is sure  JF-16: the end of a loop of opt.S */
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
	movl	4(%rbx), %eax
	movl	%eax, jline(%rip)
	cmpl	jlined(%rip), %eax
	je	1f
	movl	%eax, jlined(%rip)
	call	code_mark
	EM	0x41,0xc7,0x45,0x00		/* its line, when it is another. In a fast function with the highest bit: run_fn_at */
	movl	jpure(%rip), %ecx
	subl	jregion(%rip), %ecx
	shll	$31, %ecx
	orl	%ecx, %eax
	call	je4
1:
	cmpl	$0, dbg_on(%rip)
	je	1f
	PTR	%rbx, 0xbf			/* lyn debug may stop here */
	CALLS	dbg_stmt
1:	cmpl	$0, cover_on(%rip)
	je	1f
	PTR	%rbx, 0xbf			/* #796: this statement ran */
	CALLS	cover_stmt
1:	call	jstep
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
	cmpl	$0, nat_checks(%rip)
	je	1f
	movq	%rbx, %rdi
	movl	$1, %esi
	call	jmarks
1:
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
	movq	%rbx, jgst(%rip)
	movq	16(%rbx), %rdi
	call	jtail
	testl	%eax, %eax
	jne	.Ljs_done
	movq	16(%rbx), %rdi
	cmpl	$0, jpure(%rip)
	je	1f
	cmpl	$0, jregion(%rip)
	jne	.Ljs_rret
	call	jt
	movq	jfn(%rip), %rcx
	cmpl	36(%rcx), %eax
	jne	jno
	movq	16(%rbx), %rdi
	call	jbits
	jmp	2f
1:	movq	%rbx, %rdi
	call	jgret
	movq	16(%rbx), %rdi
	call	jgive
	movq	16(%rbx), %rdi
	movq	$RET, %rsi
	call	jval
	movl	$0, jwants(%rip)
2:	xorl	%esi, %esi			/* the label 0: the end */
	movl	$-1, %eax
	call	jjump
	jmp	.Ljs_done
.Ljs_rret:					/* out of a fast loop: the answer is a value again */
	call	jt
	cmpl	$4, %eax
	ja	jno
	cmpl	$4, %eax
	sete	%cl
	movzbl	%cl, %ecx
	leal	(%rax,%rcx), %r13d
	movq	16(%rbx), %rdi
	call	jbits
	movl	%r13d, %edi
	movq	$RET, %rsi
	call	jstore
	movl	jrets(%rip), %esi
	testl	%esi, %esi
	jne	1f
	call	jnewl
	movl	%eax, jrets(%rip)
	movl	%eax, %esi
1:	movl	$-1, %eax
	call	jjump
	jmp	.Ljs_done
.Ljs_as:
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	.Ljs_none
	SLOT
	testl	$1, 12(%r11)
	je	.Ljs_other
.Ljs_set:					/* name := expression */
	movq	8(%rbx), %rdi
	call	jslot
	movl	%eax, %r13d
	cmpl	$0, jpure(%rip)
	je	9f
	call	jpay
	movq	%rsi, %r14
	testl	$1, 12(%r11)
	jne	91f
	orl	$1, 12(%r11)
	cmpl	$0, jregion(%rip)		/* in a fast loop: it has to be known outside that it was bound */
	je	91f
	pushq	%r11
	pushq	%r11
	leaq	jbyte(%rip), %rdx
	movslq	%r13d, %rcx
	movslq	(%rdx,%rcx,4), %rsi
	JM	0xc6, 0
	EM	1
	popq	%r11
	popq	%r11
91:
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
	cmpl	$6, %eax
	jne	92f
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	92f
	movq	%rbx, %rdi
	movl	%r13d, %esi
	call	jpacks
	testl	%eax, %eax
	jne	5f
	movq	%rbx, %rdi
	call	jgvalid
	testl	%eax, %eax
	je	93f
	movl	%eax, jgv(%rip)
	movl	$40, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	movq	16(%rbx), %rdi
	movq	%rax, %rsi
	call	jgrow
	movl	$0, jgv(%rip)
	movq	%r14, %rsi
	JM	0x8d, 7, W
	PTR	8(%rbx), 0xbe
	CALLS	nat_drop
	popq	%rdi
	popq	%rdi
	movq	%r14, %rsi
	call	jcopy
	jmp	5f
93:	movl	%r13d, %eax
	SLOT
	movl	8(%r11), %eax
92:
	cmpl	$6, %eax			/* b = a, and both may have their numbers together */
	jne	94f
	pushq	%rax
	pushq	%r11
	movq	16(%rbx), %rdi
	call	jpkvar
	movl	%eax, %edx
	popq	%r11
	popq	%rax
	testl	%edx, %edx
	js	94f
	cmpl	%r13d, %edx
	je	94f
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	94f
	pushq	%rdx
	pushq	%rdx
	movq	%r14, %rsi
	JM	0x8d, 7, W
	PTR	8(%rbx), 0xbe
	CALLS	nat_drop
	movq	%r14, %rsi
	JM	0x8d, 7, W
	popq	%rax
	popq	%rdx
	SLOT
	JM	0x8d, 6, W
	movq	%rbx, %rdi
	call	jgvalidv
	testl	%eax, %eax
	je	95f
	CALLS	nat_hand
	jmp	5f
95:	CALLS	nat_share
	jmp	5f
94:
	cmpl	$1, %eax
	je	1f
	cmpl	$3, %eax
	je	1f
	cmpl	$4, %eax
	je	1f
	movq	16(%rbx), %rdi			/* a call of ours, or a text, does not read it once it writes it */
	cmpl	$1, (%rdi)
	je	20f				/* (what it had made is free then) */
	cmpl	$3, (%rdi)
	jne	2f
	movq	24(%rdi), %rdi
	call	juser
	testq	%rax, %rax
	jne	20f
	movq	16(%rbx), %rdi			/* nor what is taken out of a list or a record: it is read first */
	movq	24(%rdi), %rdi
	call	jkit
	cmpl	$K_ROW, %eax
	je	20f
	cmpl	$K_FF, %eax
	jne	2f
20:	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	3f
2:	movl	$40, %edi
	call	jnew
	pushq	%rax
	pushq	%rax
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	22f
	movq	16(%rbx), %rdi
	call	jasks
	testl	%eax, %eax
	je	22f
	movq	16(%rbx), %rdi			/* what it had is free before the call, if the call does not get it: that memory is near */
	movl	%r13d, %esi
	call	jsays
	testl	%eax, %eax
	jne	221f
	movq	%r14, %rsi
	JM	0x8d, 7, W
	PTR	8(%rbx), 0xbe
	CALLS	nat_drop1
221:	movl	$1, jwants(%rip)
22:	movq	(%rsp), %rax
	movq	16(%rbx), %rdi
	movq	%rax, %rsi
	call	jval
	movl	$0, jwants(%rip)
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	21f
	movq	%r14, %rsi			/* its list of numbers is nobody's now */
	JM	0x8d, 7, W
	PTR	8(%rbx), 0xbe
	CALLS	nat_drop
21:	popq	%rdi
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
/* ^x with the numbers of x of 8 bytes each: when who called us takes them so they go as they are, and x has them no more. And ^f(y) says
 * to f what who called us takes. rdi the expression */
jgive:
	movq	jfn(%rip), %rcx
	cmpl	$2, 36(%rcx)
	je	11f
	cmpl	$5, 36(%rcx)			/* a list, or not said */
	jb	9f
11:
	cmpq	$0, 56(%rcx)			/* @post looks at the answer */
	jne	9f
	cmpl	$0, dbg_on(%rip)
	jne	9f
	cmpl	$0, opt_off(%rip)
	jne	9f
	cmpl	$3, (%rdi)
	jne	1f
	movl	40(%rdi), %edx
	pushq	%rdx
	movq	24(%rdi), %rdi
	call	juser
	popq	%rdx
	testq	%rax, %rax
	je	9f
	movq	jfn(%rip), %rcx
	cmpl	$2, 36(%rcx)			/* a text is only for who wants a text */
	jne	12f
	cmpl	$2, 36(%rax)
	jne	9f
	jmp	13f
12:	cmpl	$5, 36(%rax)
	jb	9f
13:	cmpl	32(%rax), %edx
	jne	9f
	movl	$2, jwants(%rip)
9:	ret
1:	cmpl	$2, (%rdi)
	jne	9b
	movq	16(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	js	9b
	leaq	jpk(%rip), %rcx
	movslq	%eax, %rdx
	cmpb	$0, (%rcx,%rdx)
	je	9b
	SLOT
	testl	$1, 12(%r11)
	je	9b
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	call	jnewl
	movl	%eax, %r12d
	EM	0x83,0x7d,0xdc,0		/* cmp dword [rbp-36],0 */
	movl	%r12d, %esi
	movl	$4, %eax
	call	jjump
	movq	jfn(%rip), %rcx
	cmpl	$2, 36(%rcx)
	jne	14f
	movq	%rbx, %rsi			/* a text that only x has: as it is, and x has it no more */
	JM	0x83, 7
	EM	PKT
	movl	%r12d, %esi
	movl	$5, %eax
	call	jjump
	movq	%rbx, %rsi
	JM	0x8d, 6, W
	movq	$RET, %rsi
	JM	0x8d, 7, W
	CALLS	nat_move
	jmp	15f
14:
	movq	%rbx, %rsi
	JM	0x8b, 0
	EM	0x83,0xe8,PKI			/* sub eax,PKI */
	leaq	16(%rbx), %rsi			/* numbers: 1 ours, 0 of the collector; or a column of another one's records */
	JM	0x8b, 1, W			/* mov rcx,[p+16] */
	EM	0x83,0xf8,PKR-PKI		/* records: how many read their columns (twice that: it has to be 0) */
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	leaq	24(%rbx), %rsi
	JM	0x8b, 1, W
	EM	0x48,0x8b,0x49,0x10,0x48,0x01,0xc9,0x31,0xc0	/* mov rcx,[rcx+16]; add rcx,rcx; xor eax,eax */
	popq	%rdi
	popq	%rdi
	call	jhere
	EM	0x83,0xf8,1			/* cmp eax,1: PKI, PKF or those */
	movl	%r12d, %esi
	movl	$7, %eax
	call	jjump
	EM	0x48,0x83,0xf9,1
	movl	%r12d, %esi
	movl	$7, %eax
	call	jjump
	movq	%rbx, %rdi
	movq	$RET, %rsi
	call	jcopy
	movq	%rbx, %rsi
	JM	0xc7, 0, W
	movl	$4, %eax
	call	je4
15:	xorl	%esi, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r12d, %edi
	call	jhere
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* does the function rdi give a variable that is a list of numbers made there (push to itself, range), or what a function like that gives?
 * > eax. It only says what is worth asking for: what comes is looked at */
jgives:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	xorl	%eax, %eax
	cmpl	$5, 36(%rdi)
	jb	9f
	cmpl	$0, dbg_on(%rip)
	jne	9f
	cmpl	$0, opt_off(%rip)
	jne	9f
	cmpl	$4, jgdeep(%rip)
	jge	9f
	movq	%rdi, %rbx
	movq	%rdi, %r12			/* it was asked already? */
	shrq	$5, %r12
	andl	$255, %r12d
	leaq	jgtab(%rip), %rcx
	leaq	(%rcx,%r12,8), %r12
	movq	(%r12), %rax
	movq	%rax, %rcx
	andq	$-2, %rcx
	cmpq	%rcx, %rdi
	jne	1f
	andl	$1, %eax
	jmp	9f
1:	incl	jgdeep(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	xorl	%edx, %edx
	movq	%rbx, %rcx
	call	jgwalk
	decl	jgdeep(%rip)
	movq	%rbx, %rcx
	orq	%rax, %rcx
	movq	%rcx, (%r12)
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* rdi statements, esi how many, rcx their function. rdx 0: is there ^x of one like that?  a name: does it get such a list here? > eax */
jgwalk:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rdx, %r13
	movq	%rcx, %r14
	subq	$-128, %rbx
1:	addq	$-128, %rbx
	jmp	2f
11:	subq	$-128, %rbx
2:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	3f
	cmpl	$2, %eax
	je	3f
	cmpl	$3, %eax
	je	4f
	cmpl	$4, %eax
	je	5f
	cmpl	$5, %eax
	je	6f
	cmpl	$7, %eax
	je	6f
	cmpl	$6, %eax
	jne	11b
	movslq	104(%rbx), %r15
12:	decq	%r15
	js	11b
	movq	88(%rbx), %rax
	movq	(%rax,%r15,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r15,4), %esi
	call	8f
	testl	%eax, %eax
	je	12b
	jmp	9f
3:	testq	%r13, %r13			/* name := expression */
	je	11b
	movq	8(%rbx), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	11b
	movq	16(%rbx), %r15
	cmpl	$3, (%r15)
	jne	11b
	movq	24(%r15), %rdi
	leaq	n_push(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	31f
	movq	24(%r15), %rdi
	leaq	jk_range(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	7f
	jmp	42f
31:	movq	32(%r15), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	11b
	movq	16(%rdi), %rdi
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	11b
7:	movl	$1, %eax
	jmp	9f
4:	testq	%r13, %r13			/* ^expression */
	jne	11b
	movq	16(%rbx), %r15
	testq	%r15, %r15
	je	11b
	cmpl	$3, (%r15)
	je	42f
	cmpl	$2, (%r15)
	jne	11b
	movq	80(%r14), %rdi
	movl	88(%r14), %esi
	movq	16(%r15), %rdx
	movq	%r14, %rcx
	call	jgwalk
	testl	%eax, %eax
	je	11b
	jmp	9f
42:	movq	(%r14), %rax			/* names are looked for from its module */
	cmpq	chk_mod(%rip), %rax
	jne	11b
	movq	24(%r15), %rdi
	call	juser
	testq	%rax, %rax
	je	11b
	movq	%rax, %rdi
	call	jgives
	testl	%eax, %eax
	je	11b
	jmp	9f
5:	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	51f
	call	8f
	testl	%eax, %eax
	jne	9f
51:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	8f
	testl	%eax, %eax
	je	11b
	jmp	9f
6:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	8f
	testl	%eax, %eax
	je	11b
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movq	%r13, %rdx
	movq	%r14, %rcx
	jmp	jgwalk
	.bss
	.balign	8
jgtab:	.skip	256*8
jgdeep:	.skip	8
	.text

/* is the expression rdi a call of a function that gives a list like that? > eax */
jasks:
	xorl	%eax, %eax
	cmpl	$3, (%rdi)
	jne	9f
	pushq	%rdi
	movq	24(%rdi), %rdi
	call	juser
	popq	%rdi
	testq	%rax, %rax
	je	9f
	movl	40(%rdi), %ecx
	cmpl	32(%rax), %ecx
	movl	$0, %ecx
	cmovne	%rcx, %rax
	jne	9f
	movq	%rax, %rdi
	jmp	jgives
9:	ret

/* rdi an expression > eax the variable that it is, when it may have its numbers together; or -1. SF as that */
jpkname:
	cmpl	$0, dbg_on(%rip)
	jne	8f
	cmpl	$0, opt_off(%rip)
	jne	8f
	cmpl	$2, (%rdi)
	jne	8f
	movq	16(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	js	9f
	leaq	jpk(%rip), %rcx
	movslq	%eax, %rdx
	cmpb	$0, (%rcx,%rdx)
	je	8f
	testl	%eax, %eax
9:	ret
8:	movl	$-1, %eax
	testl	%eax, %eax
	ret
/* rdi an expression > eax the variable that it is, when it may have its numbers together and is bound for sure; or -1 */
jpkvar:
	movl	$-1, %eax
	cmpl	$2, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	js	9f
	leaq	jpk(%rip), %rcx
	movslq	%eax, %rdx
	cmpb	$0, (%rcx,%rdx)
	je	8f
	SLOT
	testl	$1, 12(%r11)
	je	8f
	movl	%edx, %eax
9:	ret
8:	movl	$-1, %eax
	ret

/* The function rdi only reads its argument esi, a list: get, len, `for`, or it gives it to a function that only does that? > eax. Then who
 * calls it lends its numbers as they are. The code of both is made at other times, and both ask here: the answer depends on the program only */
jreads:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	%esi, %r12d
	cmpl	$32, %esi
	jae	8f
	leaq	jltab(%rip), %r13		/* 0 the function  8 those that are known  12 those that it reads */
	shrq	$5, %rdi
	andl	$255, %edi
	shll	$4, %edi
	addq	%rdi, %r13
	cmpq	%rbx, (%r13)
	je	1f
	movq	%rbx, (%r13)
	movq	$0, 8(%r13)
1:	btl	%esi, 8(%r13)
	jnc	2f
	xorl	%eax, %eax
	btl	%esi, 12(%r13)
	setc	%al
	jmp	9f
2:	movq	chk_mod(%rip), %r14
	xorl	%edx, %edx
	call	3f
	movq	%r14, chk_mod(%rip)
	btsl	%r12d, 8(%r13)
	testl	%eax, %eax
	je	9f
	btsl	%r12d, 12(%r13)
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
3:	movq	%rbx, %rdi			/* rdi rsi, edx how deep: never kept */
	movl	%r12d, %esi
jreads1:
	pushq	jrd_fn(%rip)
	pushq	jrd_name(%rip)
	pushq	jrd_i(%rip)			/* and how deep */
	pushq	chk_mod(%rip)
	pushq	jrd_clos(%rip)
	xorl	%eax, %eax
	cmpl	$0, dbg_on(%rip)
	jne	9f
	cmpl	$0, opt_off(%rip)
	jne	9f
	cmpl	$3, %edx
	jge	9f
	movq	48(%rdi), %rcx
	orq	56(%rdi), %rcx
	jne	9f
	cmpl	32(%rdi), %esi
	jge	9f
	movslq	%esi, %rcx
	shlq	$4, %rcx
	addq	24(%rdi), %rcx
	cmpl	$5, 8(%rcx)			/* it says that it is a list */
	jne	9f
	movq	(%rcx), %rcx
	movq	%rcx, jrd_name(%rip)
	movq	%rdi, jrd_fn(%rip)
	movl	%esi, jrd_i(%rip)
	movl	%edx, jrd_i+4(%rip)
	movl	$0, jrd_clos(%rip)
	movq	(%rdi), %rax
	movq	%rax, chk_mod(%rip)
	movq	80(%rdi), %rsi
	movl	88(%rdi), %edx
	movq	%rcx, %rdi
	call	jwrites1
	xorl	$1, %eax
	je	9f
	movq	jrd_fn(%rip), %rax
	movq	80(%rax), %rdi
	movl	88(%rax), %esi
	call	jrdss
	xorl	$1, %eax
9:	popq	jrd_clos(%rip)
	popq	chk_mod(%rip)
	popq	jrd_i(%rip)
	popq	jrd_name(%rip)
	popq	jrd_fn(%rip)
	ret
/* is the name rdi that one, or a.something of it? ZF */
jrdis:	movq	jrd_name(%rip), %rsi
jrdis1:
1:	movzbl	(%rsi), %eax
	testl	%eax, %eax
	je	2f
	cmpb	(%rdi), %al
	jne	9f
	incq	%rsi
	incq	%rdi
	jmp	1b
2:	movzbl	(%rdi), %eax
	testl	%eax, %eax
	je	9f
	cmpl	$'.', %eax
9:	ret
/* does the expression rdi want it as a value? > eax 1 */
jrdx:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	99f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	jbe	8f
	cmpl	$8, %eax
	je	8f
	cmpl	$9, %eax
	je	8f
	cmpl	$2, %eax
	jne	1f
	movq	16(%rbx), %rdi
	call	jrdis
	jne	8f
	jmp	7f
1:	cmpl	$3, %eax
	je	2f
	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	je	3f
	cmpl	$10, %eax
	je	5f
	cmpl	$11, %eax
	je	6f
	cmpl	$15, %eax
	je	61f
	cmpl	$7, %eax
	je	4f
	cmpl	$12, %eax
	je	10f
	cmpl	$13, %eax
	jne	7f
	movq	48(%rbx), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	9f
	jmp	5f
3:	movq	56(%rbx), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	9f
6:	movq	48(%rbx), %rdi
	call	jrdx
	jmp	9f
61:	cmpq	$0, 56(%rbx)			/* or_else(x,other), and x? has no other */
	jne	3b
	jmp	6b
4:	movslq	80(%rbx), %r12
	movq	72(%rbx), %r13
	jmp	51f
5:	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
51:	decq	%r12
	js	8f
	movq	(%r13,%r12,8), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	9f
	jmp	51b
10:	pushq	jrd_clos(%rip)			/* a closure takes it along as a value */
	pushq	%rax
	movl	$1, jrd_clos(%rip)
	movq	48(%rbx), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	101f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jrdss
101:	popq	%rcx
	popq	jrd_clos(%rip)
	jmp	9f
2:	movq	24(%rbx), %rdi			/* a call */
	call	jrdis
	je	7f
	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
	movq	24(%rbx), %rdi
	call	jres
	movq	16(%r11), %r14
	testq	%r14, %r14
	jne	21f
	movl	32(%r11), %eax			/* get(it, i)  len(it) */
	movl	$2, %ecx
	cmpl	$K_AT, %eax
	je	22f
	movl	$1, %ecx
	cmpl	$K_LEN, %eax
	jne	51b
22:	cmpl	%ecx, %r12d
	jne	51b
	cmpl	$0, jrd_clos(%rip)
	jne	51b
	movq	(%r13), %rdi
	cmpl	$2, (%rdi)
	jne	51b
	movq	16(%rdi), %rdi
	movq	jrd_name(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	51b
	decl	%r12d
	je	8f
	movq	8(%r13), %rdi
	call	jrdx
	jmp	9f
21:	cmpl	32(%r14), %r12d
	jne	7f
23:	decq	%r12
	js	8f
	movq	(%r13,%r12,8), %rdi
	cmpl	$2, (%rdi)
	jne	24f
	cmpl	$0, jrd_clos(%rip)
	jne	24f
	movq	16(%rdi), %rdi
	movq	jrd_name(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	24f
	cmpq	jrd_fn(%rip), %r14		/* itself, at the same place */
	jne	25f
	cmpl	jrd_i(%rip), %r12d
	je	23b
25:	movq	%r14, %rdi
	movl	%r12d, %esi
	movl	jrd_i+4(%rip), %edx
	incl	%edx
	call	jreads1
	testl	%eax, %eax
	jne	23b
	jmp	7f
24:	movq	(%r13,%r12,8), %rdi
	call	jrdx
	testl	%eax, %eax
	je	23b
	jmp	9f
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
99:	ret
/* the same of the statements rdi, esi of them */
jrdss:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$3, %eax
	ja	2f
	movq	16(%rbx), %rdi
	call	jrdx
	jmp	7f
2:	cmpl	$8, %eax
	jae	8f
	cmpl	$7, %eax
	je	5f
	movq	24(%rbx), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	9f
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	6f
	cmpl	$6, %eax
	je	4f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jrdss
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	call	jrdss
	jmp	7f
4:	movslq	104(%rbx), %r13
41:	decq	%r13
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jrdss
	testl	%eax, %eax
	jne	9f
	jmp	41b
5:	movq	120(%rbx), %rdi			/* for each of it */
	cmpl	$2, (%rdi)
	jne	51f
	cmpl	$0, jrd_clos(%rip)
	jne	51f
	movq	16(%rdi), %rdi
	movq	jrd_name(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	6f
51:	movq	120(%rbx), %rdi
	call	jrdx
	testl	%eax, %eax
	jne	9f
6:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jrdss
7:	testl	%eax, %eax
	jne	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.bss
	.balign	16
jltab:	.skip	256*16
jrd_fn:	.skip	8
jrd_name: .skip	8
jrd_i:	.skip	8
jrd_clos: .skip	8
jmfn:	.skip	8
	.text

/* ---- a text that grows from one function to another (#1252) ---------------------------------------------------------------------------
 *
 * `f = row(f, x)`, where row says ^str_concat(f, x), or gives f to another one that does: the text goes from hand to hand. Each of them would
 * copy all of it. When who has it does not name it any more, it is moved: whoever gets it has it alone (PKT), and writes after its end.
 *
 * Two things are asked. jmoves: does the function make that argument longer? It is only to know what is worth it, but the one that is called and
 * those that call it are made at other times, so the answer depends on the program only. jgvalid: is this the last time that the variable is
 * named? That one has to be right: after it the variable has "". */

/* rdi an expression > eax the variable that it makes longer, or gives to a function that does; -1 none */
	.globl	jgbase
	.type	jgbase, @function
jgbase:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	cmpl	$0, dbg_on(%rip)
	jne	8f
	cmpl	$0, opt_off(%rip)
	jne	8f
	movl	(%rbx), %eax
	cmpl	$2, %eax
	je	2f
	cmpl	$3, %eax
	jne	8f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	je	3f
	movq	%rax, %r12
	cmpl	$2, 36(%r12)			/* it gives a text */
	jne	8f
	movl	40(%rbx), %r13d
	cmpl	32(%r12), %r13d
	jne	8f
1:	decl	%r13d
	js	8f
	movq	%r12, %rdi
	movl	%r13d, %esi
	call	jmoves
	testl	%eax, %eax
	je	1b
	movslq	%r13d, %rcx
	movq	32(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	call	jgbase
	testl	%eax, %eax
	js	1b
	jmp	9f
2:	movq	16(%rbx), %rdi
	call	jslot
	jmp	9f
3:	cmpl	$2, 40(%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	leaq	n_concat(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jgbase
	jmp	9f
8:	movl	$-1, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the argument rdi, number edx of the function rsi: is it the one that is moved (jgv)? > eax */
	.type	jgoes, @function
jgoes:
	xorl	%eax, %eax
	cmpl	$0, jgv(%rip)
	je	9f
	pushq	%rdi
	movq	%rsi, %rdi
	movl	%edx, %esi
	call	jmoves
	popq	%rdi
	testl	%eax, %eax
	je	9f
	subq	$8, %rsp
	call	jgbase
	addq	$8, %rsp
	incl	%eax
	cmpl	jgv(%rip), %eax
	sete	%al
	movzbl	%al, %eax
9:	ret

/* the expression rdi, that makes the variable of jgv longer, as a value at the place rsi, that is of nobody else */
	.type	jgrow, @function
jgrow:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	cmpl	$2, (%rbx)
	je	2f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	je	3f
	movl	$1, jwants(%rip)
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	jcall
	jmp	9f
2:	movl	jgv(%rip), %eax
	decl	%eax
	SLOT
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_move
	jmp	9f
3:	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	movq	%r12, %rsi
	call	jgrow
	movl	jtmp(%rip), %r13d
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_app1
	movl	%r13d, jtmp(%rip)
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a statement: ^e, or x = e, where e makes a variable longer that nobody names after it > eax its number + 1, 0 when it is not so */
	.type	jgvalid, @function
jgvalid:
	movl	$3, %eax
	jmp	1f
jgvalidv:					/* the same of x = y */
	movl	$2, %eax
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%eax, %r13d
	cmpl	$0, jpure(%rip)
	jne	8f
	cmpl	$0, jregion(%rip)
	jne	8f
	cmpl	$-1, jplain(%rip)
	je	8f
	movq	jfn(%rip), %rax
	cmpq	$0, 56(%rax)			/* @post may name it */
	jne	8f
	movq	16(%rbx), %rdi
	testq	%rdi, %rdi
	je	8f
	cmpl	%r13d, (%rdi)
	jne	8f
	call	jgbase
	testl	%eax, %eax
	js	8f
	movl	%eax, %r12d
	movl	%eax, jgslot(%rip)
	SLOT
	cmpl	$6, 8(%r11)
	jne	8f
	testl	$1, 12(%r11)
	je	8f
	movq	(%r11), %rax
	movq	%rax, jgname(%rip)
	movq	16(%rbx), %rdi
	call	jgcount
	cmpl	$1, %eax
	jne	8f
	cmpl	$3, (%rbx)
	je	7f
	movq	8(%rbx), %rdi			/* x = e(x) */
	call	jslot
	cmpl	%eax, %r12d
	je	6f
	movq	%rbx, jgst1(%rip)
	movl	$0, jgesc(%rip)
	movq	jfn(%rip), %rax
	movq	80(%rax), %rdi
	movl	88(%rax), %esi
	call	jglive
	cmpl	$2, %eax
	jb	8f
7:	leal	1(%r12), %eax
	jmp	9f
6:	cmpl	$3, %r13d			/* x = x is nothing */
	je	7b
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the statements rdi, esi of them, where the statement jgst1 may be: what happens to the variable jgslot after that one? > eax 0 it is not here
 * 1 it may be named  2 it gets another value, or the function ends, in all of the ways  3 nothing yet, and these end */
	.type	jglive, @function
jglive:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	cmpq	jgst1(%rip), %rbx
	je	3f
	movl	(%rbx), %eax
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$4, %eax
	jne	8f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jglive
	testl	%eax, %eax
	jne	2f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	call	jglive
	testl	%eax, %eax
	jne	2f
	jmp	8f
5:	call	jglive
	testl	%eax, %eax
	je	8f
	cmpl	$3, %eax
	jne	9f
	cmpl	$5, (%rbx)			/* the loop goes around, */
	jne	51f
	movq	24(%rbx), %rdi
	call	jgcount
	testl	%eax, %eax
	jne	7f
51:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jgfirst
	cmpl	$1, %eax
	je	9f
	jmp	3f				/* or ends */
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jglive
	testl	%eax, %eax
	je	61b
2:	cmpl	$3, %eax
	jne	9f
3:	leaq	128(%rbx), %rdi			/* what follows it. After a `continue` in one of the ways jgesc stays: that way does not come to the rest */
	movl	%r12d, %esi
	call	jgfirst
	cmpl	$1, %eax
	je	9f
	cmpl	$2, %eax
	jne	31f
	cmpl	$0, jgesc(%rip)
	je	9f
31:	movl	$3, %eax
	jmp	9f
7:	movl	$1, %eax
	jmp	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the statements rdi, esi of them, from the first one: what happens first to the variable jgslot? > eax 1 it may be named  2 it gets another value, for sure
 * (or the function ends)  0 none of both is sure to happen. jgesc 1: there is a `break` or a `continue` */
	.type	jgfirst, @function
jgfirst:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$8, %eax
	jae	10f
	movq	16(%rbx), %rdi
	cmpl	$3, %eax
	jbe	3f
	movq	24(%rbx), %rdi
	cmpl	$7, %eax
	jne	3f
	movq	120(%rbx), %rdi
3:	call	jgcount
	testl	%eax, %eax
	jne	7f
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	8f
	cmpl	$3, %eax
	je	2f
	ja	4f
	movq	8(%rbx), %rdi
	call	jslot
	cmpl	jgslot(%rip), %eax
	jne	8f
2:	movl	$2, %eax
	jmp	9f
10:	movl	$1, jgesc(%rip)
	jmp	8f
4:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jgfirst
	cmpl	$1, %eax
	je	9f
	movl	%eax, %r13d
	movq	24(%rbx), %rcx			/* ?true{..}: what recs.S writes around the statements that take the place of another one */
	cmpl	$8, (%rcx)
	jne	41f
	cmpq	$0, 8(%rcx)
	je	41f
	testl	%eax, %eax
	jne	9f
	jmp	8f
41:	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	call	jgfirst
	cmpl	$1, %eax
	je	9f
	andl	%r13d, %eax			/* the two ways give it one */
	jne	9f
	jmp	8f
5:	call	jgfirst				/* it may not go in */
	cmpl	$1, %eax
	je	9f
	jmp	8f
6:	movslq	104(%rbx), %r14
61:	decq	%r14
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r14,8), %rdi
	movl	(%rcx,%r14,4), %esi
	call	jgfirst
	cmpl	$1, %eax
	je	9f
	jmp	61b
7:	movl	$1, %eax
	jmp	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the loop rdi has x = e, x the variable esi. Is x made of itself, perhaps with other variables between: y = x  x = f(y)? > eax */
	.globl	jgcycle
	.type	jgcycle, @function
jgcycle:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	%esi, %r13d
	movl	$8, %r14d
1:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	movl	%r13d, %edx
	call	jgfind
	testl	%eax, %eax
	js	8f
	movl	%eax, %r13d
	cmpl	%r12d, %r13d
	je	7f
	decl	%r14d
	jne	1b
8:	xorl	%eax, %eax
	jmp	9f
7:	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* in the statements rdi, esi of them: what the variable edx is made of, the first time that it is so > eax the variable (jgbase), -1 */
	.type	jgfind, @function
jgfind:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	%edx, %r13d
1:	movl	$-1, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	8f
	cmpl	$3, %eax
	je	8f
	cmpl	$8, %eax
	jae	8f
	cmpl	$2, %eax
	jbe	2f
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movl	%r13d, %edx
	call	jgfind
	testl	%eax, %eax
	jns	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
5:	movl	%r13d, %edx
	call	jgfind
	testl	%eax, %eax
	jns	9f
	jmp	8f
6:	movslq	104(%rbx), %r14
61:	decq	%r14
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r14,8), %rdi
	movl	(%rcx,%r14,4), %esi
	movl	%r13d, %edx
	call	jgfind
	testl	%eax, %eax
	jns	9f
	jmp	61b
2:	movq	8(%rbx), %rdi
	call	jslot
	cmpl	%eax, %r13d
	jne	8f
	movq	16(%rbx), %rdi
	call	jgbase
	testl	%eax, %eax
	js	8f
	cmpl	%eax, %r13d
	jne	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* how many times the expression rdi names jgname > eax. A closure, or what is not known here, counts as two */
	.type	jgcount, @function
jgcount:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	99f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	xorl	%r14d, %r14d
	movl	(%rbx), %eax
	cmpl	$1, %eax
	jbe	9f
	cmpl	$8, %eax
	je	9f
	cmpl	$9, %eax
	je	9f
	cmpl	$2, %eax
	je	2f
	cmpl	$3, %eax
	je	3f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	4f
	cmpl	$15, %eax
	je	4f
	cmpl	$7, %eax
	je	7f
	cmpl	$10, %eax
	je	5f
	cmpl	$11, %eax
	je	41f
	cmpl	$13, %eax
	je	43f
	movl	$2, %r14d
	jmp	9f
2:	movq	16(%rbx), %rdi
	call	jgis
	jne	9f
	incl	%r14d
	jmp	9f
3:	movq	24(%rbx), %rdi
	call	jgis
	jne	5f
	movl	$2, %r14d
	jmp	9f
43:	movq	48(%rbx), %rdi
	call	jgcount
	addl	%eax, %r14d
5:	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
	jmp	6f
7:	movslq	80(%rbx), %r12
	movq	72(%rbx), %r13
6:	decq	%r12
	js	9f
	movq	(%r13,%r12,8), %rdi
	call	jgcount
	addl	%eax, %r14d
	jmp	6b
4:	movq	56(%rbx), %rdi
	call	jgcount
	addl	%eax, %r14d
41:	movq	48(%rbx), %rdi
	call	jgcount
	addl	%eax, %r14d
9:	movl	%r14d, %eax
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
99:	ret
/* is the name rdi jgname, or a.something of it? ZF */
jgis:	movq	jgname(%rip), %rsi
	jmp	jrdis1

/* ^e in a function that gives a text, rdi the statement: when who called takes one that it has alone, e is made like that. What follows is for when
 * it does not */
	.type	jgret, @function
jgret:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	jfn(%rip), %rcx
	cmpl	$2, 36(%rcx)
	jne	9f
	call	jgvalid
	testl	%eax, %eax
	je	9f
	movl	%eax, jgv(%rip)
	call	jnewl
	movl	%eax, %r12d
	EM	0x83,0x7d,0xdc,0		/* cmp dword [rbp-36],0 */
	movl	%r12d, %esi
	movl	$4, %eax
	call	jjump
	movq	16(%rbx), %rdi
	movq	$RET, %rsi
	call	jgrow
	movl	$0, jgv(%rip)
	xorl	%esi, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r12d, %edi
	call	jhere
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* does the function rdi make its argument esi, a text, longer, or give it to one that does? > eax. It goes from function to function once for each
 * argument. When the answer is no, it is no for all of those that were seen; when it is yes, those that did not say so are asked again another time */
	.type	jmoves, @function
jmoves:
	xorl	%eax, %eax
	cmpl	$0, dbg_on(%rip)
	jne	9f
	cmpl	$0, opt_off(%rip)
	jne	9f
	pushq	%rbx
	pushq	chk_mod(%rip)
	movl	jmn(%rip), %ebx			/* 0, always: nobody asks while it looks */
	call	jmoves1
	testl	%eax, %eax
	je	2f
	leaq	jmlist(%rip), %rdx
	leaq	jmtab(%rip), %rcx
1:	decl	jmn(%rip)
	js	2f
	movslq	jmn(%rip), %rdi
	movl	(%rdx,%rdi,8), %esi
	movl	4(%rdx,%rdi,8), %edi
	btl	%edi, 4(%rcx,%rsi,8)
	jc	1b
	btrl	%edi, (%rcx,%rsi,8)
	jmp	1b
2:	movl	$0, jmn(%rip)
	popq	chk_mod(%rip)
	popq	%rbx
9:	ret
jmoves1:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	jmname(%rip)
	movq	%rdi, %rbx
	movl	%esi, %r12d
	cmpl	$32, %esi
	jae	8f
	cmpl	32(%rbx), %esi
	jge	8f
	movq	48(%rbx), %rcx
	orq	56(%rbx), %rcx
	jne	8f
	movslq	%esi, %rcx
	shlq	$4, %rcx
	addq	24(%rbx), %rcx
	cmpl	$2, 8(%rcx)			/* it says that it is a text */
	jne	8f
	movq	(%rcx), %r14
	movq	%rbx, %rax
	call	jindex
	cmpl	$JMOVES, %eax
	jae	8f
	movslq	%eax, %r13
	shlq	$3, %r13
	leaq	jmtab(%rip), %rcx
	addq	%rcx, %r13			/* 0 those that are known  4 those that it does */
	btl	%r12d, (%r13)
	jnc	1f
	xorl	%eax, %eax
	btl	%r12d, 4(%r13)
	setc	%al
	jmp	9f
1:	movl	jmn(%rip), %ecx
	cmpl	$JMOVES, %ecx
	jae	jno
	incl	jmn(%rip)
	leaq	jmlist(%rip), %rdx
	movl	%eax, (%rdx,%rcx,8)
	movl	%r12d, 4(%rdx,%rcx,8)
	btsl	%r12d, (%r13)
	movq	%r14, jmname(%rip)
	movq	(%rbx), %rax
	movq	%rax, chk_mod(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jmwalk
	testl	%eax, %eax
	je	9f
	btsl	%r12d, 4(%r13)
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	jmname(%rip)
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* rdi statements, esi how many: is there ^e or x = e that makes jmname longer? > eax */
jmwalk:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	8f
	cmpl	$3, %eax
	jbe	3f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	jne	8f
	movslq	104(%rbx), %r13
6:	decq	%r13
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jmwalk
	testl	%eax, %eax
	jne	9f
	jmp	6b
3:	movq	16(%rbx), %rdi
	call	jmchain
	cmpl	$2, %eax
	jne	8f
	movl	$1, %eax
	jmp	9f
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jmwalk
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	jmp	7f
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
7:	call	jmwalk
	testl	%eax, %eax
	jne	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the expression rdi > eax 0 it does not begin with jmname  1 it is that one  2 it is that one and something after it */
jmchain:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	je	8f
	cmpl	$2, (%rbx)
	jne	1f
	movq	16(%rbx), %rdi
	movq	jmname(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movl	$1, %eax
	jmp	9f
1:	cmpl	$3, (%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	call	jres				/* not juser: it looks at the variables of another function */
	movq	16(%r11), %r12
	testq	%r12, %r12
	jne	3f
	cmpl	$2, 40(%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	leaq	n_concat(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jmchain
	testl	%eax, %eax
	je	9f
	movl	$2, %eax
	jmp	9f
3:	movl	40(%rbx), %r13d
	cmpl	32(%r12), %r13d
	jne	8f
	cmpl	$2, 36(%r12)
	jne	8f
4:	decl	%r13d
	js	8f
	movslq	%r13d, %rcx
	movq	32(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	call	jmchain
	testl	%eax, %eax
	je	4b
	cmpl	$2, %eax
	je	9f
	pushq	chk_mod(%rip)
	pushq	chk_mod(%rip)
	movq	%r12, %rdi
	movl	%r13d, %esi
	call	jmoves1
	popq	chk_mod(%rip)
	popq	chk_mod(%rip)
	testl	%eax, %eax
	je	4b
	movl	$2, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.set	JMOVES, 65536
	.bss
	.balign	8
jgv:	.skip	8				/* the variable that is moved in the expression that is made, + 1 */
jgst:	.skip	8				/* the return that is made */
jgst1:	.skip	8
jgname:	.skip	8
jmname:	.skip	8
jgesc:	.skip	4
jgslot:	.skip	4
	.balign	8
jmn:	.skip	4
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
jmtab:	.skip	8*JMOVES
jmlist:	.skip	8*JMOVES
	.popsection
	.text

/* does the expression rdi name the variable esi? > eax. Of what is not a number, a name or a call: 1 */
jsays:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r13d
	movl	(%rbx), %eax
	cmpl	$1, %eax
	jbe	8f
	cmpl	$8, %eax
	je	8f
	cmpl	$9, %eax
	je	8f
	cmpl	$2, %eax
	je	1f
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	cmpl	$3, %eax
	jne	7f
	movslq	40(%rbx), %r12
3:	decq	%r12
	js	8f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movl	%r13d, %esi
	call	jsays
	testl	%eax, %eax
	je	3b
	jmp	9f
1:	movq	16(%rbx), %rdi
	call	jslot
	cmpl	%eax, %r13d
	jne	8f
7:	movl	$1, %eax
	jmp	9f
2:	movq	48(%rbx), %rdi
	movl	%r13d, %esi
	call	jsays
	testl	%eax, %eax
	jne	9f
	movq	56(%rbx), %rdi
	movl	%r13d, %esi
	call	jsays
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the statement rdi gives a list of numbers to the variable esi, at the place r14: made here > eax 1 */
jpacks:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	16(%rdi), %rbx
	movl	%esi, %r13d
	movq	%rbx, %rdi
	call	jpackable
	cmpl	$1, %eax
	jb	8f
	je	1f
	cmpl	$5, %eax
	je	.Ljp_col
	cmpl	$6, %eax
	je	.Ljp_rows
	cmpl	$3, %eax
	jae	.Ljp_words
	movl	%r13d, %eax			/* push(itself,x) */
	SLOT
	testl	$1, 12(%r11)
	je	8f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	2f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	ji
	EM	0x48,0x89,0xc6
	movq	%r14, %rsi
	JM	0x8d, 7, W
	CALLS	nat_pushi
	jmp	7f
2:	movq	32(%rbx), %rax
	movq	8(%rax), %rax
	cmpl	$10, (%rax)			/* a record */
	jne	21f
	cmpl	$0, 40(%rax)
	je	21f
	movq	%rax, %rbx
	movq	%r14, %r12
	call	jfields
	movq	%r12, %rsi
	JM	0x8d, 7, W
	PTR	16(%rbx), 0xbe
	movq	%r14, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	%r13d, %eax
	call	je4
	movq	%r12, %r14
	CALLS	nat_pushrec
	jmp	7f
21:	movl	$40, %edi
	call	jnew
	movq	%rax, %r12
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	movq	%r12, %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x8d, 7, W
	movq	%r12, %rsi
	JM	0x8d, 6, W
	CALLS	nat_push
	jmp	7f
1:	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	8f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	8f
	movl	$8, %edi
	call	jnew
	movq	%rax, %r12
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	ji
	movq	%r12, %rsi
	JM	0x89, 0, W
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	ji
	EM	0x48,0x89,0xc2
	movq	%r12, %rsi
	JM	0x8b, 6, W
	movq	%r14, %rsi
	JM	0x8d, 7, W
	CALLS	nat_range
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljp_col:
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	jraw1
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 6, W
	movq	%r14, %rsi
	JM	0x8d, 7, W
	movq	32(%rbx), %rax
	movq	8(%rax), %rcx
	movq	16(%rcx), %rcx
	PTR	%rcx, 0xba
	EM	0xb9
	movq	32(%rbx), %rax
	movq	16(%rax), %rax
	movl	8(%rax), %eax
	call	je4
	CALLS	nat_col
	jmp	7b
.Ljp_rows:					/* each field: its name, and where its list is, or its text */
	pushq	%r15
	subq	$8, %rsp
	movq	32(%rbx), %rax
	movq	8(%rax), %rbx
	movslq	40(%rbx), %rdi
	shll	$4, %edi
	call	jnew
	movq	%rax, %r12
	xorl	%r13d, %r13d
	movl	$0, (%rsp)
1:	cmpl	40(%rbx), %r13d
	jge	4f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rcx
	PTR	%rcx, 0xb8
	movq	%r13, %rsi
	shlq	$4, %rsi
	addq	%r12, %rsi
	JM	0x89, 0, W
	movq	32(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	cmpl	$1, (%rdi)
	jne	2f
	btsl	%r13d, (%rsp)
	movq	16(%rdi), %rcx
	PTR	%rcx, 0xb8
	jmp	3f
2:	call	jraw1
	call	jplace
	movq	%rax, %rsi
	JM	0x8d, 0, W
3:	movq	%r13, %rsi
	shlq	$4, %rsi
	leaq	8(%r12,%rsi), %rsi
	JM	0x89, 0, W
	incl	%r13d
	jmp	1b
4:	movq	%r14, %rsi
	JM	0x8d, 7, W
	PTR	16(%rbx), 0xbe
	movq	%r12, %rsi
	JM	0x8d, 2, W
	EM	0xb9
	movl	%r13d, %eax
	call	je4
	EM	0x41,0xb8
	movl	(%rsp), %eax
	call	je4
	CALLS	nat_rows
	addq	$8, %rsp
	popq	%r15
	jmp	7b
.Ljp_words:
	movl	%eax, %edx
	movl	%r13d, %eax
	SLOT
	testl	$1, 12(%r11)
	je	8b
	cmpl	$4, %edx
	jae	4f
	pushq	%rbp				/* what goes after it: all of it is worked out before */
	movq	%rsp, %rbp
	movq	%rbx, %r12
31:	movq	32(%r12), %rax
	pushq	8(%rax)
	pushq	8(%rax)
	movq	(%rax), %r12
	cmpl	$3, (%r12)
	je	31b
	movq	%rsp, %r12
32:	movq	(%r12), %rdi
	call	jother
	movq	%rax, (%r12)
	addq	$16, %r12
	cmpq	%rbp, %r12
	jb	32b
	movq	%rsp, %r12
33:	movq	%r14, %rsi
	JM	0x8d, 7, W
	movq	(%r12), %rsi
	JM	0x8d, 6, W
	CALLS	nat_app1
	addq	$16, %r12
	cmpq	%rbp, %r12
	jb	33b
	movq	%rbp, %rsp
	popq	%rbp
	jmp	7b
4:	leaq	nat_mapput(%rip), %rcx
	leaq	nat_listput(%rip), %rax
	cmpl	$7, %edx
	cmove	%rax, %rcx
	pushq	%rcx
	pushq	%rcx
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	jother
	movq	%rax, %r12
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	jother
	movq	%rax, %rsi
	JM	0x8d, 2, W
	movq	%r12, %rsi
	JM	0x8d, 6, W
	movq	%r14, %rsi
	JM	0x8d, 7, W
	popq	%rdi
	popq	%rdi
	call	jcallq
	jmp	7b
/* the value of rdi, somewhere that is not the variable r13d > rax */
jother:	cmpl	$2, (%rdi)
	jne	jplace
	pushq	%rdi
	movq	16(%rdi), %rdi
	call	jslot
	popq	%rdi
	cmpl	%r13d, %eax
	jne	jplace
	pushq	%rbx
	pushq	%rdi
	subq	$8, %rsp
	movl	$40, %edi
	call	jnew
	movq	%rax, %rbx
	movq	8(%rsp), %rdi
	movq	%rax, %rsi
	call	jval
	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%rdi
	popq	%rbx
	ret

/* the variable eax is called rdx */
jname:	pushq	%rax
	PTR	%rdx, 0xb8
	popq	%rsi
	movslq	%esi, %rsi
	imulq	$48, %rsi, %rsi
	JM	0x89, 0, W
	ret
.Ljs_if:
	movq	24(%rbx), %rax			/* ?true{..}, as recs.S writes what takes the place of a statement: there is nothing to ask, and what it gives is given for sure */
	cmpl	$8, (%rax)
	jne	1f
	cmpq	$0, 8(%rax)
	je	1f
	cmpl	$0, cover_on(%rip)
	jne	1f
	call	jzero
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jstmts
	jmp	.Ljs_done
1:	call	jnewl
	movl	%eax, %r13d
	movq	24(%rbx), %rdi
	movl	%eax, %esi
	xorl	%edx, %edx
	call	jcond
	KEEP	8
	call	jzero
	COVER	cover_yes
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jstmts
	cmpq	$0, 48(%rbx)
	jne	1f
	cmpl	$0, cover_on(%rip)		/* the false way needs a place of its own: an else with nothing in it */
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
	COVER	cover_no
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
/* #796: under lyn cover a loop of % has its end apart from jbrk, the label that comes right after it: there the end is marked, and a
 * break goes past that */
	.type	jcovend, @function
jcovend:
	cmpl	$0, cover_on(%rip)
	je	1f
	jmp	jnewl
1:	ret
	.type	jcovout, @function
jcovout:
	movl	jbrk(%rip), %esi
	cmpl	$0, cover_on(%rip)
	je	1f
	incl	%esi
1:	ret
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
	cmpl	$0, nat_checks(%rip)
	je	1f
	movq	64(%rbx), %rdi			/* a turn comes after another one */
	movl	72(%rbx), %esi
	call	jmarks
1:	movl	$0, JF-16(%rsp)
	call	jfastloop
	cmpl	$1, %eax
	je	.Ljs_done
	jb	1f
	movl	%edx, JF-16(%rsp)
1:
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
	COVER	cover_yes
	cmpl	$0, 72(%rbx)
	jne	1f
	call	jstep
1:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jstmts
	BACK	24
	movl	%r13d, %edi
	call	jhere
	movq	24(%rbx), %rdi
	movl	%r14d, %esi
	movl	$1, %edx
	call	jcond
	COVER	cover_no			/* false: a break goes past it, to jbrk */
	movl	jbrk(%rip), %edi
	call	jhere
	popq	%rax
	popq	jbrk(%rip)
.Ljs_after:
	movl	JF-16(%rsp), %edi
	testl	%edi, %edi
	je	.Ljs_done
	call	jhere
	jmp	.Ljs_done
.Ljs_for:
	cmpl	$0, nat_checks(%rip)
	je	1f
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jmarks
1:	movl	$0, JF-16(%rsp)
	call	jfastloop
	cmpl	$1, %eax
	je	.Ljs_done
	jb	1f
	movl	%edx, JF-16(%rsp)
1:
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
	movl	$0, jforp(%rip)
	movq	120(%rbx), %rdi
	call	jpkvar
	testl	%eax, %eax
	js	71f
	pushq	%rax
	pushq	%rax
	movq	120(%rbx), %rdi
	movq	16(%rdi), %rdi
	movq	64(%rbx), %rsi
	movl	72(%rbx), %edx
	call	jwrites1
	movl	%eax, %ecx
	popq	%rax
	popq	%rax
	testl	%ecx, %ecx
	jne	71f
	movl	$1, jforp(%rip)			/* nobody changes it in there: its numbers as they are */
	SLOT
	JM	0x8d, 6, W
	movq	%r14, %rsi
	JM	0x8d, 7, W
	CALLS	nat_lendl
	jmp	72f
71:	movq	120(%rbx), %rdi
	call	jasks
	testl	%eax, %eax
	jne	712f
	movq	120(%rbx), %rdi			/* one that is no list for sure may be Bytes: nat_isl has their numbers together */
	call	jt
	cmpl	$5, %eax
	je	73f
	movl	$1, jforp(%rip)
	jmp	711f
712:	movl	%eax, jforp(%rip)
	movl	%eax, jwants(%rip)
711:
	movq	120(%rbx), %rdi
	movq	%r14, %rsi
	call	jval
	movl	$0, jwants(%rip)
	movq	%r14, %rsi
	JM	0x8d, 7, W
	CALLS	nat_isl
	jmp	72f
73:	movq	120(%rbx), %rdi
	movq	%r14, %rsi
	call	jval
	movq	%r14, %rsi
	JM	0x8b, 0				/* what it is stays in eax for nat_nolist */
	EM	0x83,0xf8,4
	EM	0x0f,0x85
	leaq	nat_nolist(%rip), %rdi
	call	jrel
72:	leaq	40(%r14), %rsi
	JM	0xc7, 0, W
	xorl	%eax, %eax
	call	je4
	KEEP	24
	call	jnewl
	movl	%eax, jcon(%rip)
	call	jnewl
	movl	%eax, jbrk(%rip)
	call	jcovend
	call	jnewl
	pushq	%rax				/* again */
	pushq	%rax
	movl	%eax, %edi
	call	jhere
	leaq	40(%r14), %rsi
	JM	0x8b, 0, W
	leaq	32(%r14), %rsi
	JM	0x3b, 0
	call	jcovout
	movl	$13, %eax
	call	jjump
	cmpl	$0, jforp(%rip)
	je	74f
	movq	%r14, %rsi			/* mov ecx,[kind]; sub ecx,PKI; jb the usual */
	JM	0x8b, 1
	EM	0x83,0xe9,PKI
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %esi
	movl	$2, %eax
	call	jjump
	leaq	24(%r14), %rsi			/* mov rdx,[first]; mov rax,[rdx+8*rax]; lea ecx,[4*rcx+1]; xorps xmm0,xmm0 */
	JM	0x8b, 2, W
	EM	0x48,0x8b,0x04,0xc2,0x8d,0x0c,0x8d,1,0,0,0,0x0f,0x57,0xc0
	movl	%r13d, %eax
	SLOT
	JM	0x89, 1, W
	addq	$8, %rsi
	JM	0x89, 0, W
	addq	$8, %rsi
	JM	0x11, 0, OF
	addq	$16, %rsi
	JM	0xc7, 0, W
	xorl	%eax, %eax
	call	je4
	call	jnewl
	movl	%eax, 8(%rsp)
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	(%rsp), %edi
	call	jhere
74:	EM	0x48,0x6b,0xc0,40		/* its element: rax*40 + the first */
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
	cmpl	$0, jforp(%rip)
	je	.Ljs_body
	movl	8(%rsp), %edi
	popq	%rax
	popq	%rax
	call	jhere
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
	call	jcovend
	call	jnewl
	pushq	%rax
	pushq	%rax
	cmpl	$0, jpure(%rip)			/* nobody writes the variable: it is the counter */
	je	3f
	movq	%rbx, %rdi
	call	jwrites
	testl	%eax, %eax
	jne	3f
	movq	%r14, %rsi
	JM	0x8b, 0, W
	movl	%r13d, %eax
	call	jpay
	orl	$3, 12(%r11)
	movq	%rsi, %r14
	JM	0x89, 0, W
	movl	jtmp(%rip), %eax		/* its end: first place that this loop took, plus 8 */
	negq	%rax
	leaq	8(%rax), %rsi
	movl	%esi, 8(%rsp)
	JM	0x3b, 0, W
	call	jcovout
	movl	$13, %eax
	call	jjump
	movl	jlined(%rip), %eax
	pushq	%rax
	pushq	%rax
	movl	16(%rsp), %edi
	call	jhere
	xorl	%edi, %edi
	movq	64(%rbx), %rsi
	movl	72(%rbx), %edx
	call	jwrites1
	popq	%rcx
	popq	%rcx
	testl	%eax, %eax
	jne	2f
	movl	%ecx, jlined(%rip)		/* all of it is on one line, that is known */
	jmp	2f
3:	movl	(%rsp), %edi
	call	jhere
	movq	%r14, %rsi
	JM	0x8b, 0, W
	leaq	8(%r14), %rsi
	JM	0x3b, 0, W
	call	jcovout
	movl	$13, %eax
	call	jjump
	movl	%r13d, %eax
	cmpl	$0, jpure(%rip)
	je	1f
	call	jpay
	orl	$3, 12(%r11)
	JM	0x89, 0, W
	jmp	22f
1:	SLOT
	movl	$1, %edi
	call	jstore
.Ljs_body:
	movl	%r13d, %eax
	SLOT
	orl	$3, 12(%r11)
	movq	112(%rbx), %rdx
	call	jname
22:	movl	$0, 8(%rsp)
2:
	call	jzero
	COVER	cover_yes
	cmpl	$0, 72(%rbx)
	jne	1f
	call	jstep
1:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jstmts
	movl	jcon(%rip), %edi
	call	jhere
	movslq	8(%rsp), %rsi			/* its variable counts: the end is asked here, not before */
	testl	%esi, %esi
	je	3f
	movq	%r14, %rsi
	JM	0xff, 0, W
	JM	0x8b, 0, W
	movslq	8(%rsp), %rsi
	JM	0x3b, 0, W
	popq	%rsi
	popq	%rcx
	movl	$12, %eax
	call	jjump
	jmp	4f
3:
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
	popq	%rcx
	movl	$-1, %eax
	call	jjump
4:	cmpl	$0, cover_on(%rip)		/* the things ran out: here, and a break goes past it */
	je	5f
	movl	jbrk(%rip), %edi
	incl	%edi
	call	jhere
	COVER	cover_no
5:	movl	jbrk(%rip), %edi
	call	jhere
	BACK	24
	movl	%r13d, %eax			/* it is not seen after the loop */
	leaq	jdead(%rip), %rdx
	cmpl	$0, jpure(%rip)
	jne	1f
	call	jname
1:	popq	%rax
	popq	jbrk(%rip)
	jmp	.Ljs_after
.Ljs_m:
	movl	$40, %edi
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
	cmpl	$14, %eax
	jae	.Ljs_apart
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
.Ljs_apart:					/* one that takes the value apart: what it finds goes to variables of its own */
	cmpl	$0, jpure(%rip)
	jne	jno
	pushq	%rdi
	pushq	%rdi
	xorl	%esi, %esi
	call	jpat
	imull	$40, %eax, %edi
	call	jnew
	movq	%rax, 8(%rsp)
	movq	%rax, %rsi
	JM	0x8d, 2, W
	movq	%r14, %rsi
	JM	0x8d, 6, W
	movq	(%rsp), %rdi
	call	jpnames
	PTR	(%rsp), 0xbf
	CALLS	nat_match
	EM	0x85,0xc0
	call	jnewl
	popq	%rdi
	popq	%rsi
	pushq	%rax
	pushq	%rax
	pushq	%rdi
	pushq	%rsi
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	popq	%rsi
	popq	%rdi
	xorl	%edx, %edx
	call	jpatset
	jmp	8f
5:	movl	$1, 4(%rsp)
	call	jnewl
	pushq	%rax
	pushq	%rax
8:	call	jzero
	cmpl	$0, cover_on(%rip)
	je	84f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rax
	PTR	%rax, 0xbf			/* this arm was taken */
	CALLS	cover_arm
84:	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jstmts
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	cmpl	$14, (%rdi)
	jb	83f
	pushq	%rdi
	pushq	%rdi
	call	jpatend
	popq	%rdi
	popq	%rdi
	movl	$3, %esi
	call	jpat
83:	movl	16(%rsp), %esi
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

/* name = expression, of a variable that is not bound here for sure: it has its name when it is */
.Ljs_other:
	cmpl	$0, jpure(%rip)
	jne	jno
	cmpl	$0, nat_checks(%rip)
	je	1f
	leaq	-8(%rbx), %rdi			/* its name is where that of an expression would be */
	call	jperhaps
1:	movl	%eax, %r13d
	movq	16(%rbx), %rdi
	call	jplace
	movq	%rax, %r14
	movl	%r13d, %eax
	SLOT
	subq	$8, %rsi
	JM	0x81, 7, W
	leaq	jdead(%rip), %rax
	call	je4
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	movq	%r14, %rsi			/* a closure may change a variable of who calls it */
	JM	0x8d, 6, W
	PTR	8(%rbx), 0xbf
	leaq	nat_unbound1(%rip), %rdi
	leaq	nat_setname(%rip), %rax
	cmpl	$-1, jplain(%rip)
	cmove	%rax, %rdi
	call	jcallq
	call	jnewl
	movl	%eax, 16(%rsp)
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	popq	%rdi
	popq	%rdi
	call	jhere
	movl	%r13d, %eax
	SLOT
	movq	%r14, %rdi
	call	jcopy
	movl	(%rsp), %edi
	call	jhere
	jmp	.Ljs_done
.Ljs_none:
	cmpl	$0, jpure(%rip)
	jne	jno
	movq	8(%rbx), %rdi
	call	jnobody
	jmp	.Ljs_done

/* nobody is called rdi. `lyn --check` says so at once; a program, when it gets there */
	.type	jnobody, @function
jnobody:
	cmpl	$0, nat_checks(%rip)
	je	1f
	movl	jline(%rip), %eax
	movl	%eax, chk_loc(%rip)
	movq	jfn(%rip), %rax
	movq	%rax, chk_fn(%rip)
	movq	%rdi, %rsi
	jmp	nat_unbound
1:	pushq	%rdi
	PTR	(%rsp), 0xbe
	CALLS	nat_unbound
	popq	%rdi
	ret
	.globl	nat_checks
	.comm	nat_checks, 4, 4

/* one step more: a statement, or a turn of a loop that has none. Only in a function with @fuel, and in all of them for who has a budget (nat_task) */
jstep:	subq	$8, %rsp
	movq	jfn(%rip), %rax
	cmpb	$0, 72(%rax)
	je	1f
	CALLS	nat_fuel
1:	cmpl	$0, task_on(%rip)
	je	2f
	CALLS	nat_step
2:	addq	$8, %rsp
	ret

/* does the loop rbx write its own variable? rdi it > eax */
	.type	jwrites, @function
jwrites:
	movq	64(%rdi), %rsi
	movl	72(%rdi), %edx
	movq	112(%rdi), %rdi
	/* do the statements rsi, edx of them, write a variable called rdi? */
	.type	jwrites1, @function
jwrites1:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rsi, %rbx
	movl	%edx, %r12d
	movq	%rdi, %r14
1:	xorl	%eax, %eax
	decl	%r12d
	js	9f
	testq	%r14, %r14			/* or, without a name: is one of them on another line than jline? */
	jne	11f
	movl	4(%rbx), %ecx
	movl	$1, %eax
	cmpl	jline(%rip), %ecx
	jne	9f
11:	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$2, %eax
	je	2f
	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	jne	8f
	movslq	104(%rbx), %r13
6:	decq	%r13
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rsi
	movl	(%rcx,%r13,4), %edx
	movq	%r14, %rdi
	call	jwrites1
	testl	%eax, %eax
	jne	9f
	jmp	6b
2:	testq	%r14, %r14
	je	8f
	movq	8(%rbx), %rdi
	movq	%r14, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	8f
	movl	$1, %eax
	jmp	9f
3:	movq	%r14, %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	call	jwrites1
	testl	%eax, %eax
	jne	9f
	movq	48(%rbx), %rsi
	movl	56(%rbx), %edx
	testq	%rsi, %rsi
	je	8f
	jmp	7f
5:	movq	64(%rbx), %rsi
	movl	72(%rbx), %edx
7:	movq	%r14, %rdi
	call	jwrites1
	testl	%eax, %eax
	jne	9f
8:	subq	$-128, %rbx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- fast loops: a loop that only works with numbers, in a function that does other things too. Its variables come from the env
 * stack before it, and go back after it; inside they are as in a fast function ---- */

/* the loop rbx > eax 1 when it was made like that, 0 when it is a loop like any other */
	.set	JLF, SLOTS+64
	.type	jfastloop, @function
jfastloop:
	xorl	%eax, %eax
	cmpl	$0, jpure(%rip)
	jne	1f
	cmpl	$0, jlast(%rip)
	jne	1f
	movl	dbg_on(%rip), %ecx
	orl	task_on(%rip), %ecx
	jne	1f
	movq	jfn(%rip), %rcx
	cmpb	$0, 72(%rcx)
	je	2f
1:	ret
2:	movl	$0, jafter(%rip)
	movq	jp(%rip), %rax
	movq	%rax, jbefore(%rip)
	movl	jfix(%rip), %eax
	movl	%eax, jbefore+8(%rip)
	cmpl	$0, prof_on(%rip)
	jne	3f
	cmpl	$0, cover_on(%rip)
	jne	3f
	cmpl	$0, opt_off(%rip)
	jne	3f
	movq	%rbx, %rdi
	call	opt_loop
	testl	%eax, %eax
	je	3f
	cmpl	$1, %eax
	je	1b
	movl	%edx, jafter(%rip)		/* and the usual one, for when it is not as it was supposed, or many calls are inside of each other */
	movq	jp(%rip), %rax
	movq	%rax, jbefore(%rip)
	movl	jfix(%rip), %eax
	movl	%eax, jbefore+8(%rip)
3:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$JLF+8, %rsp			/* 0.. what is sure  SLOTS jsp 8 jp 16 jrbp 24 jfix 28 jtmp 32 jbrk jcon 40 rbx */
	KEEP	0
	movq	jsp(%rip), %rax
	movq	%rax, SLOTS(%rsp)
	movq	jp(%rip), %rax
	movq	%rax, SLOTS+8(%rsp)
	movq	jrbp(%rip), %rax
	movq	%rax, SLOTS+16(%rsp)
	movl	jfix(%rip), %eax
	movl	%eax, SLOTS+24(%rsp)
	movl	jtmp(%rip), %eax
	movl	%eax, SLOTS+28(%rsp)
	movq	jbrk(%rip), %rax
	movq	%rax, SLOTS+32(%rsp)
	movq	%rbx, SLOTS+40(%rsp)
	movl	jlined(%rip), %eax
	movl	%eax, SLOTS+48(%rsp)
	movq	%rsp, jsp(%rip)
	movl	$1, jpure(%rip)
	movl	$1, jregion(%rip)
	movl	$0, jrets(%rip)
	leaq	jv(%rip), %r11
	movl	jn(%rip), %ecx			/* 0: a loop that has no end, in a function with no variables */
	jmp	11f
1:	movl	$0, 24(%r11)
	movl	$-1, 28(%r11)
	addq	$32, %r11
11:	decl	%ecx
	jns	1b
	movl	$1, jmul(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	juses
	leaq	jv(%rip), %r11			/* all that it uses are numbers */
	movl	jn(%rip), %ecx
	jmp	4f
2:	cmpl	$0, 24(%r11)
	je	3f
	movl	8(%r11), %eax
	cmpl	$1, %eax
	je	3f
	cmpl	$3, %eax
	je	3f
	cmpl	$4, %eax
	jne	jno
3:	addq	$32, %r11
4:	decl	%ecx
	jns	2b
	call	jregions			/* the four that it uses most */
	movl	jregs(%rip), %ebp
	xorl	%r14d, %r14d			/* what was in those registers, and in r12 always */
	leaq	jr_save(%rip), %r15
4:	movl	$8, %edi
	call	jnew
	movl	%eax, (%r15,%r14,4)
	movl	%r14d, %edi
	movl	$0x89, %esi
	call	jrframe
	incl	%r14d
	cmpl	$4, %r14d
	jb	4b
	movl	$-1, %r12d			/* the variables: the one that goes to r12 is the last */
	xorl	%r14d, %r14d
5:	cmpl	jn(%rip), %r14d
	jge	7f
	movl	%r14d, %eax
	SLOT
	cmpl	$0, 24(%r11)
	je	6f
	cmpl	$-1, 28(%r11)
	jne	51f
	movq	%r11, %r13
	movl	$8, %edi
	call	jnew
	movl	%eax, 28(%r13)
	movq	%r13, %r11
51:	testl	$1, 12(%r11)
	jne	52f
	cmpq	$0, 16(%r11)			/* of a loop inside */
	jne	6f
	movl	$8, %edi			/* not bound yet: was it, afterwards? */
	call	jnew
	leaq	jbyte(%rip), %rdx
	movl	%eax, (%rdx,%r14,4)
	movq	%rax, %rsi
	JM	0xc7, 0, W
	xorl	%eax, %eax
	call	je4
	jmp	6f
52:	cmpl	$12, 28(%r11)
	jne	53f
	movl	%r14d, %r12d
	jmp	6f
53:	movl	%r14d, %eax
	call	jrload
6:	incl	%r14d
	jmp	5b
7:	testl	%r12d, %r12d
	js	71f
	movl	%r12d, %eax
	call	jrload
71:	movl	$-1, jlined(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	jstmts
	movl	$0, jpure(%rip)
	movl	$0, jregion(%rip)
	BACK	0
	call	jrback				/* and back */
	movl	jrets(%rip), %r12d
	testl	%r12d, %r12d
	je	8f
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r12d, %edi
	call	jhere
	call	jrback
	xorl	%esi, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r13d, %edi
	call	jhere
8:	movl	$1, %eax
	movl	$-1, jlined(%rip)
	jmp	9f
jfastloop_no:
	movl	$0, jpure(%rip)
	movl	$0, jregion(%rip)
	BACK	0
	movq	SLOTS+8(%rsp), %rax
	movq	%rax, jp(%rip)
	movl	SLOTS+24(%rsp), %eax
	movl	%eax, jfix(%rip)
	movl	SLOTS+48(%rsp), %eax
	movl	%eax, jlined(%rip)
	xorl	%eax, %eax
9:	movl	SLOTS+28(%rsp), %ecx
	movl	%ecx, jtmp(%rip)
	movq	SLOTS+32(%rsp), %rcx
	movq	%rcx, jbrk(%rip)
	movq	SLOTS+16(%rsp), %rcx
	movq	%rcx, jrbp(%rip)
	movq	SLOTS(%rsp), %rcx
	movq	%rcx, jsp(%rip)
	addq	$JLF+8, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	cmpl	$0, jafter(%rip)
	je	1f
	testl	%eax, %eax
	je	2f
	movl	jafter(%rip), %edi
	call	jhere
	movl	$1, %eax
1:	ret
2:	movq	jbefore(%rip), %rcx		/* it is a loop like any other: who called us makes it, and then the label edx */
	movq	%rcx, jp(%rip)
	movl	jbefore+8(%rip), %ecx
	movl	%ecx, jfix(%rip)
	movl	jafter(%rip), %edx
	movl	$2, %eax
	ret
	.local	jafter, jbefore
	.comm	jafter, 4, 4
	.comm	jbefore, 16, 8
	.local	jbyte, jr_save
	.comm	jr_save, 16, 4
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
jbyte:	.skip	4*SLOTS				/* for a variable that a fast loop binds: the place that says that it did */
	.popsection

/* the register number edi (of jr_n) to its place in jr_save (esi 0x89) or from there (0x8b) */
	.type	jrframe, @function
jrframe:
	leaq	jr_n(%rip), %rdx
	movslq	%edi, %rdi
	movzbl	(%rdx,%rdi), %ecx
	movq	jp(%rip), %r11
	movb	$0x48, (%r11)
	testb	$8, %cl
	je	1f
	movb	$0x4c, (%r11)
1:	movb	%sil, 1(%r11)
	andl	$7, %ecx
	leal	0x85(,%rcx,8), %ecx
	movb	%cl, 2(%r11)
	leaq	jr_save(%rip), %rdx
	movl	(%rdx,%rdi,4), %ecx
	movl	%ecx, 3(%r11)
	addq	$7, jp(%rip)
	ret
/* the variable eax, from the env stack to where the loop has it */
	.type	jrload, @function
jrload:
	pushq	%rbx
	movl	%eax, %ebx
	SLOT
	addq	$8, %rsi
	JM	0x8b, 0, W
	movl	%ebx, %eax
	SLOT
	movslq	28(%r11), %rsi
	call	jrplace
	JM	0x89, 0, W
	popq	%rbx
	ret
jrplace:	testq	%rsi, %rsi
	jl	1f
	movabsq	$REGP, %rcx
	addq	%rcx, %rsi
1:	ret
/* all of them to the env stack, and the registers as they were */
	.type	jrback, @function
jrback:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	EM	0x48,0x8b,0x95			/* mov rdx, r12 as it was */
	movl	4+jr_save(%rip), %eax
	call	je4
	xorl	%ebx, %ebx
1:	cmpl	jn(%rip), %ebx
	jge	5f
	movl	%ebx, %eax
	SLOT
	cmpl	$0, 24(%r11)
	je	4f
	movq	%r11, %r12
	xorl	%r13d, %r13d
	testl	$1, 12(%r11)
	jne	2f
	cmpq	$0, 16(%r11)
	jne	4f
	leaq	jbyte(%rip), %rdx
	movslq	(%rdx,%rbx,4), %rsi
	JM	0x80, 7
	EM	0
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	PTR	(%r12), 0xb8			/* it has a name now */
	EM	0x48,0x89,0x82
	imull	$48, %ebx, %eax
	call	je4
	EM	0xc7,0x82
	imull	$48, %ebx, %eax
	addl	$8, %eax
	call	je4
	movl	8(%r12), %eax
	cmpl	$4, %eax
	jne	21f
	incl	%eax
21:	call	je4
2:	movslq	28(%r12), %rsi
	call	jrplace
	JM	0x8b, 0, W
	EM	0x48,0x89,0x82
	imull	$48, %ebx, %eax
	addl	$16, %eax
	call	je4
	testl	%r13d, %r13d
	je	4f
	movl	%r13d, %edi
	call	jhere
4:	incl	%ebx
	jmp	1b
5:	xorl	%ebx, %ebx
6:	movl	%ebx, %edi
	movl	$0x8b, %esi
	call	jrframe
	incl	%ebx
	cmpl	$4, %ebx
	jb	6b
	popq	%r13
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

/* ---- what is not a number ----------------------------------------------------------------------------------------------- */

/* room that nobody collects and that goes into an image: rdi bytes > rax, zeros */
	.type	jalloc, @function
	.globl	jalloc, jplain
jalloc:
	pushq	%rbx
	movq	%rdi, %rbx
	cmpl	$0, gc_on(%rip)
	jne	1f
	call	aalloc
	jmp	2f
1:	call	malloc@PLT
2:	movq	%rax, %rdi
	movq	%rbx, %rcx
	movq	%rax, %rbx
	xorl	%eax, %eax
	rep stosb
	movq	%rbx, %rax
	popq	%rbx
	ret

/* rdi a name with a dot > rax what is before the last one, 0 when it has none. The last one asked is kept */
	.type	jprefix, @function
jprefix:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpq	jpre_of(%rip), %rdi
	jne	1f
	movq	jpre_is(%rip), %rax
	jmp	9f
1:	movl	$'.', %esi
	call	strrchr@PLT
	testq	%rax, %rax
	je	2f
	subq	%rbx, %rax
	movq	%rax, %r12
	leaq	1(%rax), %rdi
	call	jalloc
	movq	%rax, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rcx
	rep movsb
2:	movq	%rbx, jpre_of(%rip)
	movq	%rax, jpre_is(%rip)
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.local	jpre_of, jpre_is
	.comm	jpre_of, 8, 8
	.comm	jpre_is, 8, 8

/* the names that a pattern binds, in the order in which nat_match finds them. rdi a pattern, esi 0: only count them  1: new variables
 * 2: they are seen from here on  3: not any more  > eax how many. Each is known by its place in the pattern */
	.type	jpat, @function
jpat:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	.Ljp_rec
	cmpl	$15, %eax
	jne	.Ljp_out
1:	cmpl	40(%rbx), %r13d			/* Name(a, 1, Other(b)) */
	jge	.Ljp_out
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %r15
	movl	(%r15), %eax
	cmpl	$2, %eax
	je	2f
	cmpl	$14, %eax
	jb	3f
	movq	%r15, %rdi
	movl	%r12d, %esi
	call	jpat
	addl	%eax, %r14d
	jmp	3f
2:	movq	16(%r15), %rdi
	movq	%r15, %rsi
	call	.Ljp_one
3:	incl	%r13d
	jmp	1b
.Ljp_rec:
4:	cmpl	40(%rbx), %r13d			/* T{x: a, y: 1} */
	jge	.Ljp_out
	movq	32(%rbx), %rsi
	leaq	(%rsi,%r13,8), %rsi
	movq	(%rsi), %rdi
	cmpb	$'#', (%rdi)
	je	5f
	call	.Ljp_one
5:	incl	%r13d
	jmp	4b
.Ljp_out:
	movl	%r14d, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljp_one:					/* rdi the name, rsi who it is */
	cmpw	$'_', (%rdi)
	je	9f
	incl	%r14d
	testl	%r12d, %r12d
	je	9f
	cmpl	$1, %r12d
	jne	6f
	xorl	%edx, %edx
	call	jadd
	SLOT
	movl	$6, 8(%r11)
	ret
6:	movq	%rsi, %rdi
	call	jloopv
	SLOT
	orl	$2, 12(%r11)
	cmpl	$2, %r12d
	je	9f
	andl	$-4, 12(%r11)
9:	ret

/* the values that the pattern rdi found are at the place rsi, one after another: to their variables, after edx of them > eax with these */
	.type	jpatset, @function
jpatset:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r14d
	xorl	%r13d, %r13d
1:	cmpl	40(%rbx), %r13d
	jge	9f
	cmpl	$14, (%rbx)
	je	4f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %r15
	movl	(%r15), %eax
	cmpl	$2, %eax
	je	2f
	cmpl	$14, %eax
	jb	3f
	movq	%r15, %rdi
	movq	%r12, %rsi
	movl	%r14d, %edx
	call	jpatset
	movl	%eax, %r14d
	jmp	3f
4:	movq	32(%rbx), %rax
	leaq	(%rax,%r13,8), %r15
	movq	(%r15), %rdx
	cmpb	$'#', (%rdx)
	je	3f
	jmp	5f
2:	movq	16(%r15), %rdx
5:	cmpw	$'_', (%rdx)
	je	3f
	pushq	%rdx
	pushq	%rdx
	movq	%r15, %rdi
	call	jloopv
	movl	%eax, %r15d
	SLOT
	orl	$3, 12(%r11)
	imulq	$40, %r14, %rdi
	addq	%r12, %rdi
	call	jcopy
	popq	%rdx
	popq	%rdx
	movl	%r15d, %eax
	call	jname
	incl	%r14d
3:	incl	%r13d
	jmp	1b
9:	movl	%r14d, %eax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* and those of the pattern rdi have no name again */
	.type	jpatend, @function
jpatend:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	xorl	%r12d, %r12d
1:	cmpl	40(%rbx), %r12d
	jge	9f
	cmpl	$14, (%rbx)
	je	4f
	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movl	(%rdi), %eax
	cmpl	$2, %eax
	je	2f
	cmpl	$14, %eax
	jb	3f
	call	jpatend
	jmp	3f
4:	movq	32(%rbx), %rax
	leaq	(%rax,%r12,8), %rdi
	movq	(%rdi), %rdx
	cmpb	$'#', (%rdx)
	je	3f
	jmp	5f
2:	movq	16(%rdi), %rdx
5:	cmpw	$'_', (%rdx)
	je	3f
	call	jloopv
	leaq	jdead(%rip), %rdx
	call	jname
3:	incl	%r12d
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- closures: |x| ... is a function whose first parameters are the variables of ours that it names. 128 bytes, as a function of the
 * program, and  96 how many variables  104 which  112 its code ---- */

/* rdi a name that a closure uses: is it a variable of ours? Then it takes it along, once */
	.type	jcap, @function
jcap:
	pushq	%rbx
	movq	%rdi, %rbx
	call	jslot
	testl	%eax, %eax
	jns	1f
	movq	%rbx, %rdi
	call	jprefix
	testq	%rax, %rax
	je	9f
	movq	%rax, %rdi
	call	jslot
	testl	%eax, %eax
	js	9f
1:	leaq	jcaps(%rip), %rdx
	movslq	jncap(%rip), %rcx
	movq	%rcx, %rsi
2:	decq	%rcx
	js	3f
	cmpl	%eax, (%rdx,%rcx,4)
	jne	2b
	jmp	9f
3:	movl	%eax, (%rdx,%rsi,4)
	incl	jncap(%rip)
9:	popq	%rbx
	ret
/* the expression rdi */
	.type	jfree, @function
jfree:
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$2, %eax
	jne	1f
	movq	16(%rbx), %rdi
	call	jcap
	jmp	8f
1:	cmpl	$3, %eax
	jne	2f
	movq	24(%rbx), %rdi
	call	jcap
	jmp	5f
2:	cmpl	$4, %eax
	je	3f
	cmpl	$5, %eax
	jne	4f
3:	movq	56(%rbx), %rdi
	call	jfree
	jmp	6f
4:	cmpl	$10, %eax
	je	5f
	cmpl	$11, %eax
	je	6f
	cmpl	$15, %eax
	je	3b
	cmpl	$7, %eax
	je	7f
	cmpl	$12, %eax
	je	10f
	cmpl	$13, %eax
	jne	8f
	movq	48(%rbx), %rdi
	call	jfree
5:	movslq	40(%rbx), %r12
	movq	32(%rbx), %r13
51:	decq	%r12
	js	8f
	movq	(%r13,%r12,8), %rdi
	call	jfree
	jmp	51b
6:	movq	48(%rbx), %rdi
	call	jfree
	jmp	8f
7:	movslq	80(%rbx), %r12
	movq	72(%rbx), %r13
	jmp	51b
10:	movq	48(%rbx), %rdi
	call	jfree
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jfrees
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
/* the statements rdi, esi of them */
	.type	jfrees, @function
jfrees:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$2, %eax
	jne	2f
	movq	8(%rbx), %rdi
	call	jcap
	jmp	3f
2:	cmpl	$3, %eax
	ja	4f
3:	movq	16(%rbx), %rdi
	call	jfree
	jmp	8f
4:	cmpl	$8, %eax
	jae	8f
	cmpl	$7, %eax
	je	6f
	movq	24(%rbx), %rdi
	call	jfree
	movl	(%rbx), %eax
	cmpl	$5, %eax
	je	7f
	cmpl	$6, %eax
	je	5f
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	jfrees
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	call	jfrees
	jmp	8f
5:	movslq	104(%rbx), %r13
51:	decq	%r13
	js	8f
	movq	88(%rbx), %rax
	movq	96(%rbx), %rcx
	movq	(%rax,%r13,8), %rdi
	movl	(%rcx,%r13,4), %esi
	call	jfrees
	jmp	51b
6:	movq	120(%rbx), %rdi
	call	jfree
7:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	jfrees
8:	subq	$-128, %rbx
	jmp	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the closure rdi > rax what it is. Its code is made after that of who has it */
	.type	jclos, @function
jclos:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	$0, jncap(%rip)
	call	jfree
	movl	$144, %edi
	call	jalloc
	movq	%rax, %r12
	movq	jclosures(%rip), %rcx		/* 120 the one before it, 128 its code while there is a budget (nat_task) */
	movq	%rcx, 120(%rax)
	movq	%rax, jclosures(%rip)
	movq	jfn(%rip), %rcx
	movq	(%rcx), %rax
	movq	%rax, (%r12)
	movq	8(%rcx), %rax
	movq	%rax, 8(%r12)
	movl	$6, 36(%r12)
	movslq	jncap(%rip), %r13
	movl	%r13d, 96(%r12)
	leaq	8(,%r13,4), %rdi
	call	jalloc
	movq	%rax, 104(%r12)
	movq	%rax, %rdi
	leaq	jcaps(%rip), %rsi
	movq	%r13, %rcx
	rep movsl
	movl	8(%rbx), %edi
	addl	%r13d, %edi
	movl	%edi, 32(%r12)
	incl	%edi
	shll	$4, %edi
	call	jalloc
	movq	%rax, 24(%r12)
	movq	%rax, %r14
	xorl	%r15d, %r15d
1:	cmpl	%r13d, %r15d
	jge	3f
	movq	104(%r12), %rax
	movl	(%rax,%r15,4), %eax
	SLOT
	movq	(%r11), %rax
	movq	%rax, (%r14)
	movl	$6, 8(%r14)
	testl	$1, 12(%r11)
	jne	2f
	movl	$1, 12(%r14)			/* it may not be bound when the closure is made */
	jmp	21f
2:	movl	8(%r11), %eax
	cmpl	$5, %eax
	jae	22f
	movl	%eax, 8(%r14)
	jmp	21f
22:	movq	104(%r12), %rax
	movl	(%rax,%r15,4), %eax
	call	junpack
21:	addq	$16, %r14
	incl	%r15d
	jmp	1b
3:	xorl	%r15d, %r15d
	movq	16(%rbx), %rsi
4:	cmpl	8(%rbx), %r15d
	jge	5f
	movq	(%rsi,%r15,8), %rax
	movq	%rax, (%r14)
	movl	$6, 8(%r14)
	addq	$16, %r14
	incl	%r15d
	jmp	4b
5:	movq	32(%rbx), %rax
	movl	40(%rbx), %ecx
	cmpq	$0, 48(%rbx)
	je	6f
	movl	$128, %edi			/* |x| e  is  |x| {^e} */
	call	jalloc
	movl	$3, (%rax)
	movl	jline(%rip), %ecx
	movl	%ecx, 4(%rax)
	movq	48(%rbx), %rcx
	movq	%rcx, 16(%rax)
	movl	$1, %ecx
6:	movq	%rax, 80(%r12)
	movl	%ecx, 88(%r12)
	movl	jnpend(%rip), %eax
	cmpl	$JPEND, %eax
	jae	jno
	incl	jnpend(%rip)
	leaq	jpend(%rip), %rcx
	movq	%r12, (%rcx,%rax,8)
	movq	%r12, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.set	JPEND, 4096
	.local	jncap, jnpend, jgeneric, jret
	.comm	jncap, 4, 4
	.comm	jnpend, 4, 4				/* closures whose code is not made yet */
	.comm	code_upto, 8, 8
	.comm	jline, 4, 4
	.local	jregion, jrets, jself
	.comm	jlined, 4, 4
	.local	jone
	.comm	jone, 4, 4
	.comm	jregion, 4, 4
	.comm	jrets, 4, 4
	.comm	jself, 8, 8
	.comm	jtailgo, 4, 4				/* where a last call to itself goes on (#1015) */
	.comm	jplain, 4, 4				/* 1: a function of the program, that has its row in the tables  0: a loose one  -1: a closure */
	.comm	jgeneric, 4, 4				/* 1: nothing is known of what comes in: for arguments that are not what it says */
	.comm	jret, 4, 4				/* the variable `ret` of @post */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
jcaps:	.skip	4*SLOTS
jpend:	.skip	8*JPEND
	.popsection

/* rdi a function > rax its code; and that of the closures inside of it */
	.type	jcompile, @function
jcompile:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	jplain(%rip), %r12d
	call	jcompile1
	movq	%rax, %rbx
	movq	jp(%rip), %rax
	movq	%rax, code_upto(%rip)		/* #1010: where this function ends, before its closures */
	movl	$-1, jplain(%rip)
1:	movl	jnpend(%rip), %eax
	decl	%eax
	js	2f
	movl	%eax, jnpend(%rip)
	leaq	jpend(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	movq	%rdi, (%rsp)
	call	jcompile1
	movq	(%rsp), %rdi
	movq	%rax, 112(%rdi)
	jmp	1b
2:	movl	%r12d, jplain(%rip)
	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* rdi a function of the program, or a closure > rax its code */
	.type	jcompile1, @function
jcompile1:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsp, jsp(%rip)
	movq	%rsp, jsp_all(%rip)
	movq	%rbp, jrbp(%rip)
	call	opt_ask
	movq	jp(%rip), %r12
	leaq	jgtab(%rip), %rdi
	movl	$256, %ecx
	xorl	%eax, %eax
	rep stosq
	movl	%eax, jwants(%rip)
	movl	%eax, jgdeep(%rip)
	movq	%rax, jmfn(%rip)
	movq	%rax, jgv(%rip)
	leaq	jltab(%rip), %rdi
	movl	$256*2, %ecx
	rep stosq
	movq	(%rbx), %rax			/* names are looked for from its module */
	movq	%rax, chk_mod(%rip)
	movq	%rbx, jfn(%rip)
	xorl	%eax, %eax
	movl	%eax, jn(%rip)
	movl	%eax, jpass(%rip)
	movl	%eax, jfix(%rip)
	movq	%rax, jway(%rip)
	movl	%eax, jpure(%rip)
	movl	$1, jlab(%rip)
	leaq	jpk(%rip), %rdi
	movl	$SLOTS/8, %ecx
	rep stosq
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
11:	cmpl	$0, jgeneric(%rip)
	je	12f
	movl	$6, %r14d
12:	movl	%r14d, 8(%r11)
	cmpl	$-1, jplain(%rip)		/* a list that it only reads may come with its numbers together */
	je	13f
	movq	%rbx, %rdi
	movl	%r13d, %esi
	call	jreads
	pushq	%rax
	pushq	%rax
	movq	%rbx, %rdi
	movl	%r13d, %esi
	call	jmoves
	popq	%rcx
	popq	%rcx
	orl	%ecx, %eax
	leaq	jpk(%rip), %rcx
	movslq	%r13d, %rdx
	movb	%al, (%rcx,%rdx)
13:	incl	%r13d
	jmp	1b
2:	cmpl	$0, opt_off(%rip)
	jne	21f
	movq	%rbx, %rdi
	call	recs_fn
21:	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jwalk
	movl	$1, jpass(%rip)
3:	movl	$0, jchg(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jwalk
	cmpl	$0, jchg(%rip)
	jne	3b
	cmpq	$0, 56(%rbx)
	je	31f
	leaq	n_ret(%rip), %rdi		/* `ret`, for @post */
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	jadd
	movl	%eax, jret(%rip)
31:	leaq	jv+8(%rip), %rcx		/* what nobody knows is anything */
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
	cmpl	$1, jplain(%rip)
	jne	.Ljc_usual
	movq	%rbx, %rdi			/* the fast way in, when it can have one */
	call	jsign
	testl	%eax, %eax
	je	.Ljc_usual
	leaq	nat_slowly(%rip), %rax
	movq	%rax, jway(%rip)
	cmpl	$0, jlast(%rip)
	jne	.Ljc_usual
	movl	dbg_on(%rip), %eax
	orl	prof_on(%rip), %eax
	orl	cover_on(%rip), %eax
	orl	opt_off(%rip), %eax
	orb	72(%rbx), %al
	jne	.Ljc_usual
	movq	48(%rbx), %rax
	orq	56(%rbx), %rax
	jne	.Ljc_usual
	call	jquickly
	testq	%rax, %rax
	je	.Ljc_usual
	movq	%rax, jway(%rip)
	movq	%rbx, %rdi
	movq	%rax, %rsi
	call	opt_fn
	testq	%rax, %rax
	je	32f
	movq	%rax, jway(%rip)
	call	jlink
32:	movl	$0, jfix(%rip)
	movl	$1, jlab(%rip)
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
	cmpl	$0, nat_checks(%rip)
	je	1f
	leaq	jmade(%rip), %rdi
	movl	$SLOTS/8, %ecx
	xorl	%eax, %eax
	rep stosq
1:
	/* in */
	EM	0x55,0x48,0x89,0xe5,0x41,0x54,0x41,0x55,0x53,0x52,0x48,0x81,0xec
	movq	jp(%rip), %r14
	call	je4
	cmpl	$2, 36(%rbx)
	je	11f
	cmpl	$5, 36(%rbx)
	jb	1f
11:	EM	0x81,0xe1,0,0,0,0x80,0x89,0x4d,0xdc	/* does who calls take numbers of 8 bytes? and ecx,1<<31; mov [rbp-36],ecx */
1:	EM	0x48,0x89,0xfb,0xb8
	movl	jn(%rip), %eax
	call	je4
	leaq	nat_enter(%rip), %rdi
	leaq	nat_enter_any(%rip), %rax
	cmpl	$0, jgeneric(%rip)
	cmovne	%rax, %rdi
	call	jcallq
	EM	0x89,0x4d,0xd8,0x85,0xc0	/* mov [rbp-40],ecx; test eax,eax */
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
	xorl	%r13d, %r13d			/* a closure: what was not bound when it was made has no name */
71:	cmpl	32(%rbx), %r13d
	jge	74f
	movslq	%r13d, %rax
	shlq	$4, %rax
	addq	24(%rbx), %rax
	cmpl	$-1, jplain(%rip)
	jne	74f
	cmpl	$0, 12(%rax)
	je	73f
	movl	%r13d, %eax
	SLOT
	movl	$2, 12(%r11)
	JM	0x81, 7
	movl	$NOTYET, %eax
	call	je4
	call	jnewl
	pushq	%rax
	pushq	%rax
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	movl	%r13d, %eax
	leaq	jdead(%rip), %rdx
	call	jname
	popq	%rdi
	popq	%rdi
	call	jhere
73:	incl	%r13d
	jmp	71b
74:	cmpl	$0, prof_on(%rip)
	je	75f
	PTR	%rbx, 0xbf
	CALLS	nat_prof
75:	cmpl	$0, 88(%rbx)			/* contracts are at the line of the first statement */
	jle	76f
	movq	80(%rbx), %rax
	movl	4(%rax), %eax
	call	code_mark
	EM	0x41,0xc7,0x45,0x00
	movq	80(%rbx), %rax
	movl	4(%rax), %eax
	call	je4
76:	movq	48(%rbx), %rdi
	leaq	nat_pre(%rip), %rsi
	call	jholds
	cmpb	$0, 72(%rbx)
	je	77f
	PTR	64(%rbx), 0xbf
	PTR	8(%rbx), 0xbe
	CALLS	nat_fuelset
77:	call	jnewl
	movl	%eax, jtailgo(%rip)
	movl	%eax, %edi
	call	jhere
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jstmts
	/* out */
	xorl	%edi, %edi
	call	jhere
	cmpq	$0, 56(%rbx)
	je	79f
	leaq	jv+12(%rip), %rcx		/* it comes from anywhere: only its arguments are sure */
	xorl	%edx, %edx
78:	cmpl	32(%rbx), %edx
	jl	781f
	cmpl	jn(%rip), %edx
	jge	782f
	andl	$-2, (%rcx)
781:	addq	$32, %rcx
	incl	%edx
	jmp	78b
782:	movl	jret(%rip), %eax
	SLOT
	movl	$3, 12(%r11)
	movq	$RET, %rdi
	call	jcopy
	movl	jret(%rip), %eax
	leaq	n_ret(%rip), %rdx
	call	jname
	movq	56(%rbx), %rdi
	leaq	nat_post(%rip), %rsi
	call	jholds
79:	xorl	%r13d, %r13d			/* its lists of numbers that nobody else knows are free: the next call finds that memory in the processor */
791:	cmpl	jn(%rip), %r13d
	jge	793f
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%r13)
	je	792f
	movl	%r13d, %eax
	SLOT
	JM	0x8d, 7, W
	movl	%r13d, %eax
	shlq	$5, %rax
	leaq	jv(%rip), %rcx
	movq	(%rcx,%rax), %rcx
	PTR	%rcx, 0xbe
	CALLS	nat_drop
792:	incl	%r13d
	jmp	791b
793:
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
	leaq	call_depth(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r13d
	movl	%r13d, %edi
	call	jhere
	EM	0x48,0x89,0xd8,0x48,0x8d,0x65,0xe8,0x5b,0x41,0x5d,0x41,0x5c,0x5d,0xc3
	/* the arguments are not what it says */
	movl	%r15d, %edi
	call	jhere
	EM	0x48,0x89,0xdf,0x48,0x8b,0x55,0xe0,0xb9
	movl	32(%rbx), %eax
	call	je4
	PTR	%rbx, 0xbe
	CALLS	nat_loose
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
	cmpl	$0, opt_on(%rip)
	jne	opt_no
	cmpl	$0, jregion(%rip)
	jne	jfastloop_no
	cmpl	$0, jpure(%rip)
	jne	jquickly_no
	movq	jfn(%rip), %rcx
	movq	(%rcx), %rsi
	movq	8(%rcx), %rdx
	leaq	n_big(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
10:	movq	%rax, jno_v(%rip)
	movq	$0, chk_mod(%rip)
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
	cmpl	$1, jplain(%rip)
	jne	1f
	subq	fns(%rip), %rax
	shrq	$5, %rax
	imull	$0xaaaaaaab, %eax, %eax
	movq	jfast(%rip), %rdx
	movq	%rcx, (%rdx,%rax,8)
1:	movq	jno_v(%rip), %rax
	ret

/* the contract rdi (0 none) has to be true, or what is made goes to rsi with the name of the function rbx */
	.type	jholds, @function
jholds:
	testq	%rdi, %rdi
	je	9f
	pushq	%r12
	pushq	%r13
	pushq	jtmp(%rip)
	movq	%rdi, %r12
	movq	%rsi, %r13
	movl	$40, %edi
	call	jnew
	movq	%r12, %rdi
	movq	%rax, %rsi
	movq	%rax, %r12
	call	jval
	movq	%r12, %rsi
	JM	0x8d, 7, W
	CALLS	nat_truth
	EM	0x48,0x85,0xc0
	call	jnewl
	movl	%eax, %r12d
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	PTR	8(%rbx), 0xbf
	movq	%r13, %rdi
	call	jcallq
	movl	%r12d, %edi
	call	jhere
	popq	%rax
	movl	%eax, jtmp(%rip)
	popq	%r13
	popq	%r12
9:	ret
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
	movq	%rbx, jself(%rip)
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
	call	jregions
	jmp	7f
	.section .rodata
jr_n:	.byte	3, 12, 14, 15
jr_push: .byte	0x53,0x90, 0x41,0x54, 0x41,0x56, 0x41,0x57
jr_pop:	.byte	0x5b,0x90, 0x41,0x5c, 0x41,0x5e, 0x41,0x5f
	.text
7:	movl	jregs(%rip), %eax		/* those are kept under rbp; then the other variables */
	leal	(,%rax,8), %eax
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
9:	EM	0x55,0x48,0x89,0xe5
	leaq	jr_push(%rip), %rsi
	call	jr_all
	EM	0x48,0x81,0xec
	movq	jp(%rip), %r15
	call	je4
	/* r13 is the line of who calls, and ours is the next one. call_depth is not written: nat_sync says it when somebody asks */
	EM	0x44,0x3b,0x2c,0x25		/* cmp r13d,[nat_lim]; jae */
	leaq	nat_lim(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, %r14d
	movl	%eax, %esi
	movl	$3, %eax
	call	jjump
	EM	0x4d,0x8d,0x6d,4		/* lea r13,[r13+4] */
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
	movq	80(%rbx), %rsi
	movl	4(%rsi), %eax
	movl	%eax, jline(%rip)
	movl	88(%rbx), %edx
	xorl	%edi, %edi
	call	jwrites1
	xorl	$1, %eax
	movl	%eax, jone(%rip)
	call	jnewl
	movl	%eax, jtailgo(%rip)
	movl	%eax, %edi
	call	jhere
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	jstmts
	movslq	jfix(%rip), %rcx		/* the last thing is a jump to here, and nobody else comes to its end */
	decq	%rcx
	js	121f
	leaq	jfixs(%rip), %rdx
	cmpl	$0, 4(%rdx,%rcx,8)
	jne	121f
	movq	jp(%rip), %rax
	subq	jb(%rip), %rax
	subl	(%rdx,%rcx,8), %eax
	cmpl	$4, %eax
	jne	121f
	cmpl	$-1, jlined(%rip)
	je	121f
	subq	$5, jp(%rip)
	decl	jfix(%rip)
121:	xorl	%edi, %edi
	call	jhere
	EM	0x41,0x81,0xfd			/* cmp r13d, the line of who has none (deeper than there are) */
	leaq	jdummy(%rip), %rax
	call	je4
	call	jnewl
	movl	%eax, jdeep(%rip)
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	EM	0x4d,0x8d,0x6d,0xfc		/* lea r13,[r13-4] */
	call	jnewl
	movl	%eax, jdeep+4(%rip)
	movl	%eax, %edi
	call	jhere
	movl	jregs(%rip), %eax		/* lea rsp,[rbp-8*registers] */
	EM	0x48,0x8d,0x65
	negl	%eax
	shll	$3, %eax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	call	jr_back
	EM	0x5d,0xc3
	movl	jdeep(%rip), %edi
	call	jhere
	CALLS	nat_shallower
	movl	jdeep+4(%rip), %esi
	movl	$-1, %eax
	call	jjump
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
	leal	(,%rcx,8), %ecx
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
	movl	$0, jone(%rip)
	movl	$-1, jlined(%rip)
	movq	$0, jself(%rip)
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
	.local	jfrom, jway, jsp_all, jrbp, jdeep
	.comm	jdeep, 8, 4
	.comm	jrbp, 8, 8
	.comm	jfrom, 8, 8
	.comm	jway, 8, 8
	.comm	jsp_all, 8, 8

/* the variables that are used most (24) get a register (28), four of them at most; the others have -1 */
	.type	jregions, @function
jregions:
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
7:	ret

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

/* the first call of a function comes here: rdi rsi rdx ecx as for fn_call */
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
	call	nat_make
	movq	jtab(%rip), %rcx
	movq	(%rcx,%r12,8), %rax
	addq	$8, %rsp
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
	movl	$1, jplain(%rip)
	movq	%rbx, %rdi
	call	jcompile
	movq	jtab(%rip), %rcx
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
	subq	$336, %rsp			/* 0 the answer  40 how deep it said  48 the arguments  288 their numbers */
	movq	%rdi, 288(%rsp)
	movq	%rsi, 296(%rsp)
	movq	%rdx, 304(%rsp)
	movq	%rcx, 312(%rsp)
	movq	%r8, 320(%rsp)
	movq	%r9, 328(%rsp)
	movl	%eax, %r12d
	movl	call_depth(%rip), %eax
	movl	%eax, 40(%rsp)
	call	nat_sync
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
3:	movl	40(%rsp), %eax
	movl	%eax, call_depth(%rip)
	movq	8(%rsp), %rax
	leaq	-16(%rbp), %rsp
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret

/* the usual way into a function that is fast: eax its number, rdi rsi rdx ecx as for fn_call */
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
	jne	nat_loose1			/* not what it says it takes */
	addq	$16, %r8
	addq	$40, %r10
	jmp	1b
nat_loose1:
	movl	32(%rsi), %ecx
	jmp	nat_loose
2:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r10
	movl	call_depth(%rip), %ecx
	movl	$4096, %r13d
	cmpl	%r13d, %ecx
	cmova	%r13d, %ecx
	leaq	run_loc_arr(%rip), %r13
	leaq	(%r13,%rcx,4), %r13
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
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a fast call that is deep, or one of a program that counts its calls: r11 the function > r13 its line. Its arguments are not touched.
 * A fast function does not write call_depth, but the calls that have no line (more than 4095 deep) have to */
	.type	nat_deeper, @function
nat_deeper:
	leaq	jdummy(%rip), %rax
	cmpq	%rax, %r13
	je	1f
	leaq	run_loc_arr(%rip), %rax
	subq	%rax, %r13
	shrl	$2, %r13d
	leal	1(%r13), %eax
	cmpl	$4096, %eax
	jne	2f
	movl	call_depth(%rip), %r13d
	movl	%r13d, jstale(%rip)
	jmp	11f
1:	movl	call_depth(%rip), %eax
	incl	%eax
11:	movl	%eax, call_depth(%rip)
2:
	movl	sp_recl(%rip), %r13d
	testl	%r13d, %r13d
	jle	1f
	cmpl	%r13d, %eax
	jg	nat_deep1
1:	cmpq	stack_low(%rip), %rsp		/* without a limit of the program, it is that of the stack */
	jb	nat_deep1
	cmpl	$0, sp_qon(%rip)
	je	2f
	cmpl	$0, sp_quota(%rip)
	jle	nat_quota1
	decl	sp_quota(%rip)
2:	incl	sp_res(%rip)
	leaq	jdummy(%rip), %r13
	cmpl	$4095, %eax
	ja	3f
	leaq	run_fn_arr(%rip), %r13
	movq	%r11, (%r13,%rax,8)
	leaq	run_loc_arr(%rip), %r13
	leaq	(%r13,%rax,4), %r13
3:	ret
nat_quota1:
	call	nat_row
	jmp	nat_quota
nat_deep2:
	movl	%edi, %eax
	movq	%rsi, %r11
nat_deep1:
	call	nat_row
	jmp	nat_deep
nat_row:					/* the call r11, that is not made: it is where it begins */
	movl	%eax, call_depth(%rip)
	cmpl	$4095, %eax
	ja	1f
	leaq	run_fn_arr(%rip), %rcx
	movq	%r11, (%rcx,%rax,8)
	movq	80(%r11), %rdx
	movl	4(%rdx), %edx
	leaq	run_loc_arr(%rip), %rcx
	movl	%edx, (%rcx,%rax,4)
1:	ret
	.globl	jstale
	.comm	jstale, 4, 4
/* one without a line ends: r13 the line of who called it. rax is kept */
nat_shallower:
	pushq	%rax
	movl	call_depth(%rip), %eax
	decl	%eax
	movl	%eax, call_depth(%rip)
	cmpl	$4095, %eax
	ja	1f
	leaq	run_loc_arr(%rip), %r13
	leaq	(%r13,%rax,4), %r13
	movl	jstale(%rip), %eax
	movl	%eax, call_depth(%rip)
1:	popq	%rax
	ret
/* how deep we are, from r13: for what fast code calls. Only rax is lost */
nat_sync:
	leaq	jdummy(%rip), %rax
	cmpq	%rax, %r13
	je	1f
	movq	%r13, %rax
	subq	$run_loc_arr, %rax
	shrq	$2, %rax
	movl	%eax, call_depth(%rip)
1:	ret
	.data
	.balign	4
	.globl	nat_lim
nat_lim: .long	run_loc_arr+4*4095		/* the line of who has to ask before a call: from here on there are no lines and the stack is looked at; 0 when somebody set a limit or counts: then every call asks */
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

/* once */
	.globl	nat_boot
	.type	nat_boot, @function
nat_boot:
	pushq	%rbx
1:	cmpq	$0, jb(%rip)			/* it came with an image */
	jne	3f
	call	nat_room
	testl	%eax, %eax
	jne	nat_noroom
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
	leaq	(%rax,%rcx,8), %rax
	movq	%rax, jfast(%rip)
	leaq	(%rax,%rcx,8), %rax
	movq	%rax, jcnt(%rip)
	leaq	7(%rax,%rcx), %rax
	andq	$-8, %rax
	movq	%rax, jsyms(%rip)
	cmpl	$0, jnmn(%rip)		/* those of a program before this one */
	je	1f
	leaq	jnmtab(%rip), %rdi
	movl	$2048, %ecx
	xorl	%eax, %eax
	movl	%eax, jnmn(%rip)
	rep stosq
1:	movl	$JB, %eax
	movq	%rax, jb(%rip)
	movq	%rax, jp(%rip)
	xorl	%eax, %eax
	addq	$8, %rsp
	ret
9:	movl	$1, %eax
	addq	$8, %rsp
	ret

/* the code of the function rdi, for who only asks if it can be made (names.S) */
	.globl	nat_one
nat_one:
	pushq	%rdi
	call	nat_boot
	movl	$3, %esi
	call	nat_pages
	movl	$1, jplain(%rip)
	popq	%rdi
	jmp	jcompile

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
	movl	$1, opt_both(%rip)		/* it may go to another processor */
	movl	$3, %esi
	call	nat_pages
	movl	$1, jplain(%rip)
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	3f
	imulq	$96, %rbx, %rdi
	addq	fns(%rip), %rdi
	call	jcompile
	movq	jtab(%rip), %rcx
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
8:	jmp	nat_noroom
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* rdi the place for a function of C, rsi its name > rax its address; kept there when it has one */
	.type	nat_sym, @function
nat_sym:
	movl	call_depth(%rip), %eax
	pushq	%rax
	call	nat_sync
	call	nat_sym1
	popq	%rcx
	movl	%ecx, call_depth(%rip)
	ret
nat_sym1:
	pushq	%rbx
	movq	%rdi, %rbx
	xorl	%edi, %edi
	call	ffi_find
	movq	%rax, (%rbx)
	popq	%rbx
	ret
/* a function is called: rdi where its answer goes, rsi the function, rdx its arguments (40 bytes each), ecx how many */
	.globl	fn_call
	.type	fn_call, @function
fn_call:
	cmpl	$1, nat_state(%rip)
	jne	2f
	testq	%rdx, %rdx
	je	3f
1:	movq	%rsi, %rax
	subq	fns(%rip), %rax
	shrq	$5, %rax
	imull	$0xaaaaaaab, %eax, %eax
	movq	jtab(%rip), %r11
	jmp	*(%r11,%rax,8)
2:	pushq	%rdi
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
	jmp	fn_call
3:	cmpl	$0, 32(%rsi)			/* nobody gives it what it wants: main(x) */
	je	1b
	movq	%rsi, %r13
	xorl	%r15d, %r15d
	.globl	nat_badarity
nat_badarity:					/* r13 the function, r15d how many it got */
	andq	$-16, %rsp
	movq	8(%r13), %rsi
	movl	32(%r13), %edx
	movl	%r15d, %ecx
	leaq	n_arity(%rip), %rdi
	xorl	%eax, %eax
	call	die
nat_noroom:
	andq	$-16, %rsp
	leaq	n_noroom(%rip), %rdi
	xorl	%eax, %eax
	call	die

/* the functions of the program are others now: all of their code is made again */
	.globl	nat_again
nat_again:
	subq	$8, %rsp
	cmpq	$0, jb(%rip)
	je	1f
	movl	$JB, %edi
	movl	$JSIZE, %esi
	call	munmap@PLT
	movl	$JT, %edi
	movl	$JTSIZE, %esi
	call	munmap@PLT
	movq	$0, jb(%rip)
	movq	$0, jloose(%rip)
	movl	$0, nat_state(%rip)
1:	addq	$8, %rsp
	ret

/* ---- a budget (run_task, try_task) ----------------------------------------------------------------------------------------------------
 *
 * Who has none pays nothing: its code does not count. A task runs in a process of its own, and there the code of every function is made again, when it is
 * called, by jit.S alone and with a nat_step at each statement. It is made from the statements as they were written: recs.S writes them another way, so when
 * the program has a task it leaves a copy here before (task_kept). On Windows that process is this same one until the task ends (w_fork): nat_untask puts
 * all of it back. */
	.globl	nat_task, nat_untask, task_kept, jclosures, task_on, task_used, task_keep, task_left, task_fd
	.type	nat_task, @function
nat_task:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	cmpq	$0, jb(%rip)
	jne	1f
	call	nat_boot
1:	call	opt_ask
	movl	opt_off(%rip), %eax
	movl	%eax, task_off(%rip)
	movl	$1, opt_off(%rip)
	movl	$1, task_on(%rip)
	movq	jloose(%rip), %rax
	movq	%rax, task_loose(%rip)
	movq	$0, jloose(%rip)
	movslq	nfns(%rip), %rbx		/* both tables */
	movq	%rbx, %rdi
	shlq	$4, %rdi
	addq	$8, %rdi
	call	malloc@PLT
	movq	%rax, task_tab(%rip)
	movq	%rax, %rdi
	movq	jtab(%rip), %rsi
	leaq	(%rbx,%rbx), %rcx
	rep movsq
	movq	jtab(%rip), %rax
	movq	jfast(%rip), %rdx
	leaq	nat_first(%rip), %rcx
	leaq	nat_fast1(%rip), %rsi
2:	decq	%rbx
	js	3f
	movq	%rcx, (%rax,%rbx,8)
	movq	%rsi, (%rdx,%rbx,8)
	jmp	2b
3:	leaq	nat_clos1(%rip), %rcx
	movq	jclosures(%rip), %rax
4:	testq	%rax, %rax
	je	5f
	movq	112(%rax), %rdx
	movq	%rdx, 128(%rax)
	movq	%rcx, 112(%rax)
	movq	120(%rax), %rax
	jmp	4b
5:	call	task_turn
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.type	nat_untask, @function
nat_untask:
	pushq	%rbx
	movl	$0, task_on(%rip)
	movl	task_off(%rip), %eax
	movl	%eax, opt_off(%rip)
	movq	task_loose(%rip), %rax
	movq	%rax, jloose(%rip)
	movslq	nfns(%rip), %rcx
	addq	%rcx, %rcx
	movq	task_tab(%rip), %rsi
	movq	jtab(%rip), %rdi
	rep movsq
	movq	task_tab(%rip), %rdi
	call	free@PLT
	movq	jclosures(%rip), %rax
1:	testq	%rax, %rax
	je	2f
	movq	128(%rax), %rdx
	testq	%rdx, %rdx			/* 0: made in the task, nobody has it */
	je	11f
	movq	%rdx, 112(%rax)
11:	movq	120(%rax), %rax
	jmp	1b
2:	call	task_turn
	popq	%rbx
	ret
/* the statements of each function and those that were kept change places */
task_turn:
	movq	task_kept(%rip), %rsi
	testq	%rsi, %rsi
	je	9f
	movslq	nfns(%rip), %rcx
	movq	fns(%rip), %rdi
1:	decq	%rcx
	js	9f
	movq	(%rsi,%rcx,8), %rax
	testq	%rax, %rax
	je	1b
	imulq	$96, %rcx, %rdx
	xchgq	80(%rdi,%rdx), %rax
	movq	%rax, (%rsi,%rcx,8)
	jmp	1b
9:	ret
/* recs.S is about to change the function rdi */
task_keep:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpq	$0, task_kept(%rip)
	jne	1f
	movslq	nfns(%rip), %rdi
	leaq	8(,%rdi,8), %rdi
	call	jalloc
	movq	%rax, task_kept(%rip)
1:	movq	%rbx, %rax
	call	jindex
	movl	%eax, %r12d
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	rcopys
	movq	task_kept(%rip), %rcx
	movq	%rax, (%rcx,%r12,8)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* the first call of a closure in a task: rsi it, and the rest as for fn_call */
	.type	nat_clos1, @function
nat_clos1:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%rcx
	subq	$8, %rsp
	movl	$3, %esi
	call	nat_pages
	movl	$-1, jplain(%rip)
	movq	24(%rsp), %rdi
	call	jcompile
	movq	24(%rsp), %rdi
	movq	%rax, 112(%rdi)
	movl	$5, %esi
	call	nat_pages
	addq	$8, %rsp
	popq	%rcx
	popq	%rdx
	popq	%rsi
	popq	%rdi
	jmp	*112(%rsi)
/* main has a budget, LYN_STEPS (native.S): there is nobody who waits, so the end of it is an error as any other */
	.globl	task_begin, task_steps, task_main
task_begin:
	subq	$8, %rsp
	movq	task_steps(%rip), %rax
	movq	%rax, task_left(%rip)
	movl	$1, task_main(%rip)
	call	nat_task
	addq	$8, %rsp
	ret
/* one step of who has a budget. When there are no more, who waits for it is told (sp_task), and this process ends */
nat_step:
	decq	task_left(%rip)
	js	1f
	ret
1:	andq	$-16, %rsp
	cmpl	$0, task_main(%rip)
	je	1f
	leaq	n_stepsover(%rip), %rdi
	movq	task_steps(%rip), %rsi
	xorl	%eax, %eax
	call	die
1:	movl	task_fd(%rip), %edi
	leaq	n_over(%rip), %rsi
	movl	$1, %edx
	call	write@PLT
	movl	$1, %edi
	call	_exit@PLT
	.section .rodata
n_over:	.string	"!"
n_stepsover: .string "E504: the program has more than the %lld steps that it may do (LYN_STEPS)"
	.bss
	.balign	8
jclosures: .skip 8				/* the last closure that was made */
task_kept: .skip 8				/* for each function, its statements as they were, 0 when nobody changed them */
task_left: .skip 8				/* steps */
task_steps: .skip 8				/* LYN_STEPS, or 0 */
task_tab: .skip	8
task_loose: .skip 8
task_fd: .skip	4
task_off: .skip	4
task_main: .skip 4				/* 1 the budget is of main */
task_on: .skip	4				/* 1 in the process of a task */
task_used: .skip 4				/* 1 the program has run_task or try_task in it */
	.text

/* ---- what the code calls --------------------------------------------------------------------------------------------------------------- */

/* a call begins: rsi the function, rdx its arguments, eax variables > r12 r13, ecx env_n as it was; eax 1 when an argument is not
 * of the kind that it says (and nothing was done) */
	.type	nat_enter_any, @function
nat_enter_any:					/* the same, of any kind */
	movl	%eax, %r9d
	movl	32(%rsi), %r8d
	jmp	3f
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
3:	movl	call_depth(%rip), %edi
	incl	%edi
	movl	%edi, call_depth(%rip)
	movl	sp_recl(%rip), %eax
	testl	%eax, %eax
	jle	4f
	cmpl	%eax, %edi
	jg	nat_deep2
4:	cmpq	stack_low(%rip), %rsp
	jb	nat_deep2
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
	movl	$0, (%r13)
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
	DIE	nat_toint, "E513: integer overflow: to_int of an F that is NaN or out of the I range"
	DIE	nat_null, "ffi: null pointer"
	DIE	nat_noaddr, "ffi: null address (missing library or symbol?)"
nat_nolist:					/* eax what it is */
	andq	$-16, %rsp
	movl	%eax, %edi
	call	kg_kind
	movq	%rax, %rsi
	leaq	n_overl(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
n_overl: .string "E319: a loop goes over an L, and here it gets %s"
	.text
	.globl	nat_deep
nat_deep: andq	$-16, %rsp
	movl	call_depth(%rip), %esi
	cmpl	$4095, %esi
	jbe	nat_e506
	movl	$4095, call_depth(%rip)		/* the last one with a line: the message says where, and how many there were */
	leaq	n_deeper(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
n_deeper: .string "E506: recursion limit, after %d calls"
	.text
nat_quota: andq	$-16, %rsp
	jmp	nat_e505
nat_full: andq	$-16, %rsp
	cmpl	$4095, call_depth(%rip)
	jbe	nat_e507
	movl	$4095, call_depth(%rip)
	jmp	nat_e507

/* the same from fast code */
nat_ovf_c: call	nat_sync
	jmp	nat_ovf
nat_toint_c: call	nat_sync
	jmp	nat_toint
nat_div0_c: call nat_sync
	jmp	nat_div0
nat_shift_c: call nat_sync
	jmp	nat_shift
nat_getout_c: call nat_sync
	jmp	get_out
nat_null_c: call nat_sync
	jmp	nat_null
/* rax the address, rcx how far, edx how many bytes > rax where that is. What ffi_mem gave has its size before it (heap.S): any other thing has a number there that
 * is too big to be out of. When it is out of it, or there may be nothing before it as it begins a page, hp_within is asked */
	.type	nat_at, @function
nat_at:
	testl	$4088, %eax			/* in the first 8 bytes of a page */
	je	1f
	movq	-8(%rax), %r8
	xorq	%rax, %r8
	notq	%r8
	subq	%rdx, %r8
	jb	1f
	cmpq	%rcx, %r8
	jb	1f
	addq	%rcx, %rax
	ret
1:	testq	%rax, %rax
	je	2f
	pushq	%rax
	pushq	%rcx
	pushq	%rdx
	pushq	%rdx
	pushq	%rcx
	pushq	%rax
	call	nat_near
	popq	%rdx
	popq	%rcx
	popq	%rax
	jc	3f
	addq	%rcx, %rax
	ret
2:	addq	$8, %rsp
	jmp	nat_null_c
3:	addq	$8, %rsp
	jmp	nat_past_c
/* on the stack the address, how far and how many bytes, that go away: CF when that is out of it, and then nat_past_c says it. All registers are kept */
	.globl	nat_near, nat_past_c
	.type	nat_near, @function
nat_near:
	.irp	r, rax, rcx, rdx, rsi, rdi, r8, r9, r10, r11
	pushq	%\r
	.endr
	movq	80(%rsp), %rdi
	movq	88(%rsp), %rsi
	movq	96(%rsp), %rdx
	movq	%rsi, ma_said+8(%rip)
	movq	%rdx, ma_said+16(%rip)
	movl	$3, %eax
	testq	%rdi, %rdi
	je	1f
	call	hp_within
1:	movq	%rax, ma_said(%rip)
	movq	%rdx, ma_said+24(%rip)
	movq	72(%rsp), %rcx			/* where it goes back, in the place of the last of the three */
	movq	%rcx, 96(%rsp)
	negl	%eax				/* CF: not 0. A pop and lea keep it */
	.irp	r, r11, r10, r9, r8, rdi, rsi, rdx, rcx, rax
	popq	%\r
	.endr
	leaq	24(%rsp), %rsp
	ret
nat_past_c:
	call	nat_sync
	movq	ma_said(%rip), %rax
	cmpl	$3, %eax
	je	nat_null
	movq	ma_said+8(%rip), %rsi
	movq	ma_said+16(%rip), %rcx
	movq	ma_said+24(%rip), %rdx
	jmp	ma_bad
	.local	ma_said
	.comm	ma_said, 32, 8
nat_div_c:
	testq	%rcx, %rcx
	jne	nat_div
	call	nat_sync
	jmp	nat_div0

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
	DIE	nat_shift, "E517: bits move by 0 to 63 places, and no other number"
/* what is left of rax / rcx, with the sign of rax > rax */
nat_mod_c:
	testq	%rcx, %rcx
	jne	nat_mod
	call	nat_sync
	jmp	nat_div0
nat_mod:
	testq	%rcx, %rcx
	je	nat_div0
	cmpq	$-1, %rcx
	je	1f				/* also of the smallest one, that has no opposite */
	cqto
	idivq	%rcx
	movq	%rdx, %rax
	ret
1:	xorl	%eax, %eax
	ret
/* the same as functions, for who does not know the types before */
	.irp	n, bit_or, bit_xor, bit_and, shl, shr, shr0, mod
	.globl	h_\n, n_\n
h_\n:	subq	$8, %rsp
	movl	$2, %edi			/* each one by itself: how many it takes is read here (cc_takes) */
	call	sp_need
	addq	$8, %rsp
	leaq	h_\n(%rip), %rcx
	jmp	h_bit2
	.endr
	.globl	h_bit_not, n_bit_not
h_bit_not:
	subq	$8, %rsp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rdi
	notq	%rdi
	addq	$8, %rsp
	jmp	sp_int
h_bit2:	pushq	%rbp
	pushq	%rcx
	subq	$8, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movq	%rax, %rbp
	movl	$1, %edi
	call	sp_argi
	movq	%rax, %rcx
	movq	%rbp, %rax
	movq	8(%rsp), %rdx
	leaq	h_mod(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	1f
	call	nat_mod
	jmp	9f
1:	leaq	h_bit_or(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	2f
	orq	%rcx, %rax
	jmp	9f
2:	leaq	h_bit_xor(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	3f
	xorq	%rcx, %rax
	jmp	9f
3:	leaq	h_bit_and(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	4f
	andq	%rcx, %rax
	jmp	9f
4:	cmpq	$63, %rcx
	ja	nat_shift
	leaq	h_shl(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	5f
	shlq	%cl, %rax
	jmp	9f
5:	leaq	h_shr(%rip), %rsi
	cmpq	%rsi, %rdx
	jne	6f
	sarq	%cl, %rax
	jmp	9f
6:	shrq	%cl, %rax
9:	movq	%rax, %rdi
	addq	$16, %rsp
	popq	%rbp
	jmp	sp_int
	.section .rodata
	.irp	n, bit_or, bit_xor, bit_and, shl, shr, shr0, mod, bit_not
n_\n:	.string	"\n"
	.endr
	.text

/* rdi a value > rax is it true, as `?` sees it */
nat_truth:
	movl	(%rdi), %ecx
	movq	8(%rdi), %rax
	cmpl	$1, %ecx
	je	1f
	cmpl	$3, %ecx
	je	1f
	xorl	%eax, %eax
	testl	$~8, %ecx
	je	nat_nocond
	cmpl	$2, %ecx
	jne	2f
	movq	16(%rdi), %rcx
	testq	%rcx, %rcx
	je	1f
	movzbl	(%rcx), %eax
1:	ret
2:	cmpl	$5, %ecx			/* an F, that nobody knew before: is it not 0? */
	jne	1b
	pxor	%xmm0, %xmm0
	ucomisd	8(%rdi), %xmm0
	setne	%al
	setp	%cl
	orb	%cl, %al
	movzbl	%al, %eax
	ret

/* what the value rdi is, in words that a person knows > rax; rdx and the rest stay */
nat_what:
	leaq	n_nothing(%rip), %rax
	cmpl	$0, (%rdi)
	je	1f
	movq	16(%rdi), %rax			/* None, Some, or a value of an enum of the program: its name */
	cmpl	$8, (%rdi)
	je	1f
	movl	(%rdi), %edi
	jmp	n_tagof
1:	ret
nat_nocond:
	andq	$-16, %rsp
	call	nat_what
	movq	%rax, %rsi
	leaq	n_cond(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
n_nothing: .string "nothing"
n_cond:	.string	"E321: a condition is a B, and here it is %s: say what is asked, as in x!=None"
	.text

/* rdi rsi two values, edx the sign, or N: `not` of the first one, and the other is false > eax 1 or 0 */
	.type	nat_cmp, @function
/* surf_cmp, that knows that a NaN is like nothing: rdi where, rsi rdx two values, ecx the sign > eax 1 and the answer at 8(rdi), or 0 */
nat_scmp:
	movl	$ISF, %eax
	movl	(%rsi), %r8d
	movl	(%rdx), %r9d
	btq	%r8, %rax
	jc	1f
	btq	%r9, %rax
	jnc	surf_cmp
	cmpl	$1, %r8d			/* an I beside an F */
	jne	surf_cmp
	cvtsi2sdq 8(%rsi), %xmm0
	movsd	8(%rdx), %xmm1
	jmp	3f
1:	movsd	8(%rsi), %xmm0
	btq	%r9, %rax
	jc	2f
	cmpl	$1, %r9d
	jne	surf_cmp
	cvtsi2sdq 8(%rdx), %xmm1
	jmp	3f
2:	movsd	8(%rdx), %xmm1
3:	xorl	%eax, %eax
	xorl	%edx, %edx
	cmpl	$'=', %ecx
	je	4f
	cmpl	$'!', %ecx
	je	5f
	cmpl	$'<', %ecx
	je	6f
	cmpl	$'>', %ecx
	je	7f
	cmpl	$'L', %ecx
	je	8f
	ucomisd	%xmm1, %xmm0
	setae	%al
	jmp	9f
4:	ucomisd	%xmm1, %xmm0
	sete	%al
	setnp	%dl
	andl	%edx, %eax
	jmp	9f
5:	ucomisd	%xmm1, %xmm0
	setne	%al
	setp	%dl
	orl	%edx, %eax
	jmp	9f
6:	ucomisd	%xmm0, %xmm1
	seta	%al
	jmp	9f
7:	ucomisd	%xmm1, %xmm0
	seta	%al
	jmp	9f
8:	ucomisd	%xmm0, %xmm1
	setae	%al
9:	movq	%rax, 8(%rdi)
	movl	$1, %eax
	ret
nat_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$48, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
	cmpl	$'N', %edx
	jne	11f
	testl	$~8, (%rbx)
	je	nat_nocond
	movl	$'=', %r13d
11:	cmpl	$2, (%rbx)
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
	call	nat_scmp
	testl	%eax, %eax
	je	2f
	movl	8(%rsp), %eax
	jmp	9f
2:	cmpl	$'=', %r13d
	je	23f
	cmpl	$'!', %r13d
	jne	24f
23:	movl	$INSIDE|NOTHING, %eax		/* one that has something inside, or a function, or is nothing */
	movl	(%rbx), %ecx
	movl	(%r12), %edx
	btq	%rcx, %rax
	jc	25f
	btq	%rdx, %rax
	jnc	22f
25:	call	nat_eq
	cmpl	$'=', %r13d
	je	9f
	xorl	$1, %eax
	jmp	9f
24:
	movl	$NUMISH, %eax			/* < and > of a text and something else, or of a list and those */
	movl	(%rbx), %ecx
	btq	%rcx, %rax
	jnc	8f
	movl	(%r12), %ecx
	btq	%rcx, %rax
	jnc	8f
22:	xorl	%eax, %eax			/* a text beside something else counts as 0 */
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

/* assert of a comparison: rdi left, rsi right, edx the operator. It says both values when it fails (#852) */
	.globl	nat_assert_cmp
	.type	nat_assert_cmp, @function
nat_assert_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
	call	nat_cmp
	testl	%eax, %eax
	jne	9f
	movq	%rbx, %rdi
	call	ja_text
	pushq	%rax
	movq	%r12, %rdi
	call	ja_text
	movq	%rax, %r12
	popq	%rbx
	leaq	ja_eq(%rip), %r8
	cmpl	$'=', %r13d
	je	1f
	leaq	ja_ne(%rip), %r8
	cmpl	$'!', %r13d
	je	1f
	leaq	ja_lt(%rip), %r8
	cmpl	$'<', %r13d
	je	1f
	leaq	ja_gt(%rip), %r8
	cmpl	$'>', %r13d
	je	1f
	leaq	ja_le(%rip), %r8
	cmpl	$'L', %r13d
	je	1f
	leaq	ja_ge(%rip), %r8
1:	subq	$160, %rsp
	movq	%rsp, %rdi
	movl	$160, %esi
	leaq	ja_join(%rip), %rdx
	movq	%rbx, %rcx
	movq	%r12, %r9
	xorl	%eax, %eax
	call	snprintf@PLT
	leaq	ja_msg(%rip), %rdi
	movq	%rsp, %rsi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	xorl	%eax, %eax
	call	die
	addq	$160, %rsp
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi a Val > rax its text */
	.globl	ja_text
	.type	ja_text, @function
ja_text:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	jne	1f
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$32, %esi
	leaq	ja_num(%rip), %rdx
	movq	8(%rbx), %rcx
	xorl	%eax, %eax
	call	snprintf@PLT
	movq	%rsp, %rdi
	call	astr
	addq	$32, %rsp
	jmp	9f
1:	cmpl	$3, %eax
	jne	2f
	leaq	ja_false(%rip), %rax
	cmpq	$0, 8(%rbx)
	je	9f
	leaq	ja_true(%rip), %rax
	jmp	9f
2:	cmpl	$2, %eax
	jne	3f
	movq	16(%rbx), %rax
	jmp	9f
3:	movq	%rbx, %rdi
	call	surf_jstr
9:	popq	%rbx
	ret

/* the comparison rdi of an assert: both sides, then nat_assert_cmp */
	.type	ja_cmp, @function
ja_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	$80, %edi
	call	jnew
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	movq	%r12, %rsi
	call	jval
	leaq	40(%r12), %rsi
	movq	56(%rbx), %rdi
	call	jval
	movq	%r12, %rsi
	JM	0x8d, 7, W
	leaq	40(%r12), %rsi
	JM	0x8d, 6, W
	EM	0xba
	movzbl	64(%rbx), %eax
	call	je4
	CALLS	nat_assert_cmp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

8:	andq	$-16, %rsp
	movq	%rbx, %rdi
	call	nat_what
	movq	%rax, %rdx
	movq	%r12, %rdi
	call	nat_what
	movq	%rax, %rcx
	movl	%r13d, %eax
	leaq	n_lt(%rip), %rsi
	cmpl	$'<', %eax
	je	1f
	leaq	n_gt(%rip), %rsi
	cmpl	$'>', %eax
	je	1f
	leaq	n_le(%rip), %rsi
	cmpl	$'L', %eax
	je	1f
	leaq	n_ge(%rip), %rsi
1:	leaq	n_nocmp(%rip), %rdi
	xorl	%eax, %eax
	call	die

/* are the values rbx and r12 equal, when one of them has something inside, or is a function? > eax 1, 0. Lists: what they have, in order. Maps, and records of the same name: each name, in any order. Enums:
 * the name and what it carries. An I and an F there are compared as numbers, and anything else only with its own kind */
	.type	nat_eq, @function
nat_eq:
	cmpl	$8, (%rbx)			/* None, and not a value of an enum of the program */
	jne	1f
	movq	16(%rbx), %rdi
	movl	(%r12), %ecx
	jmp	2f
1:	cmpl	$8, (%r12)
	jne	3f
	movq	16(%r12), %rdi
	movl	(%rbx), %ecx
2:	movl	$INSIDE, %eax
	btq	%rcx, %rax
	jc	3f
	leaq	nq_none(%rip), %rsi
	subq	$8, %rsp
	call	qcmp
	addq	$8, %rsp
	testl	%eax, %eax
	jne	3f
	xorl	%eax, %eax			/* null=="" and null==0 are false */
	ret
3:	movl	$0, nq_deep(%rip)
	movq	%rbx, %rdi
	movq	%r12, %rsi

/* the same, of any rdi and rsi > eax 1 or 0 */
	.type	nq_one, @function
nq_one:
	movl	(%rdi), %eax
	movl	(%rsi), %edx
	cmpl	%edx, %eax
	jne	2f
	cmpl	$1, %eax
	jne	1f
	movq	8(%rdi), %rcx
	xorl	%eax, %eax
	cmpq	8(%rsi), %rcx
	sete	%al
	ret
1:	cmpl	$12, %eax
	ja	8f
	leaq	nq_kinds(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
2:	movl	$1<<1|ISF, %ecx			/* an I and an F, or one with its derivative */
	btl	%eax, %ecx
	jnc	3f
	btl	%edx, %ecx
	jc	nq_num
3:	leal	(%rax,%rdx), %ecx		/* an object of json is a record that is called Json, and like a map */
	cmpl	$18, %ecx
	jne	5f
	cmpl	$6, %eax
	je	4f
	cmpl	$12, %eax
	jne	9f
	xchgq	%rdi, %rsi
4:	movq	16(%rdi), %rax
	testq	%rax, %rax
	je	9f
	cmpl	$'J'|'s'<<8|'o'<<16|'n'<<24, (%rax)
	jne	9f
	cmpb	$0, 4(%rax)
	je	nq_objmap
5:	cmpl	$10, %ecx			/* push(l,Red) puts its name there, a text: nat_case knows both too */
	jne	9f
	cmpl	$8, %eax
	je	6f
	cmpl	$2, %eax
	jne	9f
	xchgq	%rdi, %rsi
6:	cmpl	$0, 32(%rdi)
	jne	9f
	movq	16(%rdi), %rax
	cmpl	$'N'|'o'<<8|'n'<<16|'e'<<24, (%rax)
	jne	nq_text
	cmpb	$0, 4(%rax)
	jne	nq_text
	jmp	9f
8:	cmpl	$13, %eax
	je	nq_num
9:	xorl	%eax, %eax
	ret
nq_true:
	movl	$1, %eax
	ret
nq_num:						/* as == does outside of a list */
	subq	$56, %rsp
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	movq	%rsp, %rdi
	movl	$'=', %ecx
	call	nat_scmp
	movl	8(%rsp), %eax
	addq	$56, %rsp
	ret
nq_text:
	movq	16(%rdi), %rdi
	movq	16(%rsi), %rsi
	cmpq	%rdi, %rsi
	je	nq_true
	subq	$8, %rsp
	call	qcmp
	addq	$8, %rsp
	testl	%eax, %eax
	sete	%al
	movzbl	%al, %eax
	ret
nq_bool:
	cmpq	$0, 8(%rdi)
	setne	%al
	cmpq	$0, 8(%rsi)
	setne	%cl
	cmpb	%cl, %al
	sete	%al
	movzbl	%al, %eax
	ret
nq_fun:
	andq	$-16, %rsp
	leaq	nq_afun(%rip), %rdi
	xorl	%eax, %eax
	call	die
nq_far:
	andq	$-16, %rsp
	leaq	nq_toofar(%rip), %rdi
	xorl	%eax, %eax
	call	die
nq_enum:					/* its name, and what it carries */
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movq	16(%rdi), %rdi
	movq	16(%rsi), %rsi
	call	qcmp
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	jne	9b
nq_list:
	movl	32(%rdi), %edx
	cmpl	32(%rsi), %edx
	jne	9b
	movq	24(%rdi), %rdi
	movq	24(%rsi), %rsi
nq_things:					/* edx values at rdi, and at rsi */
	testl	%edx, %edx
	jle	nq_true
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
	incl	nq_deep(%rip)
	cmpl	$NQ_DEEP, nq_deep(%rip)
	ja	nq_far
1:	movl	(%rbx), %eax			/* two I: most times */
	cmpl	(%r12), %eax
	jne	2f
	cmpl	$1, %eax
	jne	2f
	movq	8(%rbx), %rax
	cmpq	8(%r12), %rax
	jne	6f
	jmp	3f
2:	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	nq_one
	testl	%eax, %eax
	je	7f
3:	addq	$40, %rbx
	addq	$40, %r12
	decl	%r13d
	jne	1b
	movl	$1, %eax
	jmp	7f
6:	xorl	%eax, %eax
7:	decl	nq_deep(%rip)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
nq_rec:						/* 48 bytes for each: its name, and the value */
	movq	16(%rdi), %rax
	movq	16(%rsi), %rcx
	cmpq	%rax, %rcx
	je	2f
	testq	%rax, %rax
	je	nq_no
	testq	%rcx, %rcx
	je	nq_no
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movq	%rax, %rdi
	movq	%rcx, %rsi
	call	qcmp
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	testl	%eax, %eax
	jne	nq_no
	movq	16(%rdi), %rax
2:	leaq	sp_box(%rip), %rcx		/* a box is only the same as itself */
	cmpq	%rcx, %rax
	jne	23f
	cmpq	%rcx, 16(%rsi)
	jne	nq_no
	movq	24(%rdi), %rax
	cmpq	%rax, 24(%rsi)
	jne	nq_no
	movl	$1, %eax
	ret
23:	cmpq	%rcx, 16(%rsi)
	je	nq_no
	leaq	sp_bytes(%rip), %rcx		/* and Bytes, what they have */
	cmpq	%rcx, 16(%rsi)
	jne	22f
	cmpq	%rcx, %rax
	jne	nq_no
	jmp	by_same
22:	cmpq	%rcx, %rax
	je	nq_no
	leaq	sp_ten(%rip), %rcx		/* a Ten: where its numbers are, and how many. Not a record that is called Ten */
	cmpq	%rcx, 16(%rsi)
	je	21f
	cmpq	%rcx, %rax
	je	nq_no
	jmp	3f
21:	cmpq	%rcx, %rax
	jne	nq_no
	movq	24(%rdi), %rdi
	movq	24(%rsi), %rsi
	movl	8(%rdi), %edx
	cmpl	8(%rsi), %edx
	jne	nq_no
	movq	(%rdi), %rdi
	movq	(%rsi), %rsi
	jmp	nq_things
3:	movl	32(%rdi), %edx
	cmpl	32(%rsi), %edx
	jne	nq_no
	testl	%edx, %edx
	jle	nq_true
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	24(%rdi), %rbx
	movq	24(%rsi), %r12
	movl	%edx, %r13d
	xorl	%r14d, %r14d
	incl	nq_deep(%rip)
	cmpl	$NQ_DEEP, nq_deep(%rip)
	ja	nq_far
1:	leaq	(%r14,%r14,2), %r15		/* the same place, most times */
	shlq	$4, %r15
	movq	(%rbx,%r15), %rdi
	movq	(%r12,%r15), %rsi
	leaq	8(%r12,%r15), %r15
	cmpq	%rdi, %rsi
	je	5f
	call	qcmp
	testl	%eax, %eax
	je	5f
	movq	%r12, %r15
	movl	%r13d, %ecx
4:	movq	%rcx, %rdx
	leaq	(%r14,%r14,2), %rdi
	shlq	$4, %rdi
	movq	(%rbx,%rdi), %rdi
	movq	(%r15), %rsi
	pushq	%rdx
	pushq	%rdx
	call	qcmp
	popq	%rcx
	popq	%rcx
	addq	$48, %r15
	testl	%eax, %eax
	je	41f
	decl	%ecx
	jne	4b
	xorl	%eax, %eax
	jmp	7f
41:	subq	$40, %r15
5:	leaq	(%r14,%r14,2), %rdi
	shlq	$4, %rdi
	leaq	8(%rbx,%rdi), %rdi
	movq	%r15, %rsi
	call	nq_one
	testl	%eax, %eax
	je	7f
	incl	%r14d
	cmpl	%r13d, %r14d
	jb	1b
	movl	$1, %eax
7:	decl	nq_deep(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
nq_no:	xorl	%eax, %eax
	ret
nq_map:						/* its names are beside */
	movl	32(%rdi), %edx
	cmpl	32(%rsi), %edx
	jne	nq_no
	testl	%edx, %edx
	jle	nq_true
	movl	$8, %eax
	movq	16(%rdi), %rcx
	movq	24(%rdi), %r8
	movl	$40, %r9d
	jmp	1f
nq_objmap:					/* rdi of json, rsi a map */
	movl	32(%rdi), %edx
	cmpl	32(%rsi), %edx
	jne	nq_no
	testl	%edx, %edx
	jle	nq_true
	movq	24(%rdi), %rcx
	leaq	8(%rcx), %r8
	movl	$48, %eax
	movl	$48, %r9d
1:	pushq	%rbx				/* the names of one are from rbx, each eax, its values from rbp, each r9 */
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rax
	pushq	%r9
	movq	%rcx, %rbx
	movq	%r8, %rbp
	movq	%rsi, %r12
	movl	%edx, %r13d
	xorl	%r14d, %r14d
	incl	nq_deep(%rip)
	cmpl	$NQ_DEEP, nq_deep(%rip)
	ja	nq_far
2:	movq	16(%r12), %rax			/* the same place, most times */
	movq	(%rbx), %rdi
	movq	(%rax,%r14,8), %rsi
	movq	%r14, %rcx
	cmpq	%rdi, %rsi
	je	3f
	call	qcmp
	movq	%r14, %rcx
	testl	%eax, %eax
	je	3f
	movq	16(%r12), %rdi
	movq	(%rbx), %rsi
	movl	32(%r12), %edx
	call	mfind
	movq	%rax, %rcx
	testq	%rax, %rax
	js	6f
3:	leaq	(%rcx,%rcx,4), %rsi
	shlq	$3, %rsi
	addq	24(%r12), %rsi
	movq	%rbp, %rdi
	call	nq_one
	testl	%eax, %eax
	je	7f
	addq	8(%rsp), %rbx
	addq	(%rsp), %rbp
	incl	%r14d
	cmpl	%r13d, %r14d
	jb	2b
	movl	$1, %eax
	jmp	7f
6:	xorl	%eax, %eax
7:	decl	nq_deep(%rip)
	addq	$16, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.section .rodata
	.balign	4
nq_kinds:
	.long	nq_true-nq_kinds, nq_num-nq_kinds, nq_text-nq_kinds, nq_bool-nq_kinds, nq_list-nq_kinds, nq_num-nq_kinds, nq_rec-nq_kinds
	.long	nq_fun-nq_kinds, nq_enum-nq_kinds, nq_fun-nq_kinds, nq_fun-nq_kinds, nq_num-nq_kinds, nq_map-nq_kinds
nq_none: .string "None"
nq_afun: .string "E321: a function is not like another one or not: == and != do not compare them"
nq_toofar: .string "E324: == of two values with more than 20000 one inside of the other"
	.text
	.local	nq_deep
	.comm	nq_deep, 4, 4

/* rdi where, rsi rdx two values, ecx the sign */
	.globl	nat_bin, nat_ovf, nat_toint
	.type	nat_bin, @function
nat_bin:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	8(%rsi), %r12
	movq	8(%rdx), %r13
	pushq	16(%rdx)			/* the name of an option, for who is told of it */
	pushq	16(%rsi)
	pushq	%rcx
	movl	(%rdx), %eax
	shlq	$32, %rax
	movl	(%rsi), %ecx
	orq	%rcx, %rax
	pushq	%rax
	movl	8(%rsp), %ecx
	call	surf_bin
	movl	(%rsp), %ecx			/* what each one is */
	movl	4(%rsp), %edi
	addq	$8, %rsp
	popq	%rdx
	popq	%r8
	popq	%r9
	testl	%eax, %eax
	jne	9f
	movl	$ISF, %eax
	btq	%rcx, %rax			/* beside an F: it is the other one */
	jc	5f
	btq	%rdi, %rax
	jc	nat_nonum
	movl	$NUMISH, %eax
	btq	%rcx, %rax
	jnc	nat_nonum
	btq	%rdi, %rax
	jnc	5f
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
	movq	$1, (%rbx)
	movq	%rax, 8(%rbx)
	movups	%xmm0, 16(%rbx)
	movq	$0, 32(%rbx)
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	movl	%edi, %ecx
	movq	%r9, %r8
/* a text, a list, a map, a record, a function or None (what it is: ecx, r8 the name of an option) in the operation edx */
nat_nonum:
	andq	$-16, %rsp
	movzbl	%dl, %esi
	subq	$48, %rsp
	movl	%ecx, (%rsp)
	movq	%r8, 16(%rsp)
	movq	%rsp, %rdi
	call	nat_what
	movq	%rax, %rdx
	leaq	n_nonum(%rip), %rdi
	xorl	%eax, %eax
	call	die
/* what the value of the kind edi is, in words > rax. The rest stays */
	.globl	n_tagof
n_tagof:
	pushq	%rcx
	leaq	n_tags(%rip), %rcx
	cmpl	$13, %edi
	jae	1f
	movslq	(%rcx,%rdi,4), %rax
	addq	%rcx, %rax
	popq	%rcx
	ret
1:	leaq	n_tagl(%rip), %rax
	leaq	n_tags_(%rip), %rcx
	cmpl	$PKT, %edi
	cmove	%rcx, %rax
	popq	%rcx
	ret

/* rcx numbers of 8 bytes from rsi to rdi; rax is lost. A few go one by one: `rep` takes longer to begin than all of them */
	.macro	QCOPY
	testq	%rcx, %rcx
	je	773f
	cmpq	$32, %rcx
	ja	772f
771:	movq	(%rsi), %rax
	movq	%rax, (%rdi)
	addq	$8, %rsi
	addq	$8, %rdi
	decq	%rcx
	jne	771b
	jmp	773f
772:	rep movsq
773:
	.endm
/* rdi where, rsi edx values > a list of them */
	.type	nat_list, @function
nat_list:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movslq	%edx, %r13
	testl	%r13d, %r13d			/* none: nothing is asked for */
	jne	4f
	leaq	nat_none(%rip), %rax
	call	5f
	jmp	3f
4:	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	call	5f
	movq	%rax, %rdi
	movq	%r12, %rsi
	cmpl	$8, %r13d			/* a few: `rep` takes longer to begin than all of it */
	ja	2f
1:	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	addq	$40, %rsi
	addq	$40, %rdi
	decl	%r13d
	jne	1b
	jmp	3f
2:	leaq	(%r13,%r13,4), %rcx
	rep movsq
3:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rax, %xmm0			/* 0 and where: together, as they are read next */
	pslldq	$8, %xmm0
	movups	%xmm0, 16(%rbx)
	movq	%r13, 32(%rbx)
	ret
	.section .rodata
	.balign	16
nat_none: .skip	48
	.text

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

/* rdi a value, rsi what gave it: it is not of the kind that is written there */
nat_guard:
	andq	$-16, %rsp
	movl	(%rdi), %eax
	leaq	ng_names(%rip), %rcx
	leaq	(%rcx,%rax,8), %rdx
	cmpl	$6, %eax
	jbe	1f
	call	nat_what
	movq	%rax, %rdx
1:	leaq	ng_text(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
ng_text: .string "E312: %s gave %s, and that is not what it says it gives"
ng_names: .ascii "nothing\0Int\0\0\0\0\0Str\0\0\0\0\0Bool\0\0\0\0List\0\0\0\0Float\0\0\0a record\0"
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

/* the numbers of the list rdi, 8 bytes each, one after another; esi 1 Int 4 Float > rax where, 0 when it has something else; rdx how many.
 * A list never changes, so it is done once: they are kept until the next collection (pk_forget) */
	.set	PKN, 4096
	.type	nat_packed, @function
nat_packed:
	xorl	%eax, %eax
	cmpl	$4, (%rdi)
	jne	7f
	andl	$15, %esi			/* 9: 4 bytes each when they fit, and then what it gives is odd; with 2 more, 2 bytes each */
	movslq	32(%rdi), %rdx
	movq	24(%rdi), %rcx
	testq	%rdx, %rdx
	je	8f
	movq	%rcx, %r8
	shrq	$4, %r8
	shrq	$16, %rcx
	xorq	%rcx, %r8
	movq	24(%rdi), %rcx
	leaq	(%r8,%rdx,8), %r8
	addq	%rsi, %r8
	andl	$PKN-1, %r8d
	shlq	$5, %r8
	leaq	pk_tab(%rip), %r9
	addq	%r9, %r8
	cmpq	%rcx, (%r8)
	jne	1f
	cmpl	%edx, 8(%r8)
	jne	1f
	cmpl	%esi, 12(%r8)
	jne	1f
	movq	16(%r8), %rax
9:	ret
8:	leaq	pk_tab(%rip), %rax
	ret
7:	btrl	$3, %esi			/* 4 bytes are good enough for who asks */
	jnc	71f
	cmpl	$PKS, (%rdi)
	jne	71f
	movq	24(%rdi), %rax
	orq	$1, %rax
	movslq	32(%rdi), %rdx
	ret
71:	call	nat_wide
	shrl	$2, %esi			/* it is like that already? 1 PKI, 4 PKF */
	addl	$PKI, %esi
	cmpl	%esi, (%rdi)
	jne	9b
	movq	24(%rdi), %rax
	movslq	32(%rdi), %rdx
	ret
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rcx, %rbx
	movq	%rdx, %r12
	movl	%esi, %r13d
	movq	%r8, %r14
	leaq	(,%rdx,8), %rdi
	cmpl	$4, %esi			/* its kind as a value */
	jne	2f
	incl	%esi
2:	cmpl	$9, %esi
	jne	21f
	movl	$1, %esi
	cmpl	(%rcx), %esi
	jne	5f
	shrq	$1, %rdi
	addq	$8, %rdi
	call	gc_raw
	xorl	%ecx, %ecx
	movq	%rbx, %rdx
	xorl	%r8d, %r8d			/* have they all 16 bits? */
22:	cmpl	$1, (%rdx)
	jne	5f
	movq	8(%rdx), %rsi
	movslq	%esi, %rdi
	cmpq	%rsi, %rdi
	jne	23f
	movl	%esi, (%rax,%rcx,4)
	movswl	%si, %edi
	xorl	%esi, %edi
	orl	%edi, %r8d
	addq	$40, %rdx
	incq	%rcx
	cmpq	%r12, %rcx
	jb	22b
	orq	$1, %rax
	testl	%r8d, %r8d
	jne	6f
	cmpq	$16, %r12
	jb	6f
	xorl	%ecx, %ecx
24:	movl	-1(%rax,%rcx,4), %esi
	movw	%si, -1(%rax,%rcx,2)
	incq	%rcx
	cmpq	%r12, %rcx
	jb	24b
	orq	$2, %rax			/* 2 bytes each */
	jmp	6f
23:	leaq	(,%r12,8), %rdi			/* one is too big */
	movl	$1, %esi
	movq	%rbx, %rcx
21:	movl	%esi, %r15d
	cmpl	(%rcx), %esi			/* most of those that are no numbers say it at once */
	jne	5f
	call	gc_raw
	xorl	%ecx, %ecx
	movq	%rbx, %rdx
3:	cmpl	%r15d, (%rdx)
	jne	5f
	movq	8(%rdx), %rsi
	movq	%rsi, (%rax,%rcx,8)
	addq	$40, %rdx
	incq	%rcx
	cmpq	%r12, %rcx
	jb	3b
	jmp	6f
5:	xorl	%eax, %eax
6:	movq	%rbx, (%r14)
	movl	%r12d, 8(%r14)
	movl	%r13d, 12(%r14)
	movq	%rax, 16(%r14)
	movq	%r12, %rdx
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.globl	pk_forget
pk_forget:					/* the collector may give their places to others */
	incq	tl_epoch(%rip)
	leaq	pk_tab(%rip), %rdi
	movl	$PKN*4, %ecx
	xorl	%eax, %eax
	rep stosq
	ret
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
pk_tab:	.skip	32*PKN
	.popsection

/* the variable at rdi, that is called rsi if it has a value already, gets another one: the numbers that only it knew are free */
	.type	nat_drop1, @function
nat_drop1:					/* only those of a list of numbers or of records; it is an empty one then */
	cmpl	$PKR, (%rdi)
	je	nat_drop
	cmpl	$PKS, (%rdi)
	jbe	nat_drop
	ret
	.globl	nat_drop
	.type	nat_drop, @function
nat_drop:
	cmpq	%rsi, -8(%rdi)
	jne	9f
	cmpl	$PKI, (%rdi)
	jb	9f
	cmpl	$PKS, (%rdi)
	ja	1f
	cmpq	$1, 16(%rdi)
	jne	2f
	pxor	%xmm0, %xmm0
	movq	24(%rdi), %rax
	movq	$4, (%rdi)
	movups	%xmm0, 8(%rdi)
	movups	%xmm0, 24(%rdi)
	movq	%rax, %rdi
	jmp	gc_drop
1:	cmpl	$PKR, (%rdi)
	je	rows_drop
	cmpl	$PKT, (%rdi)
	jne	9f
	movq	$2, (%rdi)
	movq	16(%rdi), %rdi
	jmp	gc_drop
2:	movq	16(%rdi), %rax			/* a column of a list of records (nat_col): one less that reads them */
	testq	%rax, %rax
	je	9f
	movq	$4, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 32(%rdi)
	decq	16(%rax)
9:	ret

/* the variable at rdi has numbers of 4 bytes? Then of 8. All registers are kept */
	.type	nat_wide, @function
nat_wide:
	cmpl	$PKS, (%rdi)
	je	1f
	ret
1:	.irp	r, rax, rcx, rdx, rsi, rdi, r8, r9, r10, r11, rbx, r12
	pushq	%\r
	.endr
	movq	%rdi, %rbx
	movslq	32(%rbx), %rdi
	shlq	$3, %rdi
	call	gc_raw
	movq	24(%rbx), %rdi
	movslq	32(%rbx), %rcx
	movq	%rcx, 8(%rbx)
	xorl	%edx, %edx
2:	movslq	(%rdi,%rdx,4), %rsi
	movq	%rsi, (%rax,%rdx,8)
	incq	%rdx
	cmpq	%rcx, %rdx
	jb	2b
	movq	%rax, 24(%rbx)
	movl	$PKI, (%rbx)
	call	gc_drop
	.irp	r, r12, rbx, r11, r10, r9, r8, rdi, rsi, rdx, rcx, rax
	popq	%\r
	.endr
	ret

/* the variable at rdi gets the numbers from rsi on, before rdx */
	.type	nat_range, @function
nat_range:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	subq	%rsi, %r13
	jo	8f
	cmpq	$0, %r13
	jg	1f
	xorl	%r13d, %r13d
	xorl	%eax, %eax
	jmp	3f
1:	cmpq	$0x7fffffff, %r13
	ja	8f
	cmpq	$65536, %r13			/* so many are not near the processor: half the room */
	jb	11f
	movslq	%r12d, %rax
	cmpq	%rax, %r12
	jne	11f
	movslq	%edx, %rax
	cmpq	%rax, %rdx
	jne	11f
	leaq	(,%r13,4), %rdi
	call	gc_raw
	movd	%r12d, %xmm0			/* 4 at a time */
	pshufd	$0, %xmm0, %xmm0
	movdqa	.Lnr_0(%rip), %xmm1
	paddd	%xmm1, %xmm0
	movdqa	.Lnr_4(%rip), %xmm1
	xorl	%ecx, %ecx
12:	leaq	4(%rcx), %rdx
	cmpq	%r13, %rdx
	ja	13f
	movdqu	%xmm0, (%rax,%rcx,4)
	paddd	%xmm1, %xmm0
	movq	%rdx, %rcx
	jmp	12b
13:	cmpq	%r13, %rcx
	jae	14f
	leal	(%r12,%rcx), %edx
	movl	%edx, (%rax,%rcx,4)
	incq	%rcx
	jmp	13b
14:	movq	$PKS, (%rbx)
	jmp	4f
	.section .rodata
	.balign	16
.Lnr_0:	.long	0, 1, 2, 3
.Lnr_4:	.long	4, 4, 4, 4
	.text
11:
	leaq	(,%r13,8), %rdi
	call	gc_raw
	xorl	%ecx, %ecx
2:	movq	%r12, (%rax,%rcx,8)
	incq	%r12
	incq	%rcx
	cmpq	%r13, %rcx
	jb	2b
3:	movq	$4, (%rbx)
	testq	%r13, %r13
	je	4f
	movq	$PKI, (%rbx)
4:	movq	%r13, 8(%rbx)			/* room; and it is ours */
	movq	$1, 16(%rbx)
	movq	%rax, 24(%rbx)
	movq	%r13, 32(%rbx)
	cmpq	$0, %r13
	jne	5f
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
5:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	movabsq	$0x7fffffffffff, %rdi		/* there is no memory for that: it says so */
	call	aalloc
	jmp	5b

/* the variable at rdi, a list, gets one more: the Int rsi */
	.globl	nat_pushi
	.type	nat_pushi, @function
nat_pushi:
	cmpl	$PKI, (%rdi)
	jne	1f
	movslq	32(%rdi), %rax
	cmpq	%rax, 8(%rdi)
	jle	1f
	movq	24(%rdi), %rcx
	movq	%rsi, (%rcx,%rax,8)
	incl	32(%rdi)
	ret
1:	subq	$56, %rsp
	movq	$1, (%rsp)
	movq	%rsi, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	%rsp, %rsi
	call	nat_push
	addq	$56, %rsp
	ret
nat_pushf:					/* a Float, its bits in rsi */
	subq	$56, %rsp
	movq	$5, (%rsp)
	movq	%rsi, 8(%rsp)
	movq	$0, 16(%rsp)
	movq	$0, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	%rsp, %rsi
	call	nat_push
	addq	$56, %rsp
	ret
/* can the variable at rdi get many more numbers (esi 1 Int 4 Float)? It is made so when it can > rax */
	.type	nat_grows, @function
nat_grows:
	call	nat_wide
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	shrl	$2, %r12d
	addl	$PKI, %r12d
	cmpl	%r12d, (%rbx)
	je	8f
	xorl	%eax, %eax
	cmpl	$4, (%rbx)
	jne	9f
	call	nat_packed			/* one like any other: its numbers, without room for more */
	testq	%rax, %rax
	je	9f
	movslq	32(%rbx), %rdx
	movl	%r12d, %ecx
	movq	%rcx, (%rbx)
	movq	%rdx, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rax, 24(%rbx)
	movq	%rdx, 32(%rbx)
8:	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* the same, the value at rsi */
	.type	nat_push, @function
	.globl	nat_wants
nat_wants:					/* the variable at rdi, a list of numbers that grows, will have rsi of them */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	subl	$PKI, %eax
	cmpl	$1, %eax			/* or PKF */
	ja	8f
	movq	%rsi, %r14
	movslq	32(%rbx), %r13
	movq	24(%rbx), %rax
	movl	$1, %r12d
	jmp	33f
nat_push:
	cmpl	$PKV, (%rdi)
	jne	11f
	cmpq	$1, 16(%rdi)
	jne	11f
	movslq	32(%rdi), %rax
	cmpq	8(%rdi), %rax
	jge	12f
10:	leaq	(%rax,%rax,4), %rcx
	movq	24(%rdi), %rdx
	leaq	(%rdx,%rcx,8), %rcx
	incq	%rax
	movq	%rax, 32(%rdi)
	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rcx)
	movups	%xmm1, 16(%rcx)
	movq	%rax, 32(%rcx)
	ret
12:	pushq	%rsi
	leaq	8(%rax,%rax), %rsi
	call	nat_vcopy
	popq	%rsi
	movslq	32(%rdi), %rax
	jmp	10b
11:	call	nat_wide
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	(%rbx), %eax
	movl	(%r12), %ecx
	movslq	32(%rbx), %r13
	movl	$PKI, %edx
	cmpl	$1, %ecx
	je	1f
	movl	$PKF, %edx
	cmpl	$5, %ecx
	je	1f
	xorl	%edx, %edx
1:	cmpl	$PKI, %eax
	jae	2f
	cmpl	$4, %eax
	jne	9f
	testl	%r13d, %r13d			/* the first one says what it will have */
	jne	5f
	testl	%edx, %edx
	je	5f
	movl	%edx, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movl	%edx, %eax
2:	cmpl	%edx, %eax
	je	3f
	movq	%rbx, %rdi			/* another kind of thing */
	call	nat_unpack
	jmp	5f
3:	movq	24(%rbx), %rax
	cmpq	8(%rbx), %r13
	jb	4f
	leaq	8(%r13,%r13), %r14
	cmpq	$256, %r13			/* the small ones get there in fewer times */
	jae	33f
	leaq	16(,%r13,4), %r14
33:	leaq	(,%r14,8), %rdx
	leaq	(,%r13,8), %rsi
	xorl	%edi, %edi
	cmpq	$1, 16(%rbx)			/* it is ours: it may grow where it is */
	cmove	%rax, %rdi
	jne	31f
	call	gc_grow
	jmp	32f
31:	movq	%rdx, %rdi
	call	gc_rawn
	movq	24(%rbx), %rsi
	movq	%rax, %rdi
	movq	%r13, %rcx
	testq	%rcx, %rcx
	je	32f
	rep movsq
32:	movq	$1, 16(%rbx)
	movq	%rax, 24(%rbx)
	movq	%r14, 8(%rbx)
	cmpq	$1, %r12
	je	8f
4:	movq	8(%r12), %rcx
	movq	%rcx, (%rax,%r13,8)
	incq	%r13
	movq	%r13, 32(%rbx)
	jmp	8f
5:	movq	16(%rbx), %r14			/* as push does (text.S) */
	testq	%r14, %r14
	je	6f
	cmpq	8(%r14), %r13
	jne	6f
	cmpq	(%r14), %r13
	jb	7f
6:	movl	$16, %edi
	call	aalloc
	movq	%rax, %r14
	movq	%rax, 16(%rbx)
	leaq	4(%r13,%r13), %rdi
	movq	%rdi, (%rax)
	leaq	(%rdi,%rdi,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	24(%rbx), %rsi
	movq	%rax, %rdi
	leaq	(%r13,%r13,4), %rcx
	rep movsq
	movq	%rax, 24(%rbx)
7:	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	addq	24(%rbx), %rdi
	movq	%r12, %rsi
	movl	$5, %ecx
	rep movsq
	incq	%r13
	movq	%r13, 8(%r14)
	movl	%r13d, 32(%rbx)
	movq	$0, 8(%rbx)
8:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
9:	andq	$-16, %rsp
	movl	(%rbx), %edi
	call	kg_kind
	movq	%rax, %rsi
	leaq	jn_push(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
jn_push: .string "E319: `push` takes L as argument 1, and here it gets %s"
	.text

/* l = list_set(l, i, v): rdi the variable, rsi rdx values that are not it. A list that only this variable has gets it where it is; one that others have
 * is copied the first time, numbers of one kind as numbers together, anything else as a PKV. What is wrong is as list_set says it */
	.globl	nat_listput, nat_unpack, nat_len
	.type	nat_listput, @function
nat_listput:
	cmpl	$1, (%rsi)
	jne	9f
	movslq	32(%rdi), %r8
	movq	8(%rsi), %rcx
	cmpq	%r8, %rcx
	jae	9f
	call	nat_wide
	movl	(%rdi), %eax
	cmpl	$PKV, %eax
	je	11f
	subl	$PKI, %eax
	jb	4f
	cmpl	$PKF-PKI, %eax
	ja	9f
	leal	1(,%rax,4), %eax		/* 1 I, 5 F */
	cmpl	(%rdx), %eax
	jne	9f
	cmpq	$1, 16(%rdi)
	jne	3f
2:	movq	24(%rdi), %rax
	movq	8(%rdx), %r8
	movq	%r8, (%rax,%rcx,8)
	ret
3:	pushq	%rdi				/* others have them too */
	pushq	%rdx
	pushq	%rcx
	movq	%r8, %rsi
	call	nat_wants
	popq	%rcx
	popq	%rdx
	popq	%rdi
	jmp	2b
4:	cmpl	$4, (%rdi)			/* a list like any other: are all of them numbers of this kind? */
	jne	9f
	movl	(%rdx), %eax
	cmpl	$1, %eax
	je	5f
	cmpl	$5, %eax
	jne	12f
5:	movq	24(%rdi), %r9
	movq	%r8, %r10
6:	cmpl	%eax, (%r9)
	jne	12f
	addq	$40, %r9
	decq	%r10
	jne	6b
	pushq	%rdi
	pushq	%rdx
	pushq	%rcx
	pushq	%rax
	pushq	%r8
	leaq	(,%r8,8), %rdi
	call	gc_rawn
	popq	%r8
	popq	%rcx
	movq	16(%rsp), %rdi
	movq	24(%rdi), %rsi
	xorl	%edx, %edx
7:	movq	8(%rsi), %r9
	movq	%r9, (%rax,%rdx,8)
	addq	$40, %rsi
	incq	%rdx
	cmpq	%r8, %rdx
	jb	7b
	shrl	$2, %ecx
	addl	$PKI, %ecx
	movq	%rcx, (%rdi)
	movq	%r8, 8(%rdi)
	movq	$1, 16(%rdi)
	movq	%rax, 24(%rdi)
	movq	%r8, 32(%rdi)
	popq	%rcx
	popq	%rdx
	popq	%rdi
	jmp	2b
11:	cmpq	$1, 16(%rdi)			/* a list of anything */
	je	13f
12:	pushq	%rdx
	pushq	%rcx
	subq	$8, %rsp
	movq	%r8, %rsi
	call	nat_vcopy
	addq	$8, %rsp
	popq	%rcx
	popq	%rdx
13:	leaq	(%rcx,%rcx,4), %rcx
	movq	24(%rdi), %rax
	leaq	(%rax,%rcx,8), %rcx
	movups	(%rdx), %xmm0
	movups	16(%rdx), %xmm1
	movq	32(%rdx), %rax
	movups	%xmm0, (%rcx)
	movups	%xmm1, 16(%rcx)
	movq	%rax, 32(%rcx)
	ret
9:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$48, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	cmpl	$PKI, (%rbx)
	jb	91f
	call	nat_unpack
91:	movq	%rsp, %rdi
	leaq	n_listset(%rip), %rsi
	movq	%rbx, %rdx
	movq	%r12, %rcx
	movq	%r13, %r8
	call	wkit
	movups	(%rsp), %xmm0
	movups	16(%rsp), %xmm1
	movq	32(%rsp), %rax
	movups	%xmm0, (%rbx)
	movups	%xmm1, 16(%rbx)
	movq	%rax, 32(%rbx)
	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* x = y, and nobody names y any more: a text that only y had is only of x */
nat_hand:
	cmpl	$PKT, (%rsi)
	jne	nat_share
	.type	nat_move, @function
nat_move:					/* the value of the variable at rsi goes to rdi, and the variable has "" then: a text that only it had is only of rdi */
	cmpl	$PKT, (%rsi)
	je	1f
	cmpl	$PKI, (%rsi)
	jb	1f
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movq	%rsi, %rdi
	call	nat_unpack
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
1:	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	leaq	w1tab(%rip), %rax
	pxor	%xmm0, %xmm0
	movq	$2, (%rsi)
	movq	$0, 8(%rsi)
	movq	%rax, 16(%rsi)
	movups	%xmm0, 24(%rsi)
	ret
/* the value of the variable at rsi goes to the variable at rdi too. Numbers together stay so: they are of both, so of none (16 is 0). Who wants to write there
 * makes some of its own, as with those that nat_grows finds; the collector takes them when nobody has them */
	.type	nat_share, @function
nat_share:
	cmpl	$PKI, (%rsi)
	jb	1f
	xchgq	%rdi, %rsi
	call	nat_wide
	cmpl	$PKF, (%rdi)
	ja	3f
	cmpq	$1, 16(%rdi)
	ja	3f				/* a column, or lent */
	movslq	32(%rdi), %rax
	movq	%rax, 8(%rdi)
	movq	$0, 16(%rdi)
2:	xchgq	%rdi, %rsi
1:	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	ret
3:	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	call	nat_unpack
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	jmp	2b

/* the value of the variable at rsi goes to rdi, to who only reads it: a list of numbers as it is (its place 16 is then jlent) */
	.type	nat_lend, @function
nat_lend:
	cmpl	$PKI, (%rsi)
	jae	2f
1:	movups	(%rsi), %xmm0
	movups	16(%rsi), %xmm1
	movq	32(%rsi), %rax
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rax, 32(%rdi)
	ret
2:	cmpl	$PKV, (%rsi)
	je	3f
	cmpl	$PKS, (%rsi)
	ja	4f
	jb	3f
	xchgq	%rdi, %rsi
	call	nat_wide
	xchgq	%rdi, %rsi
3:	movq	(%rsi), %rax
	movq	24(%rsi), %rcx
	movslq	32(%rsi), %rdx
	movq	%rax, (%rdi)
	leaq	jlent(%rip), %rax
	movq	%rdx, 8(%rdi)
	movq	%rax, 16(%rdi)
	movq	%rcx, 24(%rdi)
	movq	%rdx, 32(%rdi)
	ret
4:	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	movq	%rsi, %rdi
	call	nat_unpack
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	jmp	1b
nat_lendl:					/* to `for`: it has to be a list */
	pushq	%rdi
	call	nat_lend
	popq	%rdi
	cmpl	$PKV, (%rdi)			/* nobody writes there while it goes on, and it gives each one away as a copy */
	jne	2f
	movq	$4, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
2:	movl	(%rdi), %eax
	cmpl	$4, %eax
	je	1f
	cmpl	$PKI, %eax
	jb	nat_nolist0
1:	ret
nat_nolist0:					/* Bytes: a list of their numbers, of the collector. Anything else is a mistake */
	cmpl	$6, %eax
	jne	nat_nolist
	leaq	sp_bytes(%rip), %rcx
	cmpq	%rcx, 16(%rdi)
	jne	nat_nolist
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	24(%rbx), %rdi
	call	by_root
	movq	%rax, %r12
	movq	%rdx, %r13
	leaq	8(,%rdx,8), %rdi
	call	gc_raw
	xorl	%ecx, %ecx
2:	cmpq	%r13, %rcx
	jae	3f
	movzbl	(%r12,%rcx), %edx
	movq	%rdx, (%rax,%rcx,8)
	incq	%rcx
	jmp	2b
3:	movq	$PKI, (%rbx)
	movq	%r13, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rax, 24(%rbx)
	movq	%r13, 32(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
nat_isl:					/* the same of a value that is there */
	movl	(%rdi), %eax
	cmpl	$4, %eax
	je	1b
	cmpl	$PKI, %eax
	jb	nat_nolist0
	cmpl	$PKF, %eax
	jbe	1b
	jmp	nat_unpack
	.bss
	.balign	8
jlent:	.skip	24				/* who gives those back takes 1 from its 16, as with a column */
	.text

/* the variable at rdi is a list like any other from now on. Its numbers are still known (nat_packed) */
	.globl	nat_unpack
	.type	nat_unpack, @function
nat_unpack:
	cmpl	$PKT, (%rdi)
	jae	8f
	call	nat_wide
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	(%rbx), %r12d
	movslq	32(%rbx), %r13
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movl	$1, %esi
	movl	$5, %ecx
	cmpl	$PKF, %r12d
	cmove	%ecx, %esi
	movq	24(%rbx), %rdi
	xorl	%ecx, %ecx
	movq	%rax, %rdx
1:	cmpq	%r13, %rcx
	jge	2f
	movl	%esi, (%rdx)
	movq	(%rdi,%rcx,8), %r8
	movq	%r8, 8(%rdx)
	addq	$40, %rdx
	incq	%rcx
	jmp	1b
2:	leal	-1(%rsi), %ecx			/* 1 or 4, as nat_packed is asked */
	cmpl	$5, %esi
	movl	$1, %esi
	cmove	%ecx, %esi
	leaq	jlent(%rip), %r8		/* lent: whoever has them may write others there */
	cmpq	%r8, 16(%rbx)
	je	3f
	movq	%rax, %r8
	shrq	$4, %r8
	movq	%rax, %rcx
	shrq	$16, %rcx
	xorq	%rcx, %r8
	leaq	(%r8,%r13,8), %r8
	addq	%rsi, %r8
	andl	$PKN-1, %r8d
	shlq	$5, %r8
	leaq	pk_tab(%rip), %rcx
	addq	%rcx, %r8
	movq	%rax, (%r8)
	movl	%r13d, 8(%r8)
	movl	%esi, 12(%r8)
	movq	%rdi, 16(%r8)
3:	movq	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	%rax, 24(%rbx)
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
8:	jne	9f
	movq	$2, (%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	ret
9:	cmpl	$PKR, (%rdi)
	je	nat_unrows
	cmpl	$PKV, (%rdi)
	je	10f
	movq	$12, (%rdi)
	ret
10:	cmpq	$1, 16(%rdi)
	je	11f
	movslq	32(%rdi), %rsi			/* lent: the other one goes on writing there */
	call	nat_vcopy
11:	movq	$4, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	ret
/* the variable at rdi, a list of values: they go to a place of its own with room for rsi, and it is a PKV. rdi and what is not lost in a call stay */
nat_vcopy:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	leaq	(%rsi,%rsi,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movslq	32(%rbx), %rcx
	movq	24(%rbx), %rsi
	movq	%rax, %rdi
	leaq	(%rcx,%rcx,4), %rcx
	QCOPY
	movslq	32(%rbx), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	shlq	$3, %rcx
	subq	%rcx, %rdi
	movq	%rdi, 24(%rbx)
	movq	%r12, 8(%rbx)
	movq	$1, 16(%rbx)
	movq	$PKV, (%rbx)
	movq	%rbx, %rdi
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* get: rdi where, rsi a list, rdx which */
nat_get:
	cmpl	$4, (%rsi)
	jne	3f
4:	movslq	32(%rsi), %rax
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
1:	movl	(%rsi), %edi			/* no list: there is nothing to give, and it is no 0 */
	call	nat_noget
2:	movq	%rdx, %rdi
	movq	%rax, %rsi
	jmp	get_out
3:	cmpl	$PKV, (%rsi)
	je	4b
	xchgq	%rdi, %rsi
	cmpl	$PKR, (%rdi)
	je	31f
	call	nat_wide
	xchgq	%rdi, %rsi
	movl	(%rsi), %ecx
	subl	$PKI, %ecx
	jb	1b
	movslq	32(%rsi), %rax
	cmpq	%rax, %rdx
	jae	2b
	leaq	1(,%rcx,4), %rcx		/* PKI 1, PKF 5 */
	movq	24(%rsi), %rax
	movq	(%rax,%rdx,8), %rax
	pxor	%xmm0, %xmm0
	movq	%rcx, (%rdi)
	movq	%rax, 8(%rdi)
	movups	%xmm0, 16(%rdi)
	movq	$0, 32(%rdi)
	ret

31:	pushq	%rsi
	pushq	%rdi
	pushq	%rdx
	call	nat_unrows
	popq	%rdx
	popq	%rsi
	popq	%rdi
	jmp	nat_get

/* len of a list, a map or a text; of anything else as the evaluator says it */
nat_len:
	movl	(%rdi), %ecx
	movslq	32(%rdi), %rax
	cmpl	$4, %ecx
	je	1f
	cmpl	$12, %ecx
	je	1f
	cmpl	$PKI, %ecx
	jae	1f
	cmpl	$2, %ecx
	jne	2f
	movq	16(%rdi), %rdi
	jmp	tlen
1:	ret
2:	cmpl	$6, %ecx
	jne	21f
	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rdi)
	jne	21f
	movq	24(%rdi), %rax
	movq	8(%rax), %rax
	ret
21:	leaq	jn_len(%rip), %rsi
	jmp	3f
nat_strlen:
	leaq	jn_slen(%rip), %rsi
	cmpl	$2, (%rdi)
	jne	1f
	movq	16(%rdi), %rdi
	jmp	tlen
1:	movq	32(%rdi), %rax
	cmpl	$PKT, (%rdi)
	jne	2f
	ret
2:	cmpl	$PKI, (%rdi)			/* a list or a map of only this variable */
	jb	3f
	pushq	%rsi
	pushq	%rdi
	pushq	%rdi
	call	nat_unpack
	popq	%rdi
	popq	%rdi
	popq	%rsi
3:	cmpl	$2, (%rdi)
	je	nat_strlen
	movl	$1, %edx
	jmp	nat_notext
	.section .rodata
jn_len:	.string	"len"
jn_slen: .string "str_len"
n_concat: .string "str_concat"
n_mapset: .string "map_set"
n_listset: .string "list_set"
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
	je	nat_noaddr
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

/* ---- values that are not numbers ------------------------------------------------------------------------------------------- */

	.macro	FRAME n
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8+\n, %rsp
	andq	$-16, %rsp
	.endm
	.macro	UNFRAME
	leaq	-40(%rbp), %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	.endm
	.macro	VCOPY from, to				/* rax xmm0 xmm1 */
	movq	(\from), %rax
	movq	%rax, (\to)
	movq	8(\from), %rax
	movq	%rax, 8(\to)
	movups	16(\from), %xmm1
	movq	32(\from), %rax
	movups	%xmm1, 16(\to)
	movq	%rax, 32(\to)
	.endm

/* what an argument is, for a kit: rdi where it goes, rsi 16: a value that is there  0 1 8 9: a constant of the program  2: a name */
	.globl	val_of, val_of_al
	.type	val_of, @function
val_of_al:
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	call	val_of
	leave
	ret
val_of:
	movl	(%rsi), %ecx
	cmpl	$16, %ecx
	jne	1f
	movq	8(%rsi), %rsi
	VCOPY	%rsi, %rdi
	movq	%rdi, %rax
	ret
1:	pxor	%xmm0, %xmm0
	movups	%xmm0, 16(%rdi)
	movl	$0, 32(%rdi)
	movq	8(%rsi), %rax
	movl	$1, %edx
	testl	%ecx, %ecx
	je	3f
	cmpl	$9, %ecx
	jne	2f
	movl	$5, %edx
	jmp	3f
2:	cmpl	$8, %ecx
	jne	4f
	movslq	%eax, %rax
	movl	$3, %edx
3:	movl	%edx, (%rdi)
	movq	%rax, 8(%rdi)
	movq	%rdi, %rax
	ret
4:	movq	16(%rsi), %rax
	cmpl	$1, %ecx
	jne	5f
	movl	$2, (%rdi)
	movq	$0, 8(%rdi)
	movq	%rax, 16(%rdi)
	movq	%rdi, %rax
	ret
5:	movq	%rax, %rsi
	cmpl	$2, %ecx
	je	nat_name
	ud2

/* the variable that is called rsi, of who called us: its value goes to rdi */
	.type	nat_name, @function
nat_name:
	FRAME	0
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rsi, %rdi
	call	surf_env_find
	testq	%rax, %rax
	je	1f
	leaq	8(%rax), %rcx
	cmpl	$PKI, (%rcx)
	jb	3f
	movq	%rcx, %r13
	movq	%rcx, %rdi
	call	nat_unpack
	movq	%r13, %rcx
3:	VCOPY	%rcx, %rbx
	jmp	9f
1:	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	surf_unbound
	testl	%eax, %eax
	jne	9f
	movq	%r12, %rsi
	call	unb_text
	call	die
9:	movq	%rbx, %rax
	UNFRAME
	ret
nat_unbound1:
	movq	%rdi, %rsi
nat_unbound:					/* rsi a name */
	andq	$-16, %rsp
	call	unb_text
	call	die
/* nobody gave a value to the name rsi: what die says of it > rdi. Keeps rsi */
	.globl	unb_text
	.type	unb_text, @function
unb_text:
	leaq	n_unb(%rip), %rdi
	xorl	%eax, %eax
	cmpb	$'n', 0(%rsi)
	jne	1f
	cmpb	$'e', 1(%rsi)
	jne	1f
	cmpb	$'x', 2(%rsi)
	jne	1f
	cmpb	$'t', 3(%rsi)
	jne	1f
	cmpb	$0, 4(%rsi)
	jne	1f
	leaq	n_unbn(%rip), %rdi
1:	ret
/* name rdi = the value rsi, of who called us */
	.type	nat_setname, @function
nat_setname:
	FRAME	0
	movq	%rdi, %r12
	movq	%rsi, %rbx
	call	surf_env_find
	testq	%rax, %rax
	jne	1f
	movq	%r12, %rsi
	call	unb_text
	call	die
1:	leaq	8(%rax), %rcx
	VCOPY	%rbx, %rcx
	UNFRAME
	ret

/* a record: rdi where, rsi what it is, rdx its fields (48: name, value), ecx how many */
	.globl	nat_rec, nat_push, nat_wide, nat_get
	.type	nat_rec, @function
nat_rec:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movslq	%ecx, %r13
	movl	$6, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rsi, 16(%rbx)
	movl	%ecx, 32(%rbx)
	leaq	(%r13,%r13,2), %rdi
	shlq	$4, %rdi
	call	aalloc
	movq	%rax, 24(%rbx)
	movq	%rax, %rdi
	movq	%r12, %rsi
	leaq	(%r13,%r13,2), %rcx
	addq	%rcx, %rcx
	QCOPY
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* Name(a, b): rdi where, rsi the name, rdx values, ecx how many */
	.type	nat_ctor, @function
nat_ctor:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rdx, %r12
	movslq	%ecx, %r13
	movl	$8, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rsi, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	%ecx, 32(%rbx)
	testl	%ecx, %ecx
	je	1f
	leaq	(%r13,%r13,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, 24(%rbx)
	movq	%rax, %rdi
	movq	%r12, %rsi
	leaq	(%r13,%r13,4), %rcx
	QCOPY
1:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the field rdx of the value rsi goes to rdi. Of what has no such field: its method */
	.type	nat_field, @function
nat_field:
	cmpl	$6, (%rsi)
	jne	surf_method
	leaq	sp_ten(%rip), %rax		/* a Ten has other things where a record has its fields */
	cmpq	%rax, 16(%rsi)
	je	surf_method
	movq	24(%rsi), %r8
	movl	32(%rsi), %ecx
	leaq	jr_recx(%rip), %rax		/* the names of json are never those of the program itself */
	cmpq	%rax, 16(%rsi)
	je	2f
1:	decl	%ecx
	js	2f
	cmpq	(%r8), %rdx
	je	8f
	addq	$48, %r8
	jmp	1b
2:	pushq	%rbx				/* the same name, written somewhere else */
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	24(%rsi), %r14
	movslq	32(%rsi), %r15
	leaq	jr_recx(%rip), %rax
	cmpq	%rax, 16(%rsi)
	jne	31f
	movq	%r14, %rdi			/* json with many */
	movq	%rdx, %rsi
	movl	%r15d, %edx
	call	jfind
	testq	%rax, %rax
	js	4f
	leaq	(%rax,%rax,2), %rax
	shlq	$4, %rax
	addq	%rax, %r14
	jmp	5f
31:	leaq	(%r15,%r15,2), %rax		/* the last one with that name, as map_or: json can have two */
	shlq	$4, %rax
	addq	%rax, %r14
3:	decl	%r15d
	js	4f
	subq	$48, %r14
	movq	(%r14), %rdi
	movzbl	(%r13), %eax			/* most names begin with something else */
	cmpb	(%rdi), %al
	jne	3b
	movq	%r13, %rsi
	call	qcmp
	testl	%eax, %eax
	je	5f
	jmp	3b
4:	xorl	%r14d, %r14d
5:	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movq	%r14, %r8
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	testq	%r8, %r8
	je	surf_method
8:	addq	$8, %r8
	VCOPY	%r8, %rdi
	ret

/* does the value rsi look like the pattern rdi? rdx where the next value that it binds goes > eax 1, rdx after them */
	.type	nat_match, @function
nat_match:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	xorl	%r14d, %r14d
	cmpl	$14, (%rbx)
	je	.Lnm_rec
	cmpl	$8, (%r12)
	jne	.Lnm_no
	movl	40(%rbx), %eax
	cmpl	32(%r12), %eax
	jne	.Lnm_no
	movq	16(%rbx), %rdi
	movq	16(%r12), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	.Lnm_no
1:	cmpl	40(%rbx), %r14d
	jge	.Lnm_yes
	movq	24(%rbx), %rax
	movq	(%rax,%r14,8), %rcx
	imulq	$40, %r14, %rsi
	addq	24(%r12), %rsi
	incl	%r14d
	movl	(%rcx), %eax
	testl	%eax, %eax
	je	2f
	cmpl	$15, %eax
	je	3f
	cmpl	$2, %eax
	jne	.Lnm_no
	movq	16(%rcx), %rax
	cmpw	$'_', (%rax)
	je	1b
	VCOPY	%rsi, %r13
	addq	$40, %r13
	jmp	1b
2:	cmpl	$1, (%rsi)
	jne	.Lnm_no
	movq	8(%rcx), %rax
	cmpq	8(%rsi), %rax
	jne	.Lnm_no
	jmp	1b
3:	movq	%rcx, %rdi
	movq	%r13, %rdx
	call	nat_match
	testl	%eax, %eax
	je	.Lnm_no
	movq	%rdx, %r13
	jmp	1b
.Lnm_rec:
	cmpl	$6, (%r12)
	jne	.Lnm_no
	movq	16(%rbx), %rdi
	movq	16(%r12), %rsi
	leaq	sp_ten(%rip), %rax
	cmpq	%rax, %rsi
	je	.Lnm_no
	testq	%rsi, %rsi
	je	4f
	call	qcmp
	testl	%eax, %eax
	jne	.Lnm_no
4:	cmpl	40(%rbx), %r14d
	jge	.Lnm_yes
	movl	32(%r12), %r15d
5:	decl	%r15d				/* the field with that name */
	js	.Lnm_no
	movslq	%r15d, %rax
	imulq	$48, %rax, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	movq	24(%rbx), %rsi
	movq	(%rsi,%r14,8), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	5b
	movslq	%r15d, %rsi
	imulq	$48, %rsi, %rsi
	addq	24(%r12), %rsi
	addq	$8, %rsi
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rcx
	incl	%r14d
	cmpb	$'#', (%rcx)
	je	6f
	cmpw	$'_', (%rcx)
	je	4b
	VCOPY	%rsi, %r13
	addq	$40, %r13
	jmp	4b
6:	cmpl	$1, (%rsi)
	jne	.Lnm_no
	movq	8(%rsi), %r15
	leaq	1(%rcx), %rdi
	call	atoi@PLT
	cltq
	cmpq	%rax, %r15
	jne	.Lnm_no
	jmp	4b
.Lnm_yes:
	movl	$1, %eax
	jmp	9f
.Lnm_no:
	xorl	%eax, %eax
9:	movq	%r13, %rdx
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a closure: rdi where, rsi what it is, rdx the variables of who makes it */
	.type	nat_clos, @function
nat_clos:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movslq	96(%rsi), %rax
	movl	$7, (%rbx)
	movq	$0, 8(%rbx)
	movq	%rsi, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	%eax, 32(%rbx)
	testl	%eax, %eax
	je	9f
	leaq	(%rax,%rax,4), %rdi
	shlq	$3, %rdi
	call	aalloc
	movq	%rax, 24(%rbx)
	movq	%rax, %rdi
	movl	96(%r12), %ecx
	movq	104(%r12), %rsi
	leaq	jdead(%rip), %r9
	pxor	%xmm0, %xmm0
1:	movslq	(%rsi), %rdx
	addq	$4, %rsi
	imulq	$48, %rdx, %rdx
	addq	%r13, %rdx
	cmpq	%r9, (%rdx)
	leaq	8(%rdx), %rdx
	jne	2f
	movq	$NOTYET, (%rdi)
	movq	$0, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	jmp	3f
2:	VCOPY	%rdx, %rdi
3:	addq	$40, %rdi
	decl	%ecx
	jne	1b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.set	NOTYET, 0x7fff				/* a variable that was not bound when the closure was made */

/* a value is called: rdi where the answer goes, rsi the value, rdx arguments, ecx how many */
	.globl	nat_callv
	.type	nat_callv, @function
nat_callv:
	movl	(%rsi), %eax
	cmpl	$7, %eax
	je	nat_callc
	cmpl	$10, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	cmpl	$9, %eax
	je	2f
	FRAME	0
	movl	%eax, %edi
	call	kg_kind
	movq	%rax, %rsi
	leaq	n_notc(%rip), %rdi
	xorl	%eax, %eax
	call	die
1:	movq	16(%rsi), %rsi
	jmp	nat_byname
2:	movq	16(%rsi), %r8			/* a method: what it is of, its name, the value */
	movq	24(%rsi), %r9
	movq	32(%rsi), %rsi
	jmp	nat_meth
	.type	nat_callc, @function
nat_callc:
	FRAME	0
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	16(%rsi), %r14
	movslq	32(%r14), %r15
	movl	%r15d, %eax
	subl	96(%r14), %eax
	cmpl	%eax, %ecx			/* more than it takes are nobody's */
	jl	8f
	imulq	$40, %r15, %rax
	addq	$15, %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %rdi
	movq	24(%r12), %rsi
	movslq	96(%r14), %rcx
	leaq	(%rcx,%rcx,4), %rcx
	rep movsq
	movq	%r13, %rsi
	movl	%r15d, %ecx
	subl	96(%r14), %ecx
	leaq	(%rcx,%rcx,4), %rcx
	rep movsq
	movq	%rbx, %rdi
	movq	%r14, %rsi
	movq	%rsp, %rdx
	movl	%r15d, %ecx
	call	*112(%r14)
	UNFRAME
	ret
8:	leaq	n_few(%rip), %rdi
	movl	%eax, %esi
	movl	%ecx, %edx
	xorl	%eax, %eax
	call	die

/* kit_call, for a function that only takes texts: rdi where, rsi its name, rdx its arguments, ecx how many */
	.type	nat_texts, @function
nat_texts:
	xorl	%r8d, %r8d
1:	cmpl	%ecx, %r8d
	jge	kit_call
	movq	(%rdx,%r8,8), %rax
	incq	%r8
	cmpl	$16, (%rax)			/* the value is there; what is written in the program was seen by --check */
	jne	1b
	movq	8(%rax), %rax
	cmpl	$2, (%rax)
	je	1b
	cmpl	$PKI, (%rax)
	jae	1b
	movq	%rax, %rdi
	movl	%r8d, %edx
	jmp	nat_notext
/* s = str_concat(s, x): nat_append (words.S), of two texts */
nat_app1:
	cmpl	$2, (%rdi)
	je	1f
	cmpl	$PKI, (%rdi)
	jb	2f
1:	cmpl	$2, (%rsi)
	je	nat_append
	cmpl	$PKI, (%rsi)
	jae	nat_append
	movq	%rsi, %rdi
	movl	$2, %edx
	jmp	3f
2:	movl	$1, %edx
3:	leaq	n_concat(%rip), %rsi
	jmp	nat_notext
/* str_concat: nat_cat (words.S), of two texts */
nat_cat1:
	movl	(%rsi), %eax
	cmpl	$2, %eax
	jne	3f
1:	movl	(%rdx), %eax
	cmpl	$2, %eax
	jne	4f
2:	jmp	nat_cat
3:	cmpl	$PKI, %eax
	jae	1b
	movq	%rsi, %rdi
	movl	$1, %edx
	jmp	5f
4:	cmpl	$PKI, %eax
	jae	2b
	movq	%rdx, %rdi
	movl	$2, %edx
5:	leaq	n_concat(%rip), %rsi
/* the value rdi is the argument edx of the function rsi, that takes a text there */
	.globl	nat_notext
nat_notext:
	andq	$-16, %rsp
	movl	(%rdi), %edi
	call	n_tagof
	movq	%rax, %rcx
	leaq	n_notext(%rip), %rdi
	xorl	%eax, %eax
	call	die

nat_noget:					/* get of a value of the kind edi */
	andq	$-16, %rsp
	call	n_tagof
	movq	%rax, %rsi
	leaq	n_noget(%rip), %rdi
	xorl	%eax, %eax
	call	die

/* the name of the function rdi with its module, m.f > rax */
	.type	jfull, @function
jfull:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	(%rbx), %rdi
	movq	8(%rbx), %rax
	testq	%rdi, %rdi
	je	9f
	call	strlen@PLT
	movq	%rax, %r12
	movq	8(%rbx), %rdi
	call	strlen@PLT
	leaq	2(%r12,%rax), %rdi
	call	jalloc
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	(%rbx), %rsi
	movq	%r12, %rcx
	rep movsb
	movb	$'.', (%rdi)
	incq	%rdi
	movq	8(%rbx), %rsi
	call	strcpy@PLT
	movq	%r13, %rax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a function by its name: rdi where, rsi the name, rdx arguments, ecx how many. One of the program, or a kit */
	.type	nat_byname, @function
nat_byname:
	FRAME	0
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movslq	%ecx, %r14
	movq	%rsi, %rdi
	call	find_fn
	testq	%rax, %rax
	je	2f
	cmpl	32(%rax), %r14d
	jne	1f
	movq	%rax, %r12
	movq	24(%rax), %r15			/* a list where it takes a L[F]: nobody could look at what it has before */
11:	decq	%r14
	js	13f
	movq	%r14, %rax
	shlq	$4, %rax
	addq	%r15, %rax
	cmpl	$5, 8(%rax)
	jne	11b
	cmpl	$4, 12(%rax)
	jne	11b
	imulq	$40, %r14, %rdi
	addq	%r13, %rdi
	movl	$1, %esi
	call	nat_asf
	jmp	11b
13:	movslq	32(%r12), %r14
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movl	%r14d, %ecx
	call	fn_call
	UNFRAME
	ret
1:	leaq	n_arity(%rip), %rdi
	movq	%r12, %rsi
	movl	32(%rax), %edx
	movl	%r14d, %ecx
	xorl	%eax, %eax
	call	die
2:	leaq	(%r14,%r14,2), %rax		/* 8 for a list, 16 for each */
	leaq	16(,%rax,8), %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	leaq	(%rsp,%r14,8), %rsi
	xorl	%ecx, %ecx
3:	cmpq	%r14, %rcx
	jge	4f
	movq	%rsi, (%rsp,%rcx,8)
	movq	$16, (%rsi)
	movq	%r13, 8(%rsi)
	addq	$16, %rsi
	addq	$40, %r13
	incq	%rcx
	jmp	3b
4:	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%rsp, %rdx
	movl	%r14d, %ecx
	call	kit_call
	UNFRAME
	ret

/* a.m(...): rdi where, rsi the value of a, rdx arguments, ecx how many, r8 the whole name */
	.type	nat_method, @function
nat_method:
	FRAME	16
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movq	%r8, %r15
	movl	(%rsi), %eax
	movq	16(%rsi), %rdi
	cmpl	$6, %eax
	je	1f
	cmpl	$8, %eax
	jne	2f
	call	surf_enum_of
	movq	16(%r12), %rdi
	testq	%rax, %rax
	cmovne	%rax, %rdi
1:	movq	%rdi, (%rsp)
	movq	%r15, %rdi
	movl	$'.', %esi
	call	strrchr@PLT
	leaq	1(%rax), %r9
	movq	(%rsp), %r8
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movl	%r14d, %ecx
	call	nat_meth
	UNFRAME
	ret
2:	movq	%rbx, %rdi			/* it has no methods: there is no such function */
	movq	%r15, %rsi
	movq	%r13, %rdx
	movl	%r14d, %ecx
	call	nat_byname
	UNFRAME
	ret
/* the same with r8 the type and r9 the method */
	.type	nat_meth, @function
nat_meth:
	FRAME	32
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movslq	%ecx, %r14
	movq	%r8, (%rsp)
	movq	%r9, 8(%rsp)
	movq	%r8, %rdi
	call	strlen@PLT
	movq	%rax, %r15
	movq	8(%rsp), %rdi
	call	strlen@PLT
	leaq	2(%r15,%rax), %rdi
	call	aalloc
	movq	%rax, 16(%rsp)
	movq	%rax, %rdi
	movq	(%rsp), %rsi
	movq	%r15, %rcx
	rep movsb
	movb	$'.', (%rdi)
	incq	%rdi
	movq	8(%rsp), %rsi
	call	strcpy@PLT
	movq	16(%rsp), %r15
	leaq	1(%r14), %rax			/* the value is its first argument */
	imulq	$40, %rax, %rax
	addq	$15, %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %rdi
	movq	%r12, %rsi
	movl	$5, %ecx
	rep movsq
	movq	%r13, %rsi
	leaq	(%r14,%r14,4), %rcx
	rep movsq
	movq	%rbx, %rdi
	movq	%r15, %rsi
	movq	%rsp, %rdx
	leal	1(%r14), %ecx
	call	nat_byname
	UNFRAME
	ret

/* the function rsi takes r9 as argument ecx+1, and gets the value rdi */
nat_noarg:
	andq	$-16, %rsp
	call	nat_what
	movq	%rax, %r8
	leal	1(%rcx), %ecx
	movq	%r9, %rdx
	movq	8(%rsi), %rsi
	leaq	nl_arg(%rip), %rdi
	xorl	%eax, %eax
	call	die
	.section .rodata
nl_arg:	.string	"E319: `%s` takes %s as argument %d, and here it gets %s"
nl_i:	.string	"I"
nl_b:	.string	"B"
nl_f:	.string	"F"
	.text

/* a call whose arguments are not of the kinds that the function says, as those that come from json: the same function, made so that it
 * takes anything. rdi rsi rdx ecx as for fn_call */
	.type	nat_loose, @function
nat_loose:
	FRAME	16
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movl	%ecx, %r14d
	movq	24(%rsi), %rax			/* None is no number and no B: it ends here, and not where the function works with it */
	xorl	%ecx, %ecx
	movq	%rdx, %rdi
1:	cmpl	32(%rsi), %ecx
	jge	3f
	testl	$~8, (%rdi)
	jne	2f
	movl	8(%rax), %r8d
	leaq	nl_i(%rip), %r9
	cmpl	$1, %r8d
	je	nat_noarg
	leaq	nl_b(%rip), %r9
	cmpl	$3, %r8d
	je	nat_noarg
	leaq	nl_f(%rip), %r9
	cmpl	$4, %r8d
	je	nat_noarg
2:	addq	$16, %rax
	addq	$40, %rdi
	incl	%ecx
	jmp	1b
3:	movq	24(%rsi), %rax			/* an I where it takes an F: with that F it is a call like any other */
	movl	32(%rsi), %ecx
4:	decl	%ecx
	js	9f
	cmpl	$4, 8(%rax)
	jne	5f
	cmpl	$1, (%rdx)
	je	6f
5:	addq	$16, %rax
	addq	$40, %rdx
	jmp	4b
6:	movslq	32(%r12), %r15			/* they are of who calls: a copy */
	imulq	$40, %r15, %rax
	addq	$15, %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %rdi
	movq	%r13, %rsi
	leaq	(%r15,%r15,4), %rcx
	rep movsq
	movq	%rsp, %r13
7:	decq	%r15
	js	8f
	movq	%r15, %rax
	shlq	$4, %rax
	addq	24(%r12), %rax
	cmpl	$4, 8(%rax)
	jne	7b
	imulq	$40, %r15, %rdi
	addq	%r13, %rdi
	xorl	%esi, %esi
	call	nat_asf
	jmp	7b
8:	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movl	%r14d, %ecx
	call	fn_call
	UNFRAME
	ret
9:
	leaq	jloose(%rip), %r15
	movq	(%r15), %rax
1:	testq	%rax, %rax
	je	2f
	cmpq	%r12, 8(%rax)
	je	3f
	movq	(%rax), %rax
	jmp	1b
2:	movl	$3, %esi
	call	nat_pages
	movl	$1, jgeneric(%rip)
	movl	$0, jplain(%rip)
	movq	%r12, %rdi
	call	jcompile
	movl	$0, jgeneric(%rip)
	movq	%rax, (%rsp)
	movl	$5, %esi
	call	nat_pages
	movl	$24, %edi			/* next, function, code */
	call	malloc@PLT
	movq	(%r15), %rcx
	movq	%rcx, (%rax)
	movq	%r12, 8(%rax)
	movq	(%rsp), %rcx
	movq	%rcx, 16(%rax)
	movq	%rax, (%r15)
3:	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	movl	%r14d, %ecx
	call	*16(%rax)
	UNFRAME
	ret
	.local	jloose
	.comm	jloose, 8, 8

/* contracts: rdi the name of the function */
nat_pre:
	movq	%rdi, %rsi
	leaq	n_pre(%rip), %rdi
	jmp	1f
nat_post:
	movq	%rdi, %rsi
	leaq	n_post(%rip), %rdi
1:	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
/* @fuel: rdi how much, rsi the name of the function */
nat_fuelset:
	testq	%rdi, %rdi
	jg	1f
	leaq	n_fuel(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
1:	movslq	call_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	2f
	leaq	sp_fuelarr(%rip), %rcx
	movq	%rdi, -8(%rcx,%rax,8)
	ret
2:	leaq	n_fueldeep(%rip), %rdi		/* there is no place to count it: better no answer than one without a limit */
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
/* one step (jstep) */
nat_fuel:
	movslq	call_depth(%rip), %rax
	cmpq	$4095, %rax
	ja	1f
	leaq	sp_fuelarr(%rip), %rcx
	decq	-8(%rcx,%rax,8)
	js	2f
1:	ret
2:	leaq	n_fuel0(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
/* lyn prof counts the call of rdi */
nat_prof:
	pushq	%r15
	movq	%rdi, %r15
	call	prof_call
	popq	%r15
	ret
/* the value rdi goes where an F was declared, inside of esi lists: each I in it is made the F that it is. One that no F is ends the program. The
 * list is another one when something changes: others may have it */
	.globl	nat_asf
	.type	nat_asf, @function
nat_asf:
	testl	%esi, %esi
	jne	1f
	cmpl	$1, (%rdi)
	jne	9f
	movq	8(%rdi), %rax
	cvtsi2sdq	%rax, %xmm0
	movabsq	$0x43e0000000000000, %rcx	/* 2^63 comes back as another one */
	movq	%xmm0, %rdx
	cmpq	%rcx, %rdx
	je	8f
	cvttsd2siq	%xmm0, %rcx
	cmpq	%rcx, %rax
	jne	8f
	movl	$5, (%rdi)
	movq	%rdx, 8(%rdi)
9:	ret
8:	movq	%rax, %rsi
	leaq	n_exact(%rip), %rdi
	andq	$-16, %rsp
	xorl	%eax, %eax
	call	die
1:	cmpl	$4, (%rdi)
	jne	9b
	movslq	32(%rdi), %rcx
	movq	24(%rdi), %rdx
	cmpl	$1, %esi			/* is there any? Nearly never */
	jne	3f
2:	decq	%rcx
	js	9b
	cmpl	$1, (%rdx)
	leaq	40(%rdx), %rdx
	jne	2b
3:	FRAME	0
	movq	%rdi, %rbx
	leal	-1(%rsi), %r12d
	movslq	32(%rdi), %r13
	testq	%r13, %r13
	jle	5f
	imulq	$40, %r13, %rdi
	call	aalloc
	movq	%rax, %r14
	movq	24(%rbx), %rsi
	movq	%rax, %rdi
	leaq	(%r13,%r13,4), %rcx
	rep movsq
	movq	%r14, 24(%rbx)
4:	movq	%r14, %rdi
	movl	%r12d, %esi
	call	nat_asf
	addq	$40, %r14
	decq	%r13
	jne	4b
5:	UNFRAME
	ret
/* a list for esi things, with nothing in it yet, at rdi */
nat_room4:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	$4, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	movq	$0, 24(%rbx)
	movl	$0, 32(%rbx)
	movl	%esi, %edi
	imulq	$40, %rdi, %rdi
	call	aalloc
	movq	%rax, 24(%rbx)
	popq	%rbx
	ret
/* the list rdi gets rsi as its next thing */
nat_put:
	movslq	32(%rdi), %rcx
	incl	32(%rdi)
	imulq	$40, %rcx, %rcx
	addq	24(%rdi), %rcx
	VCOPY	%rsi, %rcx
	ret
	.section .rodata
n_nonum: .string "E320: `%c` is for numbers, and here it gets %s"
n_nocmp: .string "E321: `%s` compares two numbers or two texts, and here it gets %s and %s"
ja_name: .string "assert"
ja_eq: .string "=="
ja_ne: .string "!="
ja_lt: .string "<"
ja_gt: .string ">"
ja_le: .string "<="
ja_ge: .string ">="
ja_num: .string "%lld"
ja_true: .string "true"
ja_false: .string "false"
ja_join: .string "%s%s%s"
ja_msg: .string "assert failed: %s: %s and %s"
n_lt:	.string	"<"
n_gt:	.string	">"
n_le:	.string	"<="
n_ge:	.string	">="
n_noget: .string "E319: `get` takes L as argument 1, and here it gets %s"
n_notext: .string "E319: `%s` takes S as argument %d, and here it gets %s"
	.balign	4
n_tags:	.long	n_tag0-n_tags, n_tagi-n_tags, n_tags_-n_tags, n_tagb-n_tags, n_tagl-n_tags, n_tagf-n_tags, n_tagr-n_tags, n_tagc-n_tags
	.long	n_tago-n_tags, n_tagc-n_tags, n_tagc-n_tags, n_tagf-n_tags, n_tagm-n_tags
n_tag0:	.string	"something else"
n_tagi:	.string	"I"
n_tago:	.string	"None, or a value of an enum"
n_tags_: .string "S"
n_tagb:	.string	"B"
n_tagl:	.string	"L"
n_tagf:	.string	"F"
n_tagr:	.string	"a record"
n_tagc:	.string	"a function"
n_tagm:	.string	"M"
jtexts:	.string	"write_file"
	.string	"join3"
	.string	"str_concat"
	.string	"str_len"
	.byte	0
n_exact: .string "E317: no F is %lld: they have 53 bits"
n_unb:	.string	"E311: unbound %s"
n_unbn:	.string	"E311: unbound %s (it is a name as any other: the next round of a loop is `continue`)"
n_notc:	.string	"E319: only a function can be called, and here it is %s"
n_few:	.string	"E303: a closure takes %d argument(s), it got %d"
n_arity: .string "E303: %s takes %d argument(s), it got %d"
n_pre:	.string	"E503: precondition failed in %s"
n_post:	.string	"E503: postcondition failed in %s"
n_fuel:	.string	"E504: fuel exhausted in %s"
n_fuel0: .string "E504: fuel exhausted"
n_fueldeep: .string "E504: @fuel cannot be counted more than 4095 calls deep"
n_big:	.string	"E518: %s.%s is too big: more than 2000 variables, or no room for its code"
n_noroom: .string "no room for machine code"
n_ret:	.string	"ret"
n_grad:	.string	"grad"
n_resource: .string "resource_compute"
n_jvp:	.string	"jvp"
	.text

/* #1010: while lyn code compiles its function, each mark of a line that the code gets is kept here: where it is, and the line.
 * Code that was taken back (a loop made again) takes its marks back too. eax the line; r11 and the flags are lost */
	.set	CODE_MAX, 65536
	.comm	code_rec, 4, 4
	.comm	code_n, 4, 4
	.comm	code_full, 4, 4
	.pushsection .bss.zz,"aw",@nobits
	.balign	8
code_tab: .skip	16*CODE_MAX
	.popsection
	.globl	code_mark
	.type	code_mark, @function
code_mark:
	cmpl	$0, code_rec(%rip)
	jne	1f
	ret
1:	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	movq	jp(%rip), %rdx
	leaq	code_tab(%rip), %rsi
	movslq	code_n(%rip), %rcx
2:	testq	%rcx, %rcx
	je	3f
	movq	%rcx, %r11
	shlq	$4, %r11
	cmpq	%rdx, -16(%rsi,%r11)
	jb	3f
	decq	%rcx
	jmp	2b
3:	cmpq	$CODE_MAX, %rcx
	jb	4f
	movl	$1, code_full(%rip)
	jmp	5f
4:	movq	%rcx, %r11
	shlq	$4, %r11
	movq	%rdx, (%rsi,%r11)
	movl	%eax, 8(%rsi,%r11)
	incq	%rcx
5:	movl	%ecx, code_n(%rip)
	popq	%rsi
	popq	%rdx
	popq	%rcx
	ret
	.size	code_mark, .-code_mark

/* #1010: lyn code FILE FN prints the machine code of one function: rows of 16 bytes, each with how far it is from the start, and
 * before each block the Lyn file and line it came from (a function written where it is called has its own lines). FN is a name, or
 * module.name; a name that more than one module has is an error that names them */
	.globl	code_show
	.type	code_show, @function
code_show:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rdi, %r15
	movl	$46, %esi
	call	strrchr@PLT
	movq	%rax, %r14			/* the point of module.name, or 0 */
	movq	$0, (%rsp)			/* the one found */
	movl	$0, 8(%rsp)			/* how many */
	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	8f
	movslq	%ebx, %rax
	leaq	(%rax,%rax,2), %rax
	salq	$5, %rax
	addq	fns(%rip), %rax
	movq	%rax, %r12
	movq	8(%rax), %rdi
	testq	%rdi, %rdi
	je	7f
	testq	%r14, %r14
	jne	11f
	movq	%r15, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	7f
	jmp	2f
11:	leaq	1(%r14), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	7f
	movq	%r12, %rdi
	call	code_mod
	movq	%rax, %rdi
	movq	%r14, %rdx
	subq	%r15, %rdx
	movq	%rdx, %rbp
	movq	%r15, %rsi
	call	strncmp@PLT
	testl	%eax, %eax
	jne	7f
	movq	%r12, %rdi
	call	code_mod
	cmpb	$0, (%rax,%rbp)
	jne	7f
2:	incl	8(%rsp)
	cmpl	$1, 8(%rsp)
	jne	3f
	movq	%r12, (%rsp)
	jmp	7f
3:	cmpl	$2, 8(%rsp)
	jne	4f
	movq	stderr(%rip), %rdi
	leaq	c_many(%rip), %rsi
	movq	%r15, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	(%rsp), %rdi
	call	code_name_err
4:	movq	%r12, %rdi
	call	code_name_err
7:	incl	%ebx
	jmp	1b
8:	cmpl	$1, 8(%rsp)
	je	20f
	jg	81f
	movq	stderr(%rip), %rdi
	leaq	c_miss(%rip), %rsi
	movq	%r15, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %edi
	call	exit@PLT
81:	movq	stderr(%rip), %rdi
	leaq	c_which(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	movl	$1, %edi
	call	exit@PLT
20:	movq	(%rsp), %r12
	call	nat_boot
	movl	$3, %esi
	call	nat_pages
	movl	$0, code_n(%rip)
	movl	$0, code_full(%rip)
	movl	$1, code_rec(%rip)
	movq	%r12, %rdi
	call	jcompile
	movl	$0, code_rec(%rip)
	movq	%rax, %r13			/* its start */
	movq	code_upto(%rip), %r14
	cmpq	%r13, %r14
	ja	21f
	movq	jp(%rip), %r14
21:	movq	%r12, %rdi
	call	code_mod
	movq	stdout(%rip), %rdi
	leaq	c_fn(%rip), %rsi
	movq	%rax, %rdx
	movq	8(%r12), %rcx
	movq	%r14, %r8
	subq	%r13, %r8
	xorl	%eax, %eax
	call	fprintf@PLT
	movq	%r13, 16(%rsp)			/* the start, for how far */
	movl	$-1, 8(%rsp)			/* the line said last: the same one again is not said */
	xorl	%ebp, %ebp			/* the next mark */
	xorl	%ebx, %ebx			/* bytes in this row */
3:	cmpq	%r14, %r13
	jae	9f
	xorl	%r15d, %r15d			/* the line of this place, 0 none */
30:	cmpl	code_n(%rip), %ebp
	jge	32f
	movslq	%ebp, %rax
	shlq	$4, %rax
	leaq	code_tab(%rip), %rcx
	cmpq	%r13, (%rcx,%rax)
	ja	32f
	jb	31f
	movl	8(%rcx,%rax), %r15d
	orl	$0x80000000, %r15d		/* a mark is here */
31:	incl	%ebp
	jmp	30b
32:	testl	%r15d, %r15d
	je	34f
	andl	$0x7fffffff, %r15d
	cmpl	8(%rsp), %r15d
	je	34f
	movl	%r15d, 8(%rsp)
	testl	%ebx, %ebx
	je	33f
	movq	stdout(%rip), %rdi
	leaq	c_nl(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	xorl	%ebx, %ebx
33:	movl	%r15d, %edi
	andl	$0x7fffffff, %edi
	call	dbg_unpack
	movq	stdout(%rip), %rdi
	leaq	c_at(%rip), %rsi
	movl	%edx, %ecx
	movq	%rax, %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
34:	testl	%ebx, %ebx
	jne	35f
	movq	stdout(%rip), %rdi
	leaq	c_off(%rip), %rsi
	movq	%r13, %rdx
	subq	16(%rsp), %rdx
	xorl	%eax, %eax
	call	fprintf@PLT
35:	movzbl	(%r13), %edx
	movq	stdout(%rip), %rdi
	leaq	c_hex(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	incq	%r13
	incl	%ebx
	cmpl	$16, %ebx
	jl	3b
	movq	stdout(%rip), %rdi
	leaq	c_nl(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
	xorl	%ebx, %ebx
	jmp	3b
9:	testl	%ebx, %ebx
	je	91f
	movq	stdout(%rip), %rdi
	leaq	c_nl(%rip), %rsi
	xorl	%eax, %eax
	call	fprintf@PLT
91:	cmpl	$0, code_full(%rip)
	je	92f
	movq	stderr(%rip), %rdi
	leaq	c_full(%rip), %rsi
	movl	$CODE_MAX, %edx
	xorl	%eax, %eax
	call	fprintf@PLT
92:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.size	code_show, .-code_show

/* rdi a function > rax the name of its module; the program itself is main */
	.type	code_mod, @function
code_mod:
	movq	(%rdi), %rax
	testq	%rax, %rax
	jne	1f
	leaq	c_main(%rip), %rax
1:	ret
	.size	code_mod, .-code_mod

/* rdi a function: "  module.name" on stderr */
	.type	code_name_err, @function
code_name_err:
	pushq	%rbx
	movq	%rdi, %rbx
	call	code_mod
	movq	stderr(%rip), %rdi
	leaq	c_one(%rip), %rsi
	movq	%rax, %rdx
	movq	8(%rbx), %rcx
	xorl	%eax, %eax
	call	fprintf@PLT
	popq	%rbx
	ret
	.size	code_name_err, .-code_name_err
	.section .rodata
c_miss:	.string	"lyn code: there is no function `%s`\n"
c_many:	.string	"lyn code: more than one module has `%s`:\n"
c_one:	.string	"  %s.%s\n"
c_which: .string "say which, as module.name\n"
c_full:	.string	"lyn code: only the first %d marks of lines were kept\n"
c_main:	.string	"main"
c_fn:	.string	"%s.%s, %ld bytes\n"
c_at:	.string	"%s:%d\n"
c_off:	.string	"  %04lx "
c_hex:	.string	" %02x"
c_nl:	.string	"\n"
	.text

	.text
/* rdi a function that is none of the program: 128 bytes and 0 in 96, as jclos makes one > rax its code */
	.globl	nat_alone, nat_share
	.type	nat_alone, @function
nat_alone:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	$3, %esi
	call	nat_pages
	movl	$-1, jplain(%rip)
	movq	%rbx, %rdi
	call	jcompile
	movq	%rax, %rbx
	call	nat_shut
	movq	%rbx, %rax
	popq	%rbx
	ret
/* the pages of the code run again: after a function that could not be made too */
	.globl	nat_shut
nat_shut:
	subq	$8, %rsp
	movl	$5, %esi
	call	nat_pages
	addq	$8, %rsp
	ret
