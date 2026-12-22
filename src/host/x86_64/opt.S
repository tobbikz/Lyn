/* Code that is fast: functions and loops that only work with numbers, compiled a second time and better.
 *
 * jit.S makes code as it reads. Here a program becomes a list of small steps first (oV), each with a value that never changes; of each
 * number it is known between which two it is. With that: a sum that cannot overflow is not asked, a step that was done already is not
 * done again (nor the call of a function that only computes), what does not change in a loop is done before it, small functions are
 * written where they are called, and each value has a register of its own while it is needed.
 *
 * What cannot be made here is not an error: opt_fn and opt_loop say 0, and the code of jit.S stays. The code of jit.S is also where
 * we go when there are so many calls inside of each other that the limit may be near: there each call counts.
 *
 * A step has 64 bytes and is called by where it is in oV. 0 is none.
 */
	.section .note.GNU-stack,"",@progbits
	.set	OP, 0				/* byte: what it does */
	.set	TY, 1				/* byte: 0 a whole number, 1 a Float */
	.set	FL, 2				/* byte */
	.set	CC, 3				/* byte: the condition of a comparison; which division; bytes of memory */
	.set	A, 4
	.set	B, 8
	.set	LN, 12				/* its line */
	.set	IM, 16
	.set	LO, 24				/* no less than, no more than */
	.set	HI, 32
	.set	NX, 40				/* the next one */
	.set	RG, 44				/* where: 0.. register  16.. xmm  64.. of the frame  2^28.. address; -1 nowhere */
	.set	PS, 48				/* place in the list; before that, how many loops it is in */
	.set	EN, 52				/* the last place that needs it */
	.set	MV, 56				/* moves of a jump, of a phi; where it was written, for errors */
	.set	US, 60				/* how much it is used */

	.set	F_TRAP, 1
	.set	F_LIVE, 2
	.set	F_KEEP, 4
	.set	F_FLO, 8			/* compares Floats */
	.set	F_NEG1, 16			/* the divisor may be -1 */
	.set	F_BE, 32

	.set	O_CONST, 1
	.set	O_FCONST, 2
	.set	O_PARAM, 3
	.set	O_PHI, 4
	.set	O_ADD, 5
	.set	O_SUB, 6
	.set	O_MUL, 7
	.set	O_DIV, 8
	.set	O_FADD, 9
	.set	O_FSUB, 10
	.set	O_FMUL, 11
	.set	O_FDIV, 12
	.set	O_ITOF, 13
	.set	O_DIVC, 14
	.set	O_SET, 15
	.set	O_FMA, 16
	.set	O_LOAD, 17
	.set	O_STORE, 18
	.set	O_MATH, 19
	.set	O_CALL, 20
	.set	O_BR, 21
	.set	O_JMP, 22
	.set	O_LABEL, 23
	.set	O_RET, 24
	.set	O_OUT, 25
	.set	O_PRE, 26
	.set	O_END, 27
	.set	O_AND, 28			/* with the number IM */
	.set	O_TAIL, 29
	.set	O_NEXT, 31			/* the line of a call that ends the function: one more call, without a new frame */
	.set	O_ELEM, 32			/* number B of the numbers at A */
	.set	O_BOUND, 33			/* A is from 0 on and below B, or it is an error */
	.set	O_PUSH, 34			/* the list whose variable is at A, and that has IM numbers now, gets B. IM is changed where it is, and is told to the variable by O_OUT */
	.set	O_SUM, 35			/* IM and the B numbers at A, added */
	.set	O_MORE, 36			/* A and 1 more when the comparison IM (in no list, < > <= >= of numbers that are not below 0) is true */
	.set	O_SEL, 30			/* A when the comparison IM (in no list) is true, B otherwise */

	.set	OMAX, 6144
	.set	MEMO, 8192
	.set	ONV, 62				/* variables at most */
	.set	OENV, 131072
	.set	OMOV, 16384
	.set	OADDR, 0x10000000

	.pushsection .bss.zz,"aw",@nobits
	.balign	64
oV:	.skip	64*OMAX
oEn:	.skip	4*OENV				/* what each variable is, for each jump */
oM:	.skip	20*OMOV				/* 0 phi  4 its value  8 next of the jump  12 next of the phi  16 the jump */
oI:	.skip	12*8192				/* who comes to a place: 0 the jump  4 variables  8 next */
oJ:	.skip	32*4096				/* a place: 0 how many come  4 the first  8 12 16 what is true there: a, b, condition */
oA:	.skip	4*8192				/* arguments */
oAv:	.skip	4*4096				/* what was computed and may be used again */
oU:	.skip	24*8192				/* what is known now, as it was */
oC:	.skip	4*2048				/* constants */
oL:	.skip	24*2048				/* functions written where they are called: 0 of whom  4 line of the call  8 how deep  16 function */
oSi:	.skip	12*2048				/* marks: 0 where it goes in the code  4 line  8 level */
oS:	.skip	16*4096				/* ends: 0 label  4 line  8 level  12 which */
oWk:	.skip	4*OMAX
oLp:	.skip	16*64				/* the loops that we are in: 0 the step before it  */
oLs:	.skip	16*1024				/* all loops: 0 first step  4 last  8 12 their places */
oCp:	.skip	4*4096				/* where the calls are */
oPd:	.skip	4*256
oPs:	.skip	4*256
oPure:	.skip	8192				/* of each function: 1 it only computes  2 it does not  3 being looked at */
oNoin:	.skip	8192				/* 1 it cannot be written where it is called */
	.balign	64
omemo:	.skip	64*MEMO				/* 0 whose answer (its number + 1)  8 16 24 its arguments  32 the answer */
	.popsection
	.bss
	.balign	8
osp:	.skip	8				/* the stack, for who gives up */
obrbp:	.skip	8
oroot:	.skip	8				/* the function being made */
obase0:	.skip	8				/* its code by jit.S */
oself:	.skip	8				/* its entry */
olo:	.skip	8
ohi:	.skip	8
on:	.skip	4
otail:	.skip	4
odep:	.skip	4
odead:	.skip	4
onv:	.skip	4
oenv:	.skip	4
oenx:	.skip	4
omn:	.skip	4
oin:	.skip	4
ojn:	.skip	4
oan:	.skip	4
oavn:	.skip	4
oun:	.skip	4
ocn:	.skip	4
oln:	.skip	4
osn:	.skip	4
obias:	.skip	4				/* how many places lower than usual rsp is */
osin:	.skip	4
olsn:	.skip	4
ocpn:	.skip	4
opn:	.skip	4
olvl:	.skip	4
oretj:	.skip	4
obrk:	.skip	4
ocon:	.skip	4
oreg:	.skip	4				/* 1 a loop, 0 a function */
oplain:	.skip	4				/* the next call is not written here */
odmax:	.skip	4
ocalls:	.skip	4
ousd:	.skip	4				/* registers used */
onsp:	.skip	4				/* places in the frame */
oframe:	.skip	4
other:	.skip	4				/* where a function begins again when it ends by calling itself, 0 it does not */
o13:	.skip	4				/* the place of r13 as it was */
obase:	.skip	4
oposn:	.skip	4
oseq:	.skip	4				/* it is another one whenever something is known or forgotten */
otemp:	.skip	4				/* rcx, or rax when an argument goes to rcx: for a ring of moves */
oguard:	.skip	4
oend:	.skip	4
oold:	.skip	4
	.globl	opt_fma
opt_fma: .skip	4				/* 1 this processor has it, 2 not */
oagn:	.skip	4
	.globl	opt_on
omissed: .skip	4*8192
opt_on:	.skip	4
	.text

	.macro	IN n=8
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	%rbp
	subq	$\n, %rsp
	.endm
	.macro	OUT n=8
	addq	$\n, %rsp
	popq	%rbp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.endm
	.macro	MN r
	movabsq	$-9223372036854775808, \r
	.endm
	.macro	MX r
	movabsq	$9223372036854775807, \r
	.endm
	.macro	EM b:vararg
	call	jem
	.byte	99f-98f
98:	.byte	\b
99:
	.endm

/* ---- steps ------------------------------------------------------------------------------------------------------------------- */

/* it cannot be done here */
	.globl	opt_no
opt_no:
ono:	movl	olvl(%rip), %eax		/* because of a function that was being written here: another time without it */
	testl	%eax, %eax
	je	1f
	leaq	oL(%rip), %rcx
	movq	16(%rcx,%rax), %rax
	call	jindex
	cmpl	$8192, %eax
	jae	1f
	leaq	oNoin(%rip), %rcx
	movb	$1, (%rcx,%rax)
	movl	$1, %eax
	jmp	2f
1:	xorl	%eax, %eax
2:	movq	osp(%rip), %rsp
	jmp	ogiven

/* edi what | type<<8 | flags<<16 | condition<<24, esi a, edx b > eax. It is in no list yet */
onew:
	movl	on(%rip), %eax
	cmpl	$64*(OMAX-4), %eax
	jae	ono
	addl	$64, on(%rip)
	leaq	oV(%rip), %rcx
	addq	%rax, %rcx
	movl	%edi, (%rcx)
	movl	%esi, A(%rcx)
	movl	%edx, B(%rcx)
	movl	jline(%rip), %r8d
	movl	%r8d, LN(%rcx)
	movq	$0, IM(%rcx)
	MN	%r8
	movq	%r8, LO(%rcx)
	notq	%r8
	movq	%r8, HI(%rcx)
	movl	$0, NX(%rcx)
	movl	$-1, RG(%rcx)
	movl	odep(%rip), %r8d
	movl	%r8d, PS(%rcx)
	movl	$0, EN(%rcx)
	movl	olvl(%rip), %r8d
	movl	%r8d, MV(%rcx)
	movl	$0, US(%rcx)
	ret
/* eax goes last in the list */
oadd:	leaq	oV(%rip), %rcx
	movl	otail(%rip), %edx
	movl	%eax, NX(%rcx,%rdx)
	movl	%eax, otail(%rip)
	ret

/* rdi a number > eax */
oconst:	movl	$O_CONST, %esi
	jmp	1f
ofconst: movl	$O_FCONST|0x100, %esi
1:	leaq	oC(%rip), %r8
	leaq	oV(%rip), %r9
	movl	ocn(%rip), %ecx
2:	decl	%ecx
	js	3f
	movl	(%r8,%rcx,4), %eax
	cmpq	%rdi, IM(%r9,%rax)
	jne	2b
	cmpb	%sil, (%r9,%rax)
	jne	2b
	ret
3:	cmpl	$2047, ocn(%rip)
	jae	ono
	pushq	%rdi
	movl	%esi, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	popq	%rdi
	leaq	oV(%rip), %rcx
	addq	%rax, %rcx
	movq	%rdi, IM(%rcx)
	movl	$0, PS(%rcx)
	cmpb	$O_CONST, (%rcx)
	jne	4f
	movq	%rdi, LO(%rcx)
	movq	%rdi, HI(%rcx)
4:	movslq	ocn(%rip), %rcx
	leaq	oC(%rip), %r8
	movl	%eax, (%r8,%rcx,4)
	incl	ocn(%rip)
	ret

/* the step edi esi edx, if it was done already, or a new one with olo and ohi. What does not change in the loop goes before it > eax */
omk:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	andl	$0xff00ffff, %edi
	leaq	oAv(%rip), %r8
	leaq	oV(%rip), %r9
	movl	oavn(%rip), %ecx
	movl	$200, %r10d
1:	decl	%ecx
	js	3f
	decl	%r10d
	js	3f
	movl	(%r8,%rcx,4), %eax
	movl	(%r9,%rax), %edx
	andl	$0xff00ffff, %edx
	cmpl	%edi, %edx
	jne	1b
	cmpl	%r12d, A(%r9,%rax)
	jne	1b
	cmpl	%r13d, B(%r9,%rax)
	jne	1b
	jmp	9f
3:	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	onew
	movl	%eax, %r14d
	leaq	oV(%rip), %r9
	movq	olo(%rip), %rcx
	movq	%rcx, LO(%r9,%rax)
	movq	ohi(%rip), %rcx
	movq	%rcx, HI(%r9,%rax)
	testl	$F_TRAP<<16, %ebx
	jne	5f
	cmpb	$O_DIV, %bl			/* by something that is not 0 in the loop, but may be before it */
	je	5f
	cmpb	$O_ELEM, %bl
	je	5f
	movl	PS(%r9,%r12), %ecx
	testl	%r13d, %r13d
	je	4f
	movl	PS(%r9,%r13), %edx
	cmpl	%ecx, %edx
	cmova	%edx, %ecx
4:	cmpl	odep(%rip), %ecx
	jae	5f
	movl	%ecx, PS(%r9,%rax)
	leaq	oLp(%rip), %r8
	incl	%ecx
	shll	$4, %ecx
	addq	%rcx, %r8
	movl	(%r8), %edx
	movl	NX(%r9,%rdx), %ecx
	movl	%ecx, NX(%r9,%rax)
	movl	%eax, NX(%r9,%rdx)
	movl	%eax, (%r8)
	jmp	6f
5:	call	oadd
6:	movl	%r14d, %eax
	call	oput
	movl	%r14d, %eax
9:	OUT
oput:	movslq	oavn(%rip), %rcx		/* eax may be used again */
	cmpl	$4095, %ecx
	jae	ono
	leaq	oAv(%rip), %r8
	movl	%eax, (%r8,%rcx,4)
	incl	oavn(%rip)
	incl	oseq(%rip)
	ret

ofull:	MN	%rax				/* nothing is known */
	movq	%rax, olo(%rip)
	notq	%rax
	movq	%rax, ohi(%rip)
	ret

/* ---- whole numbers: edi esi two of them > eax ---- */

/* ZF: is eax a constant? r9 oV */
	.macro	ISC r
	cmpb	$O_CONST, (%r9,\r)
	.endm

oiadd:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	ISC	%rbx
	jne	1f
	xchgl	%ebx, %r12d
1:	ISC	%r12
	jne	5f
	movq	IM(%r9,%r12), %r13
	testq	%r13, %r13
	je	8f
	ISC	%rbx
	jne	2f
	movq	IM(%r9,%rbx), %rdi
	addq	%r13, %rdi
	jo	5f
	call	oconst
	jmp	9f
2:	cmpb	$O_ADD, (%r9,%rbx)		/* (x + 1) + 2 */
	jne	5f
	movl	B(%r9,%rbx), %eax
	ISC	%rax
	jne	5f
	addq	IM(%r9,%rax), %r13
	jo	5f
	movl	A(%r9,%rbx), %ebx
	testq	%r13, %r13
	je	8f
	movq	%r13, %rdi
	call	oconst
	movl	%eax, %r12d
	leaq	oV(%rip), %r9
5:	movl	$O_ADD, %edi
	movq	LO(%r9,%rbx), %rax
	addq	LO(%r9,%r12), %rax
	jno	6f
	orl	$F_TRAP<<16, %edi
	MN	%rax
6:	movq	%rax, olo(%rip)
	movq	HI(%r9,%rbx), %rax
	addq	HI(%r9,%r12), %rax
	jno	7f
	orl	$F_TRAP<<16, %edi
	MX	%rax
7:	movq	%rax, ohi(%rip)
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
	jmp	9f
8:	movl	%ebx, %eax
9:	OUT

oisub:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	xorl	%edi, %edi
	cmpl	%ebx, %r12d
	je	3f
	ISC	%r12
	jne	4f
	movq	IM(%r9,%r12), %rdi
	negq	%rdi
	jo	4f
	call	oconst
	movl	%ebx, %edi
	movl	%eax, %esi
	call	oiadd
	jmp	9f
3:	call	oconst
	jmp	9f
4:	movl	$O_SUB, %edi
	movq	LO(%r9,%rbx), %rax
	subq	HI(%r9,%r12), %rax
	jno	6f
	orl	$F_TRAP<<16, %edi
	MN	%rax
6:	movq	%rax, olo(%rip)
	movq	HI(%r9,%rbx), %rax
	subq	LO(%r9,%r12), %rax
	jno	7f
	orl	$F_TRAP<<16, %edi
	MX	%rax
7:	movq	%rax, ohi(%rip)
	cmpb	$O_MUL, (%r9,%r12)		/* x - x/c*c is what is left */
	jne	82f
	movl	A(%r9,%r12), %eax
	cmpb	$O_DIVC, (%r9,%rax)
	jne	82f
	movl	A(%r9,%rax), %edx
	movl	B(%r9,%rax), %eax
	cmpl	%eax, B(%r9,%r12)
	jne	82f
	cmpl	%ebx, %edx
	je	71f
	cmpb	$O_ADD, (%r9,%rbx)		/* s + x - x/c*c, x not below 0: s and what is left, that is no more than s + x */
	jne	82f
	cmpq	$0, LO(%r9,%rdx)
	js	82f
	movl	A(%r9,%rbx), %ecx
	movl	B(%r9,%rbx), %esi
	cmpl	%edx, %esi
	je	70f
	cmpl	%edx, %ecx
	jne	82f
	movl	%esi, %ecx
70:	movl	$O_SUB, %edi
	movq	LO(%r9,%rcx), %rdx
	movq	%rdx, olo(%rip)
	movq	HI(%r9,%rbx), %rdx
	movq	%rdx, ohi(%rip)
	movq	IM(%r9,%rax), %rax
	decq	%rax
	addq	HI(%r9,%rcx), %rax
	jo	82f
	cmpq	%rdx, %rax
	cmovg	%rdx, %rax
	movq	%rax, ohi(%rip)
	jmp	82f
71:
	movl	$O_SUB, %edi
	movq	IM(%r9,%rax), %rax
	decq	%rax
	movq	%rax, ohi(%rip)
	negq	%rax
	xorl	%ecx, %ecx
	cmpq	$0, LO(%r9,%rbx)
	cmovge	%rcx, %rax
	movq	%rax, olo(%rip)
	cmpq	$0, HI(%r9,%rbx)
	jg	8f
	movq	%rcx, ohi(%rip)
	jmp	8f
81:	movl	%ebx, %edi
	call	oand
	jmp	9f
8:	cmpq	$0, LO(%r9,%rbx)
	js	82f
	movl	%r12d, %edi
	call	omask
	testq	%rax, %rax
	jne	81b
	movl	$O_SUB, %edi
82:	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
9:	OUT

/* is edi x/c*c, and c a power of 2? > rax c-1 and ecx x, or 0 */
omask:	leaq	oV(%rip), %r9
	xorl	%eax, %eax
	cmpb	$O_MUL, (%r9,%rdi)
	jne	1f
	movl	A(%r9,%rdi), %ecx
	cmpb	$O_DIVC, (%r9,%rcx)
	jne	1f
	movl	B(%r9,%rcx), %edx
	cmpl	%edx, B(%r9,%rdi)
	jne	1f
	movl	A(%r9,%rcx), %ecx
	movq	IM(%r9,%rdx), %rdx
	leaq	-1(%rdx), %rsi
	testq	%rdx, %rsi
	jne	1f
	movq	%rsi, %rax
1:	ret
/* the bits rax of edi > eax */
oand:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %ebx
	movq	%rax, %r12
	movq	$0, olo(%rip)
	movq	%rax, ohi(%rip)
	movq	%rax, %rdi
	call	oconst
	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$O_AND, %edi
	call	omk
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

oimul:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	ISC	%rbx
	jne	1f
	xchgl	%ebx, %r12d
1:	ISC	%r12
	jne	5f
	movq	IM(%r9,%r12), %r13
	testq	%r13, %r13
	je	7f
	cmpq	$1, %r13
	je	8f
	ISC	%rbx
	jne	5f
	movq	IM(%r9,%rbx), %rdi
	imulq	%r13, %rdi
	jo	5f
	jmp	71f
7:	xorl	%edi, %edi
71:	call	oconst
	jmp	9f
8:	movl	%ebx, %eax
	jmp	9f
5:	cmpb	$O_DIVC, (%r9,%rbx)		/* x/c*c is no further from 0 than x */
	jne	6f
	cmpl	%r12d, B(%r9,%rbx)
	jne	6f
	movl	A(%r9,%rbx), %eax
	xorl	%ecx, %ecx
	movq	LO(%r9,%rax), %rdx
	testq	%rdx, %rdx
	cmovg	%rcx, %rdx
	movq	%rdx, olo(%rip)
	movq	HI(%r9,%rax), %rdx
	testq	%rdx, %rdx
	cmovs	%rcx, %rdx
	movq	%rdx, ohi(%rip)
	movl	$O_MUL, %edi
	jmp	62f
6:	MX	%r14				/* the four corners */
	MN	%r15
	.irp	x, LO, HI
	.irp	y, LO, HI
	movq	\x(%r9,%rbx), %rax
	imulq	\y(%r9,%r12), %rax
	jo	61f
	cmpq	%r14, %rax
	cmovl	%rax, %r14
	cmpq	%r15, %rax
	cmovg	%rax, %r15
	.endr
	.endr
	movq	%r14, olo(%rip)
	movq	%r15, ohi(%rip)
	movl	$O_MUL, %edi
	jmp	62f
61:	call	ofull
	movl	$O_MUL|F_TRAP<<16, %edi
	movq	LO(%r9,%rbx), %rax		/* of two that are not below 0, neither */
	movq	LO(%r9,%r12), %rcx
	orq	%rcx, %rax
	js	62f
	movq	$0, olo(%rip)
62:	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
9:	OUT

oidiv:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	ISC	%r12
	jne	5f
	movq	IM(%r9,%r12), %r13
	cmpq	$1, %r13
	jl	5f
	je	8f
	ISC	%rbx
	jne	2f
	movq	IM(%r9,%rbx), %rax
	cqto
	idivq	%r13
	movq	%rax, %rdi
	call	oconst
	jmp	9f
2:	movq	LO(%r9,%rbx), %rax
	cqto
	idivq	%r13
	movq	%rax, olo(%rip)
	movq	HI(%r9,%rbx), %rax
	cqto
	idivq	%r13
	movq	%rax, ohi(%rip)
	/* which one: 1 multiply and shift (IM number, how much<<32)  4 5 by a power of 2  0 3 the general one (IM, and MV how much). 3 4: x>=0 */
	movq	LO(%r9,%rbx), %r14
	leaq	-1(%r13), %rax
	testq	%r13, %rax
	jne	3f
	movl	$4, %r15d
	testq	%r14, %r14
	jns	7f
	incl	%r15d
	jmp	7f
3:	testq	%r14, %r14
	js	4f
	movq	HI(%r9,%rbx), %r8		/* number = 2^s/c + 1: right when x*(number*c-2^s) < 2^s */
	movl	$32, %ecx
31:	movl	$1, %eax
	shlq	%cl, %rax
	movq	%rax, %rdi
	xorl	%edx, %edx
	divq	%r13
	incq	%rax
	cmpq	$0x7fffffff, %rax
	ja	4f
	movq	%rax, %rsi
	movq	%rax, %rbp
	imulq	%r13, %rsi
	subq	%rdi, %rsi
	movq	%rsi, %rax
	mulq	%r8
	jo	32f
	cmpq	%rdi, %rax
	jae	32f
	movq	%rbp, %rax
	imulq	%r8, %rax
	jo	4f
	shlq	$32, %rcx
	leaq	(%rcx,%rbp), %r14
	movl	$1, %r15d
	jmp	7f
32:	incl	%ecx
	cmpl	$62, %ecx
	jbe	31b
4:	/* Hacker's Delight, 10-1, for 64 bits */
	movl	$3, %r15d
	testq	%r14, %r14
	jns	41f
	xorl	%r15d, %r15d
41:	MN	%r8
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r13
	leaq	-1(%r8), %r10
	subq	%rdx, %r10			/* anc */
	movq	%rax, %rsi			/* q2 */
	movq	%rdx, %rdi			/* r2 */
	movq	%r8, %rax
	xorl	%edx, %edx
	divq	%r10
	movq	%rax, %r11			/* q1 */
	movq	%rdx, %r8			/* r1 */
	movl	$63, %ecx
42:	incl	%ecx
	addq	%r11, %r11
	addq	%r8, %r8
	cmpq	%r10, %r8
	jb	43f
	incq	%r11
	subq	%r10, %r8
43:	addq	%rsi, %rsi
	addq	%rdi, %rdi
	cmpq	%r13, %rdi
	jb	44f
	incq	%rsi
	subq	%r13, %rdi
44:	movq	%r13, %rax
	subq	%rdi, %rax
	cmpq	%rax, %r11
	jb	42b
	jne	45f
	testq	%r8, %r8
	je	42b
45:	leaq	1(%rsi), %r14
	leal	-64(%rcx), %ebp
7:	movl	%r15d, %edi
	shll	$24, %edi
	orl	$O_DIVC, %edi
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
	leaq	oV(%rip), %r9
	movq	%r14, IM(%r9,%rax)
	testl	$~3, %r15d
	jne	9f
	cmpl	$1, %r15d
	je	9f
	movl	%ebp, MV(%r9,%rax)
	jmp	9f
8:	movl	%ebx, %eax
	jmp	9f
5:	movl	$O_DIV|F_TRAP<<16, %edi
	movq	LO(%r9,%r12), %rax
	cmpq	$-1, %rax
	jg	51f
	cmpq	$-1, HI(%r9,%r12)
	jl	51f
	orl	$F_NEG1<<16, %edi
51:	call	ofull
	cmpq	$0, LO(%r9,%r12)
	jle	53f
	movl	$O_DIV, %edi
	xorl	%ecx, %ecx
	movq	LO(%r9,%rbx), %rax
	testq	%rax, %rax
	cmovg	%rcx, %rax
	movq	%rax, olo(%rip)
	movq	HI(%r9,%rbx), %rax
	testq	%rax, %rax
	cmovs	%rcx, %rax
	movq	%rax, ohi(%rip)
53:	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
9:	OUT

/* ---- what is true, and until when -------------------------------------------------------------------------------------------- */

/* > rax what is known and done up to now, for oback */
omark:	movl	oun(%rip), %eax
	shlq	$32, %rax
	movl	oavn(%rip), %ecx
	orq	%rcx, %rax
	ret
/* as it was at rdi */
oback:	incl	oseq(%rip)
	movl	%edi, oavn(%rip)
	shrq	$32, %rdi
	leaq	oV(%rip), %r9
	leaq	oU(%rip), %r8
1:	movl	oun(%rip), %eax
	cmpl	%edi, %eax
	jbe	2f
	decl	%eax
	movl	%eax, oun(%rip)
	leaq	(%rax,%rax,2), %rax
	leaq	(%r8,%rax,8), %rcx
	movl	(%rcx), %eax
	testl	$1, %eax
	jne	1b
	movq	8(%rcx), %rdx
	movq	%rdx, LO(%r9,%rax)
	movq	16(%rcx), %rdx
	movq	%rdx, HI(%r9,%rax)
	jmp	1b
2:	ret
/* the step edi is between rsi and rdx, here. Also what it was made of, when that is x + a constant */
oknow:
	IN
1:	leaq	oV(%rip), %r9
	movl	%edi, %ebx
	ISC	%rbx
	je	9f
	movq	LO(%r9,%rbx), %r8
	movq	HI(%r9,%rbx), %r10
	cmpq	%r8, %rsi
	cmovl	%r8, %rsi
	cmpq	%r10, %rdx
	cmovg	%r10, %rdx
	cmpq	%rdx, %rsi			/* never: nobody comes here */
	jg	9f
	cmpq	%r8, %rsi
	jne	2f
	cmpq	%r10, %rdx
	je	9f
2:	movslq	oun(%rip), %rax
	cmpl	$8191, %eax
	jae	ono
	incl	oun(%rip)
	incl	oseq(%rip)
	leaq	(%rax,%rax,2), %rax
	leaq	oU(%rip), %rcx
	leaq	(%rcx,%rax,8), %rcx
	movl	%ebx, (%rcx)
	movq	%r8, 8(%rcx)
	movq	%r10, 16(%rcx)
	movq	%rsi, LO(%r9,%rbx)
	movq	%rdx, HI(%r9,%rbx)
	cmpb	$O_ADD, (%r9,%rbx)
	jne	9f
	movl	B(%r9,%rbx), %eax
	ISC	%rax
	jne	9f
	movq	IM(%r9,%rax), %rax
	movl	A(%r9,%rbx), %edi
	MN	%r8
	cmpq	%r8, %rsi
	je	3f
	subq	%rax, %rsi
	jno	3f
	movq	%r8, %rsi
3:	notq	%r8
	cmpq	%r8, %rdx
	je	1b
	subq	%rax, %rdx
	jno	1b
	movq	%r8, %rdx
	jmp	1b
9:	OUT

/* edi and esi are whole numbers and the condition edx is true */
ofact:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movslq	oun(%rip), %rax
	cmpl	$8191, %eax
	jae	ono
	incl	oun(%rip)
	incl	oseq(%rip)
	leaq	(%rax,%rax,2), %rax
	leaq	oU(%rip), %rcx
	leaq	(%rcx,%rax,8), %rcx
	orl	$1, %edi			/* no step ends in 1 */
	movl	%edi, (%rcx)
	movl	%esi, 4(%rcx)
	movl	%edx, 8(%rcx)
	leaq	oV(%rip), %r9
	cmpl	$4, %edx
	je	.Lof_eq
	cmpl	$5, %edx
	je	.Lof_ne
	cmpl	$15, %edx			/* a > b is b < a */
	je	1f
	cmpl	$13, %edx
	jne	2f
1:	xchgl	%ebx, %r12d
2:	xorl	%r14d, %r14d			/* a < b: 1; a <= b: 0 */
	cmpl	$12, %r13d
	je	3f
	cmpl	$15, %r13d
	jne	4f
3:	incl	%r14d
4:	movq	HI(%r9,%r12), %rdx
	MN	%rsi
	cmpq	%rsi, %rdx
	je	9f
	subq	%r14, %rdx
	movq	LO(%r9,%rbx), %r15
	movl	%ebx, %edi
	call	oknow
	leaq	oV(%rip), %r9
	movq	%r15, %rsi
	MX	%rdx
	cmpq	%rdx, %rsi
	je	9f
	addq	%r14, %rsi
	movl	%r12d, %edi
	call	oknow
	jmp	9f
.Lof_eq:
	movq	LO(%r9,%r12), %rsi
	movq	HI(%r9,%r12), %rdx
	movl	%ebx, %edi
	call	oknow
	leaq	oV(%rip), %r9
	movq	LO(%r9,%rbx), %rsi
	movq	HI(%r9,%rbx), %rdx
	movl	%r12d, %edi
	call	oknow
	jmp	9f
.Lof_ne:
	ISC	%r12
	jne	9f
	movq	IM(%r9,%r12), %rax
	movq	LO(%r9,%rbx), %rsi
	movq	HI(%r9,%rbx), %rdx
	cmpq	%rsi, %rdx
	je	9f
	cmpq	%rax, %rsi
	jne	1f
	incq	%rsi
1:	cmpq	%rax, %rdx
	jne	2f
	decq	%rdx
2:	movl	%ebx, %edi
	call	oknow
9:	OUT

/* ---- places where ways meet ----------------------------------------------------------------------------------------------------- */

ojoin:	movl	ojn(%rip), %eax			/* > eax a new one */
	addl	$32, ojn(%rip)
	cmpl	$32*4095, %eax
	jae	ono
	leaq	oJ(%rip), %rcx
	addq	%rax, %rcx
	movq	$0, (%rcx)
	movq	$0, 8(%rcx)
	movq	$0, 16(%rcx)
	ret

/* room for the variables of a place: > eax */
oenvn:	movl	oenx(%rip), %eax
	movl	onv(%rip), %ecx
	leal	1(%rax,%rcx), %ecx
	cmpl	$OENV-256, %ecx
	jae	ono
	movl	%ecx, oenx(%rip)
	ret

/* the jump esi goes to the place edi, with the variables as they are now */
oedge:
	IN
	leaq	oJ(%rip), %rbx
	addq	%rdi, %rbx
	movl	%esi, %r12d
	call	oenvn
	movl	%eax, %r13d
	leaq	oEn(%rip), %rcx
	movl	oenv(%rip), %edx
	leaq	(%rcx,%rdx,4), %rsi
	leaq	(%rcx,%rax,4), %rdi
	movl	onv(%rip), %ecx
	incl	%ecx
	rep movsl
	movslq	oin(%rip), %rax
	addl	$12, oin(%rip)
	cmpl	$12*8190, %eax
	jae	ono
	leaq	oI(%rip), %rcx
	addq	%rax, %rcx
	movl	%r12d, (%rcx)
	movl	%r13d, 4(%rcx)
	movl	4(%rbx), %edx
	movl	%edx, 8(%rcx)
	movl	%eax, 4(%rbx)
	incl	(%rbx)
	movl	$0, 16(%rbx)
	movl	oseq(%rip), %eax
	movl	%eax, 24(%rbx)
	OUT

/* before the place edi: when only one comes to it, and from here, all that is known stays; otherwise it is as at rsi */
okeep:	leaq	oJ(%rip), %rcx
	addq	%rdi, %rcx
	movq	%rsi, %rdi
	cmpl	$1, (%rcx)
	jne	oback
	movl	oseq(%rip), %eax
	cmpl	%eax, 24(%rcx)
	jne	oback
	ret

/* go to the place edi */
ojump:
	cmpl	$0, odead(%rip)
	jne	1f
	pushq	%rbx
	movl	%edi, %ebx
	movl	$O_JMP, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	call	oadd
	movl	%eax, %esi
	movl	%ebx, %edi
	call	oedge
	movl	$1, odead(%rip)
	popq	%rbx
1:	ret

/* the jump edi gives the phi esi the value edx */
omove:
	movslq	omn(%rip), %rax
	addl	$20, omn(%rip)
	cmpl	$20*(OMOV-2), %eax
	jae	ono
	leaq	oM(%rip), %rcx
	addq	%rax, %rcx
	leaq	oV(%rip), %r9
	movl	%esi, (%rcx)
	movl	%edx, 4(%rcx)
	movl	%edi, 16(%rcx)
	movl	MV(%r9,%rdi), %r8d
	movl	%r8d, 8(%rcx)
	movl	%eax, MV(%r9,%rdi)
	movl	MV(%r9,%rsi), %r8d
	movl	%r8d, 12(%rcx)
	movl	%eax, MV(%r9,%rsi)
	ret

/* from here on the place edi */
oplace:
	IN	24
	leaq	oJ(%rip), %rbx
	addq	%rdi, %rbx
	cmpl	$0, (%rbx)
	jne	1f
	movl	$1, odead(%rip)
	jmp	9f
1:	movl	$0, odead(%rip)
	movl	$O_LABEL, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r12d
	call	oadd
	leaq	oI(%rip), %rbp
	leaq	oV(%rip), %r9
	movl	4(%rbx), %eax
11:	movl	(%rbp,%rax), %ecx
	movl	%r12d, IM(%r9,%rcx)
	movl	8(%rbp,%rax), %eax
	testl	%eax, %eax
	jne	11b
	xorl	%r14d, %r14d
2:	cmpl	onv(%rip), %r14d
	jg	9f
	leaq	oEn(%rip), %r8
	leaq	oV(%rip), %r9
	movl	4(%rbx), %eax
	movl	4(%rbp,%rax), %ecx
	addl	%r14d, %ecx
	movl	(%r8,%rcx,4), %r15d		/* the same for all? */
	xorl	%r13d, %r13d
	movq	LO(%r9,%r15), %rsi
	movq	HI(%r9,%r15), %rdi
3:	movl	4(%rbp,%rax), %ecx
	addl	%r14d, %ecx
	movl	(%r8,%rcx,4), %edx
	testl	%edx, %edx
	je	4f
	cmpl	%edx, %r15d
	je	31f
	incl	%r13d
	movb	TY(%r9,%rdx), %cl
	cmpb	%cl, TY(%r9,%r15)
	jne	4f
	movq	LO(%r9,%rdx), %rcx
	cmpq	%rsi, %rcx
	cmovl	%rcx, %rsi
	movq	HI(%r9,%rdx), %rcx
	cmpq	%rdi, %rcx
	cmovg	%rcx, %rdi
31:	movl	8(%rbp,%rax), %eax
	testl	%eax, %eax
	jne	3b
	testl	%r13d, %r13d
	je	5f
	movq	%rsi, 8(%rsp)
	movq	%rdi, 16(%rsp)
	movzbl	TY(%r9,%r15), %edi
	shll	$8, %edi
	orl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	movq	8(%rsp), %rcx
	movq	%rcx, LO(%r9,%rax)
	movq	16(%rsp), %rcx
	movq	%rcx, HI(%r9,%rax)
	movl	%eax, %r15d
	call	oadd
	movl	4(%rbx), %r13d
32:	movl	(%rbp,%r13), %edi
	movl	%r15d, %esi
	movl	4(%rbp,%r13), %ecx
	addl	%r14d, %ecx
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %edx
	call	omove
	movl	8(%rbp,%r13), %r13d
	testl	%r13d, %r13d
	jne	32b
	jmp	5f
4:	xorl	%r15d, %r15d			/* on some way it has no value */
5:	leaq	oEn(%rip), %r8
	movl	oenv(%rip), %ecx
	addl	%r14d, %ecx
	movl	%r15d, (%r8,%rcx,4)
	incl	%r14d
	jmp	2b
9:	OUT	24

/* what is true at the place edi, when only one comes to it */
oapply:
	leaq	oJ(%rip), %rcx
	addq	%rdi, %rcx
	cmpl	$1, (%rcx)
	jne	1f
	movl	16(%rcx), %edx
	testl	%edx, %edx
	je	1f
	movl	8(%rcx), %edi
	movl	12(%rcx), %esi
	jmp	ofact
1:	ret

/* when the condition is true to the place ecx, otherwise to r8d. edi flags and condition of a comparison (as onew), esi edx what is compared */
obranch:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movl	%ecx, %r14d
	movl	%r8d, %r15d
	shrl	$24, %ebx
	testl	$F_FLO<<16, %edi
	jne	5f
	leaq	oV(%rip), %r9
	ISC	%r12
	jne	1f
	xchgl	%r12d, %r13d			/* a constant goes to the right */
	leaq	oswap(%rip), %rcx
	movzbl	(%rcx,%rbx), %ebx
	movl	%ebx, %edi
	shll	$24, %edi
1:	cmpl	$5, %ebx			/* is x - x/8*8 0? Only the bits matter, also below 0 */
	ja	11f
	ISC	%r13
	jne	11f
	cmpq	$0, IM(%r9,%r13)
	jne	11f
	cmpb	$O_SUB, (%r9,%r12)
	jne	11f
	pushq	%rdi
	pushq	%rdi
	movl	B(%r9,%r12), %edi
	call	omask
	popq	%rdi
	popq	%rdi
	testq	%rax, %rax
	je	11f
	cmpl	%ecx, A(%r9,%r12)
	jne	11f
	pushq	%rdi
	pushq	%rdi
	movl	%ecx, %edi
	call	oand
	popq	%rdi
	popq	%rdi
	movl	%eax, %r12d
	leaq	oV(%rip), %r9
11:	movq	LO(%r9,%r12), %rax		/* is it known? */
	movq	HI(%r9,%r12), %rcx
	movq	LO(%r9,%r13), %rdx
	movq	HI(%r9,%r13), %rsi
	cmpl	$5, %ebx
	jbe	3f
	cmpl	$15, %ebx
	je	21f
	cmpl	$13, %ebx
	je	21f
	xorl	%r8d, %r8d
	jmp	22f
21:	xchgq	%rax, %rdx			/* a > b: b < a */
	xchgq	%rcx, %rsi
	xorl	%r8d, %r8d
22:	/* a [rax rcx], b [rdx rsi]: a < b (12 15) or a <= b (14 13) */
	cmpl	$12, %ebx
	je	23f
	cmpl	$15, %ebx
	je	23f
	cmpq	%rdx, %rcx
	jle	.Lob_t
	cmpq	%rsi, %rax
	jg	.Lob_f
	jmp	5f
23:	cmpq	%rdx, %rcx
	jl	.Lob_t
	cmpq	%rsi, %rax
	jge	.Lob_f
	jmp	5f
3:	cmpq	%rdx, %rcx			/* == != */
	jl	4f
	cmpq	%rsi, %rax
	jg	4f
	cmpq	%rax, %rcx
	jne	5f
	cmpq	%rdx, %rsi
	jne	5f
	cmpl	$4, %ebx
	je	.Lob_t
	jmp	.Lob_f
4:	cmpl	$4, %ebx
	je	.Lob_f
.Lob_t:	movl	%r14d, %edi
	call	ojump
	jmp	9f
.Lob_f:	movl	%r15d, %edi
	call	ojump
	jmp	9f
5:	testl	$F_FLO<<16, %edi
	jne	53f
	movslq	oun(%rip), %rcx			/* was the same asked already? */
	leaq	(%rcx,%rcx,2), %rax
	leaq	oU(%rip), %rdx
	leaq	(%rdx,%rax,8), %rdx
	leal	1(%r12), %eax
	cmpl	$64, %ecx
	jbe	51f
	movl	$64, %ecx
51:	decl	%ecx
	js	53f
	subq	$24, %rdx
	cmpl	(%rdx), %eax
	jne	51b
	cmpl	4(%rdx), %r13d
	jne	51b
	movl	8(%rdx), %esi
	cmpl	%esi, %ebx
	je	.Lob_t
	xorl	$1, %esi
	cmpl	%esi, %ebx
	je	.Lob_f
	jmp	51b
53:	movl	%edi, %ebp
	orl	$O_BR, %edi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	call	oadd
	movl	%eax, %esi
	movl	%r14d, %edi
	call	oedge
	movl	%r15d, %edi
	call	ojump
	testl	$F_FLO<<16, %ebp
	jne	9f
	leaq	oJ(%rip), %rcx
	cmpl	$1, (%rcx,%r14)
	jne	6f
	movl	%r12d, 8(%rcx,%r14)
	movl	%r13d, 12(%rcx,%r14)
	movl	%ebx, 16(%rcx,%r14)
6:	cmpl	$1, (%rcx,%r15)
	jne	9f
	xorl	$1, %ebx
	movl	%r12d, 8(%rcx,%r15)
	movl	%r13d, 12(%rcx,%r15)
	movl	%ebx, 16(%rcx,%r15)
9:	OUT
	.section .rodata
oswap:	.byte	0,1,2,3,4,5,6,7,8,9,10,11,15,14,13,12
	.text

/* ---- expressions ------------------------------------------------------------------------------------------------------------------ */

/* rdi an expression that is a number > eax */
oex:
	pushq	%rdi
	call	jt
	popq	%rdi
	cmpl	$4, %eax
	ja	ono
	je	oflt
	cmpl	$2, %eax
	je	ono
/* a whole number or Bool */
oint:
	IN
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	.Loi_lit
	cmpl	$8, %eax
	je	.Loi_bool
	cmpl	$2, %eax
	je	.Loi_var
	cmpl	$4, %eax
	je	.Loi_ar
	cmpl	$5, %eax
	je	.Loi_cmp
	cmpl	$3, %eax
	jne	ono
	call	ocall
	jmp	9f
.Loi_lit:
	movq	8(%rbx), %rdi
	call	oconst
	jmp	9f
.Loi_bool:
	movslq	8(%rbx), %rdi
	call	oconst
	jmp	9f
.Loi_var:
	call	ovar
	leaq	oV(%rip), %r9
	cmpb	$0, TY(%r9,%rax)
	jne	ono
	jmp	9f
.Loi_ar:
	call	jt
	cmpl	$1, %eax
	jne	ono
	call	otwin
	testl	%eax, %eax
	je	1f
	movq	56(%rbx), %rdi			/* f(x)+f(y): the second one first, as a call; writing the first here may need it too */
	movl	$1, oplain(%rip)
	call	oint
	movl	$0, oplain(%rip)
	movl	%eax, %r12d
	movq	48(%rbx), %rdi
	call	oint
	movl	%eax, %edi
	movl	%r12d, %esi
	jmp	2f
1:	movq	48(%rbx), %rdi
	call	oint
	movl	%eax, %r12d
	movq	56(%rbx), %rdi
	call	oint
	movl	%r12d, %edi
	movl	%eax, %esi
2:	movzbl	64(%rbx), %eax
	leaq	oiadd(%rip), %rcx
	cmpb	$'+', %al
	je	3f
	leaq	oisub(%rip), %rcx
	cmpb	$'-', %al
	je	3f
	leaq	oimul(%rip), %rcx
	cmpb	$'*', %al
	je	3f
	leaq	oidiv(%rip), %rcx
3:	call	*%rcx
	jmp	9f
.Loi_cmp:					/* 1 or 0 */
	call	omark
	movq	%rax, (%rsp)
	call	ojoin
	movl	%eax, %r12d
	call	ojoin
	movl	%eax, %r13d
	movq	%rbx, %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	ocond
	movq	(%rsp), %rdi
	call	oback
	leaq	oJ(%rip), %rcx
	xorl	%edi, %edi
	cmpl	$0, (%rcx,%r12)
	je	5f
	incl	%edi
	cmpl	$0, (%rcx,%r13)
	je	6f
	movl	(%rcx,%r12), %eax		/* one comparison: no jumps */
	addl	(%rcx,%r13), %eax
	cmpl	$2, %eax
	jne	7f
	leaq	oV(%rip), %r9
	leaq	oI(%rip), %rdx
	movl	4(%rcx,%r12), %eax
	movl	(%rdx,%rax), %r14d		/* a BR and a JMP, the last two */
	movl	4(%rcx,%r13), %eax
	movl	(%rdx,%rax), %r15d
	cmpb	$O_BR, (%r9,%r14)
	jne	7f
	cmpl	%r15d, NX(%r9,%r14)
	jne	7f
	cmpl	%r15d, otail(%rip)
	jne	7f
	movb	$O_SET, (%r9,%r14)
	movq	$0, LO(%r9,%r14)
	movq	$1, HI(%r9,%r14)
	movl	$0, NX(%r9,%r14)
	movl	%r14d, otail(%rip)
	movl	$0, odead(%rip)
	movl	%r14d, %eax
	jmp	9f
5:	movl	%r13d, %r12d
6:	pushq	%rdi				/* always the same */
	pushq	%rdi
	movl	%r12d, %edi
	call	oplace
	popq	%rdi
	popq	%rdi
	call	oconst
	jmp	9f
7:	call	ojoin
	movl	%eax, %r14d
	movl	oenv(%rip), %ecx		/* the answer goes where that of a function goes */
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %r15d
	movl	%r12d, %edi
	call	oplace
	movl	$1, %edi
	call	8f
	movl	%r13d, %edi
	call	oplace
	xorl	%edi, %edi
	call	8f
	movl	%r14d, %edi
	call	oplace
	movl	oenv(%rip), %ecx
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %eax
	movl	%r15d, (%r8,%rcx,4)
	jmp	9f
8:	subq	$8, %rsp
	call	oconst
	addq	$8, %rsp
	movl	oenv(%rip), %ecx
	leaq	oEn(%rip), %r8
	movl	%eax, (%r8,%rcx,4)
	movl	%r14d, %edi
	jmp	ojump
9:	OUT

/* the variable of the expression rdi > eax */
ovar:
	subq	$8, %rsp
	movq	16(%rdi), %rdi
	call	jslot
	testl	%eax, %eax
	js	ono
	cmpl	onv(%rip), %eax
	jge	ono
	movl	oenv(%rip), %ecx
	leal	1(%rax,%rcx), %ecx
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %eax
	testl	%eax, %eax
	je	ono
	addq	$8, %rsp
	ret

/* the expression rdi as a Float > eax */
oflt:
	IN
	movq	%rdi, %rbx
	call	jt
	cmpl	$1, %eax
	jne	1f
	cmpl	$1, opt_elem(%rip)		/* nobody adds a Float and an Int: the lists have Floats */
	jne	12f
	cmpl	$0, olists(%rip)
	jne	ono
12:	movq	%rbx, %rdi
	call	oint
	leaq	oV(%rip), %r9
	ISC	%rax
	jne	11f
	pxor	%xmm0, %xmm0
	cvtsi2sdq IM(%r9,%rax), %xmm0
	movq	%xmm0, %rdi
	call	ofconst
	jmp	9f
11:	movl	%eax, %r12d
	call	ofull
	movl	$O_ITOF|0x100, %edi
	movl	%r12d, %esi
	xorl	%edx, %edx
	call	omk
	jmp	9f
1:	cmpl	$4, %eax
	jne	ono
	movl	(%rbx), %eax
	movq	%rbx, %rdi
	cmpl	$9, %eax
	je	2f
	cmpl	$2, %eax
	je	3f
	cmpl	$4, %eax
	je	4f
	cmpl	$3, %eax
	jne	ono
	call	ocall
	jmp	9f
2:	movq	8(%rbx), %rdi
	call	ofconst
	jmp	9f
3:	call	ovar
	leaq	oV(%rip), %r9
	cmpb	$1, TY(%r9,%rax)
	jne	ono
	jmp	9f
4:	movq	48(%rbx), %rdi
	call	oflt
	movl	%eax, %r12d
	movq	56(%rbx), %rdi
	call	oflt
	movl	%eax, %r13d
	call	ofull
	movl	%r12d, %esi
	movl	%r13d, %edx
	movzbl	64(%rbx), %eax
	movl	$O_FADD|0x100, %edi
	cmpb	$'+', %al
	je	5f
	incl	%edi
	cmpb	$'-', %al
	je	5f
	incl	%edi
	cmpb	$'*', %al
	je	5f
	incl	%edi
5:	call	omk
9:	OUT

/* rdi a condition: to the place esi when it is true, to edx when it is not */
ocond:
	IN	24
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movl	%edx, %r13d
	cmpl	$5, (%rbx)
	jne	.Loc_num
	movzbl	64(%rbx), %eax
	cmpb	$'&', %al
	je	.Loc_and
	cmpb	$'|', %al
	je	.Loc_or
	movq	48(%rbx), %rdi
	call	jt
	movl	%eax, %r14d
	movq	56(%rbx), %rdi
	call	jt
	cmpl	$4, %r14d
	ja	ono
	cmpl	$4, %eax
	ja	ono
	je	1f
	cmpl	$4, %r14d
	je	2f
	movq	48(%rbx), %rdi
	call	oint
	movl	%eax, %r14d
	movq	56(%rbx), %rdi
	call	oint
	movl	%eax, %r15d
	leaq	jc_int(%rip), %rsi
	xorl	%edi, %edi
	jmp	4f
1:	cmpl	$3, %r14d
	je	ono
	jmp	3f
2:	cmpl	$3, %eax
	je	ono
3:	movq	48(%rbx), %rdi
	call	oflt
	movl	%eax, %r14d
	movq	56(%rbx), %rdi
	call	oflt
	movl	%eax, %r15d
	leaq	jc_flo(%rip), %rsi
	movl	$F_FLO<<16, %edi
4:	movzbl	64(%rbx), %eax
5:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	ono
	addq	$2, %rsi
	cmpl	%ecx, %eax
	jne	5b
	movzbl	-1(%rsi), %eax
	shll	$24, %eax
	orl	%eax, %edi
	movl	%r14d, %esi
	movl	%r15d, %edx
	jmp	6f
.Loc_num:
	call	oint
	movl	%eax, %r14d
	xorl	%edi, %edi
	call	oconst
	movl	%eax, %edx
	movl	%r14d, %esi
	movl	$5<<24, %edi
6:	movl	%r12d, %ecx
	movl	%r13d, %r8d
	call	obranch
	jmp	9f
.Loc_and:
	xorl	%ebp, %ebp
	jmp	7f
.Loc_or:
	movl	$1, %ebp
7:	call	omark
	movq	%rax, 8(%rsp)
	call	ojoin
	movl	%eax, %r14d
	movq	48(%rbx), %rdi
	movl	%eax, %esi
	movl	%r13d, %edx
	testl	%ebp, %ebp
	je	8f
	movl	%r12d, %esi
	movl	%eax, %edx
8:	call	ocond
	movl	%r14d, %edi
	movq	8(%rsp), %rsi
	call	okeep
	movl	%r14d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	9f
	movl	%r14d, %edi
	call	oapply
	movq	56(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	ocond
9:	OUT	24

/* ---- calls --------------------------------------------------------------------------------------------------------------------------- */

/* is rbx f(x) op f(y), of a function that only computes and that we are making? > eax */
otwin:
	pushq	%r12
	xorl	%eax, %eax
	cmpl	$0, oplain(%rip)
	jne	9f
	movq	48(%rbx), %rdi
	cmpl	$3, (%rdi)
	jne	9f
	movq	24(%rdi), %rdi
	call	juser
	testq	%rax, %rax
	je	9f
	movq	%rax, %r12
	movq	56(%rbx), %rdi
	xorl	%eax, %eax
	cmpl	$3, (%rdi)
	jne	9f
	movq	24(%rdi), %rdi
	call	juser
	cmpq	%rax, %r12
	jne	8f
	movq	48(%rbx), %rdx			/* only one argument is another one, or both may need nothing in common */
	movq	32(%rdx), %rsi
	movl	40(%rdx), %ecx
	movq	56(%rbx), %rdx
	movq	32(%rdx), %rdi
	xorl	%r8d, %r8d
1:	decl	%ecx
	js	2f
	movq	(%rsi,%rcx,8), %rdx
	movq	(%rdi,%rcx,8), %rax
	cmpl	$2, (%rdx)
	jne	11f
	cmpl	$2, (%rax)
	jne	11f
	.irp	r, rcx, rsi, rdi, r8
	pushq	%\r
	.endr
	movq	16(%rdx), %rdi
	movq	16(%rax), %rsi
	call	qcmp
	.irp	r, r8, rdi, rsi, rcx
	popq	%\r
	.endr
	testl	%eax, %eax
	je	1b
11:	incl	%r8d
	jmp	1b
2:	cmpl	$1, %r8d
	jg	8f
	call	oagain
	testl	%eax, %eax
	je	9f
	movq	%r12, %rdi
	call	opure
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r12
	ret

/* how many times are we inside of the function r12? > eax */
oagain:
	xorl	%eax, %eax
	cmpq	oroot(%rip), %r12
	sete	%al
	leaq	oL(%rip), %rcx
	movl	olvl(%rip), %edx
1:	testl	%edx, %edx
	je	2f
	cmpq	%r12, 16(%rcx,%rdx)
	jne	11f
	incl	%eax
11:	movl	(%rcx,%rdx), %edx
	jmp	1b
2:	ret

/* the call rdi > eax its answer (0 of one that gives nothing) */
	.set	OCF, 24+6*4
ocall:
	IN	72				/* 0 a mark  8 its arguments  40 plain  48 pure */
	movq	%rdi, %rbx
	movl	oplain(%rip), %eax
	movl	%eax, 40(%rsp)
	movl	$0, oplain(%rip)
	movq	24(%rbx), %rdi
	call	juser
	movq	%rax, %r12
	testq	%rax, %rax
	je	.Loq_kit
	movl	40(%rbx), %r13d
	cmpl	32(%r12), %r13d
	jne	ono
	movq	%r12, %rdi
	call	jsign
	testl	%eax, %eax
	je	ono
	xorl	%r14d, %r14d
1:	cmpl	%r13d, %r14d
	jge	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	call	jt
	movl	%r14d, %ecx
	shlq	$4, %rcx
	addq	24(%r12), %rcx
	cmpl	8(%rcx), %eax
	jne	ono
	movq	32(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	call	oex
	movl	%eax, 8(%rsp,%r14,4)
	incl	%r14d
	jmp	1b
2:	movq	%r12, %rdi
	call	opure
	movl	%eax, 48(%rsp)
	testl	%eax, %eax
	je	4f
	leaq	oAv(%rip), %r8			/* was it called already with the same? */
	leaq	oV(%rip), %r9
	leaq	oA(%rip), %r10
	movl	oavn(%rip), %ecx
3:	decl	%ecx
	js	4f
	movl	(%r8,%rcx,4), %eax
	cmpb	$O_CALL, (%r9,%rax)
	jne	3b
	cmpq	%r12, IM(%r9,%rax)
	jne	3b
	movl	A(%r9,%rax), %edx
	xorl	%esi, %esi
31:	cmpl	%r13d, %esi
	jge	9f
	movl	(%r10,%rdx,4), %edi
	cmpl	%edi, 8(%rsp,%rsi,4)
	jne	3b
	incl	%edx
	incl	%esi
	jmp	31b
4:	cmpl	$0, 40(%rsp)
	jne	5f
	call	oworth
	testl	%eax, %eax
	je	5f
	movq	%r12, %rdi
	leaq	8(%rsp), %rsi
	call	oinl
	jmp	9f
5:	movl	36(%r12), %eax			/* a call */
	xorl	%edi, %edi
	cmpl	$4, %eax
	jne	51f
	movl	$0x100, %edi
51:	orl	$O_CALL|F_KEEP<<16, %edi	/* also when nobody wants its answer: it may end in an error */
	movl	oan(%rip), %esi
	movl	%r13d, %edx
	call	onew
	leaq	oV(%rip), %r9
	movq	%r12, IM(%r9,%rax)
	movl	%eax, %r15d
	call	oadd
	movslq	oan(%rip), %rcx
	addl	%r13d, oan(%rip)
	cmpl	$8000, %ecx
	jae	ono
	leaq	oA(%rip), %rdx
	leaq	(%rdx,%rcx,4), %rdx
	xorl	%ecx, %ecx
53:	cmpl	%r13d, %ecx
	jge	54f
	movl	8(%rsp,%rcx,4), %eax
	movl	%eax, (%rdx,%rcx,4)
	incl	%ecx
	jmp	53b
54:	movl	$1, ocalls(%rip)
	movl	%r15d, %eax
	cmpl	$0, 48(%rsp)
	je	9f
	call	oput
	movl	%r15d, %eax
	jmp	9f
.Loq_kit:					/* mathematics, memory */
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	ono
	movq	24(%rbx), %rdi
	call	ma_find
	testq	%rax, %rax
	je	6f
	movq	%rax, %r13
	movl	40(%rbx), %ecx
	cmpl	16(%r13), %ecx
	jne	ono
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	call	oflt
	movl	%eax, %r14d
	xorl	%r15d, %r15d
	cmpl	$1, 40(%rbx)
	je	55f
	movq	32(%rbx), %rax
	movq	8(%rax), %rdi
	call	oflt
	movl	%eax, %r15d
55:	movl	$O_MATH|0x100, %edi
	movl	%r14d, %esi
	movl	%r15d, %edx
	call	onew
	leaq	oV(%rip), %r9
	movq	8(%r13), %rcx
	movq	%rcx, IM(%r9,%rax)
	leaq	ma_sqrt(%rip), %rdx
	cmpq	%rdx, %rcx
	je	56f
	movl	$1, ocalls(%rip)
56:	movl	%eax, %r15d
	call	oadd
	movl	%r15d, %eax
	jmp	9f
6:	movq	24(%rbx), %rdi
	call	jkit
	movl	%eax, %r12d
	movq	32(%rbx), %r14
	cmpl	$4, %eax			/* len get, of a list that does not change */
	je	691f
	cmpl	$5, %eax
	jne	69f
691:	cmpl	$0, opt_elem(%rip)
	je	ono
	cmpl	$0, olvl(%rip)
	jne	ono
	movq	(%r14), %rdi
	cmpl	$2, (%rdi)
	jne	ono
	movq	16(%rdi), %rdi
	call	jslot
	cmpl	$ONV, %eax
	jae	ono
	movslq	%eax, %r15
	leaq	orl(%rip), %rcx
	testb	$2, (%rcx,%r15)
	je	ono
	testb	$8, (%rcx,%r15)
	je	692f
	movl	%r15d, %edi			/* it is another one after each push */
	movl	$32, %esi
	movl	$4<<24, %edx
	call	ofield
	leaq	oV(%rip), %r9
	movl	$0x7fffffff, %ecx
	movq	%rcx, HI(%r9,%rax)
	movq	$0, LO(%r9,%rax)
	jmp	693f
692:	leaq	olc(%rip), %rcx
	movl	(%rcx,%r15,4), %eax
693:	cmpl	$4, %r12d
	je	9f
	movl	%eax, %r13d
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	8(%r14), %rdi
	call	oint
	movl	%eax, %r14d
	movl	%eax, %edi
	movl	%r13d, %esi
	call	obound
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%r15)
	je	694f
	movl	%r15d, %edi
	movl	$24, %esi
	movl	$8<<24, %edx
	call	ofield
	movl	%eax, %edi
	jmp	695f
694:	leaq	olp(%rip), %rcx
	movl	(%rcx,%r15,4), %edi
695:
	movl	%r14d, %esi
	call	oelem
	jmp	9f
69:
	movl	$3, %ecx
	cmpl	$1, %eax			/* mem_be ffi_get ffi_put */
	je	61f
	cmpl	$2, %eax
	je	61f
	cmpl	$3, %eax
	jne	ono
	incl	%ecx
61:	cmpl	%ecx, 40(%rbx)
	jne	ono
	movq	16(%r14), %rax
	cmpl	$0, (%rax)
	jne	ono
	movq	8(%rax), %r13			/* 1 2 4 8 */
	cmpq	$8, %r13
	ja	ono
	leaq	-1(%r13), %rax
	testq	%r13, %rax
	jne	ono
	testq	%r13, %r13
	je	ono
	xorl	%r15d, %r15d
62:	movq	(%r14,%r15,8), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	(%r14,%r15,8), %rdi
	call	oint
	movl	%eax, 8(%rsp,%r15,4)
	incl	%r15d
	cmpl	40(%rbx), %r15d
	jl	62b
	movl	8(%rsp), %esi
	movl	12(%rsp), %edx
	movl	%r13d, %edi
	shll	$24, %edi
	orl	$O_LOAD|F_KEEP<<16, %edi
	cmpl	$1, %r12d
	jne	63f
	orl	$F_BE<<16, %edi
63:	cmpl	$3, %r12d
	jne	64f
	incl	%edi				/* O_STORE */
64:	leaq	oV(%rip), %r9
	cmpq	$0, LO(%r9,%rsi)
	jg	65f
	orl	$F_TRAP<<16, %edi
65:	call	onew
	movl	%eax, %r15d
	leaq	oV(%rip), %r9
	cmpl	$3, %r12d
	jne	66f
	movl	20(%rsp), %ecx
	movl	%ecx, IM(%r9,%rax)
	call	oadd
	xorl	%edi, %edi
	call	oconst
	jmp	9f
66:	cmpl	$8, %r13d			/* what fits in so many bytes */
	je	68f
	leal	(,%r13,8), %ecx
	movl	$1, %edx
	shlq	%cl, %rdx
	cmpl	$1, %r12d
	jne	67f
	decq	%rdx
	movq	$0, LO(%r9,%rax)
	movq	%rdx, HI(%r9,%rax)
	jmp	68f
67:	shrq	$1, %rdx
	movq	%rdx, %rcx
	negq	%rcx
	movq	%rcx, LO(%r9,%rax)
	decq	%rdx
	movq	%rdx, HI(%r9,%rax)
68:	call	oadd
	movl	%r15d, %eax
9:	OUT	72

/* what is esi bytes into the variable edi, a list that grows; edx how many bytes<<24 > eax */
ofield:	pushq	%rbx
	movl	%edx, %ebx
	leaq	olp(%rip), %rcx
	movslq	%edi, %rdi
	movl	(%rcx,%rdi,4), %edx
	pushq	%rdx
	subq	$8, %rsp
	movslq	%esi, %rdi
	call	oconst
	movl	%eax, %edx
	movl	8(%rsp), %esi
	movl	%ebx, %edi
	orl	$O_LOAD|F_KEEP<<16, %edi
	call	onew
	movl	%eax, %ebx
	call	oadd
	movl	%ebx, %eax
	addq	$16, %rsp
	popq	%rbx
	ret
/* number esi of the list whose numbers are edi > eax */
oelem:	pushq	%rbx
	movl	%edi, %ebx
	movl	%esi, %edx
	pushq	%rdx
	subq	$8, %rsp
	call	ofull
	movl	8(%rsp), %edx
	movl	%ebx, %esi
	movl	$O_ELEM, %edi
	cmpl	$4, opt_elem(%rip)
	jne	1f
	orl	$0x100, %edi
1:	call	omk
	addq	$16, %rsp
	popq	%rbx
	ret
/* edi is from 0 on and below esi: known, or asked */
obound:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	cmpq	$0, LO(%r9,%rbx)
	js	3f
	movq	HI(%r9,%rbx), %rax
	cmpq	LO(%r9,%r12), %rax
	jl	9f
	movl	oun(%rip), %ecx
	leaq	oU(%rip), %rdx
	leal	1(%rbx), %eax
1:	decl	%ecx
	js	3f
	leaq	(%rcx,%rcx,2), %r8
	leaq	(%rdx,%r8,8), %r8
	cmpl	%eax, (%r8)
	jne	1b
	cmpl	%r12d, 4(%r8)
	jne	1b
	cmpl	$12, 8(%r8)
	jne	1b
	jmp	9f
3:	cmpl	$0, oreg(%rip)			/* below n here, and n and the length do not change: n is no more than it, asked before the loop */
	je	33f
	cmpq	$0, LO(%r9,%rbx)
	js	33f
	cmpb	$O_PARAM, (%r9,%r12)
	jne	33f
	cmpl	$14, obgn(%rip)
	jae	33f
	movl	oun(%rip), %ecx
31:	decl	%ecx
	js	33f
	leaq	(%rcx,%rcx,2), %r8
	leaq	oU(%rip), %rdx
	leaq	(%rdx,%r8,8), %r8
	leal	1(%rbx), %eax
	cmpl	%eax, (%r8)
	jne	31b
	cmpl	$12, 8(%r8)
	jne	31b
	movl	4(%r8), %esi
	cmpb	$O_PARAM, (%r9,%rsi)
	je	32f
	cmpb	$O_CONST, (%r9,%rsi)
	jne	31b
32:	movslq	obgn(%rip), %rcx
	incl	obgn(%rip)
	leaq	obg(%rip), %rdx
	movl	%esi, (%rdx,%rcx,8)
	movl	%r12d, 4(%rdx,%rcx,8)
	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	$12, %edx
	call	ofact
	jmp	9f
33:	movl	$O_BOUND|F_TRAP<<16, %edi
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	onew
	call	oadd
	movl	%ebx, %edi
	xorl	%esi, %esi
	MX	%rdx
	call	oknow
	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	$12, %edx
	call	ofact
9:	OUT

/* is it worth to write the function r12 here? > eax */
oworth:
	xorl	%eax, %eax
	cmpl	$64*2400, on(%rip)
	ja	9f
	movl	olvl(%rip), %ecx
	leaq	oL(%rip), %rdx
	testl	%ecx, %ecx
	je	1f
	cmpl	$12, 8(%rdx,%rcx)
	jae	9f
1:	movq	%r12, %rax
	call	jindex
	cmpl	$8192, %eax
	jae	8f
	leaq	oNoin(%rip), %rcx
	cmpb	$0, (%rcx,%rax)
	jne	8f
	movq	48(%r12), %rax			/* contracts, fuel */
	orq	56(%r12), %rax
	orb	72(%r12), %al
	jne	8f
	call	oagain
	cmpl	$4, %eax
	ja	8f
	movl	%eax, oagn(%rip)
	movl	$0, oloopy(%rip)
	movl	$60, %eax			/* how big */
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	osize
	testl	%eax, %eax
	js	8f
	cmpl	$1, oagn(%rip)			/* one that calls itself: again and again, only when it is small */
	jbe	11f
	cmpl	$35, %eax
	jb	8f
11:	cmpl	$0, oloopy(%rip)		/* with loops, not when it calls itself */
	je	2f
	call	oagain
	testl	%eax, %eax
	jne	8f
2:	movl	$1, %eax
	ret
8:	xorl	%eax, %eax
9:	ret

/* eax less the size of the statements rdi, esi of them */
osize:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	testl	%eax, %eax
	js	9f
	decl	%eax
	movl	(%rbx), %ecx
	cmpl	$3, %ecx
	jbe	2f
	cmpl	$4, %ecx
	je	4f
	cmpl	$6, %ecx
	je	6f
	cmpl	$8, %ecx
	jae	8f
	movl	$1, oloopy(%rip)
	movq	24(%rbx), %rdi
	cmpl	$5, %ecx
	je	21f
	movq	120(%rbx), %rdi
21:	call	osizex
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	osize
	jmp	8f
2:	movq	16(%rbx), %rdi
	call	osizex
	jmp	8f
4:	movq	24(%rbx), %rdi
	call	osizex
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	osize
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8f
	call	osize
	jmp	8f
6:	subl	$8, %eax
	movslq	104(%rbx), %rcx
	movq	%rcx, (%rsp)
7:	decq	(%rsp)
	js	8f
	movq	(%rsp), %rcx
	movq	88(%rbx), %rdx
	movq	(%rdx,%rcx,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%rcx,4), %esi
	call	osize
	jmp	7b
8:	subq	$-128, %rbx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
osizex:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	testq	%rdi, %rdi
	je	9f
	testl	%eax, %eax
	js	9f
	movl	(%rbx), %ecx
	cmpl	$2, %ecx
	je	9f
	testl	%ecx, %ecx
	je	9f
	decl	%eax
	cmpl	$8, %ecx
	jae	8f
	cmpl	$3, %ecx
	je	3f
	cmpl	$4, %ecx
	je	4f
	cmpl	$5, %ecx
	je	4f
7:	movl	$-1000, %eax
	jmp	9f
8:	cmpl	$9, %ecx
	ja	7b
	jmp	9f
4:	movq	48(%rbx), %rdi
	call	osizex
	movq	56(%rbx), %rdi
	call	osizex
	jmp	9f
3:	subl	$2, %eax
	movslq	40(%rbx), %r12
5:	decq	%r12
	js	9f
	movq	32(%rbx), %rdx
	movq	(%rdx,%r12,8), %rdi
	call	osizex
	jmp	5b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* does the function rdi only compute (its arguments say its answer, and nobody notices the call)? > eax */
opure:
	pushq	%rbx
	pushq	%r12
	pushq	chk_mod(%rip)
	movq	%rdi, %rbx
	cmpl	$8192, nfns(%rip)
	jae	8f
	movq	%rdi, %rax
	call	jindex
	movl	%eax, %r12d
	leaq	oPure(%rip), %rcx
	movzbl	(%rcx,%r12), %eax
	cmpl	$1, %eax
	je	9f
	cmpl	$2, %eax
	je	8f
	movq	%rbx, %rdi
	call	opuref
	/* those that were looked at: all of them, or nothing is known but of this one */
	leaq	oPure(%rip), %rcx
	movslq	nfns(%rip), %rdx
1:	decq	%rdx
	js	2f
	cmpb	$3, (%rcx,%rdx)
	jne	1b
	movb	%al, (%rcx,%rdx)
	jmp	1b
2:	testl	%eax, %eax
	jne	9f
	movb	$2, (%rcx,%r12)
8:	xorl	%eax, %eax
9:	popq	chk_mod(%rip)
	popq	%r12
	popq	%rbx
	ret
opuref:						/* rdi a function > eax. The answer of one that is being looked at is yes */
	pushq	%rbx
	movq	%rdi, %rbx
	movq	%rdi, %rax
	call	jindex
	leaq	oPure(%rip), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpl	$2, %edx
	je	8f
	testl	%edx, %edx
	jne	7f
	movb	$3, (%rcx,%rax)
	movq	48(%rbx), %rax
	orq	56(%rbx), %rax
	orb	72(%rbx), %al
	jne	8f
	movq	%rbx, %rdi
	call	jsign
	testl	%eax, %eax
	je	8f
	pushq	chk_mod(%rip)
	movq	(%rbx), %rax
	movq	%rax, chk_mod(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	opures
	popq	chk_mod(%rip)
	jmp	9f
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%rbx
	ret
opures:						/* statements */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	movl	$1, %eax
	decl	%r12d
	js	9f
	movl	(%rbx), %ecx
	cmpl	$8, %ecx
	jae	8f
	cmpl	$7, %ecx
	je	7f
	cmpl	$3, %ecx
	jbe	2f
	movq	24(%rbx), %rdi			/* 4 5 6 have a condition */
	jmp	3f
2:	movq	16(%rbx), %rdi
	jmp	3f
7:	movq	120(%rbx), %rdi			/* for: only over range(a,b) */
	xorl	%eax, %eax
	cmpl	$3, (%rdi)
	jne	9f
	cmpl	$2, 40(%rdi)
	jne	9f
	movq	24(%rdi), %rdi
	leaq	jk_range(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	movl	$0, %eax
	jne	9f
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	(%rax), %rdi
	call	opurex
	testl	%eax, %eax
	je	9f
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
3:	call	opurex
	testl	%eax, %eax
	je	9f
	movl	(%rbx), %ecx
	cmpl	$3, %ecx
	jbe	8f
	cmpl	$4, %ecx
	je	4f
	cmpl	$6, %ecx
	je	6f
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
5:	call	opures
	testl	%eax, %eax
	je	9f
8:	subq	$-128, %rbx
	jmp	1b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	opures
	testl	%eax, %eax
	je	9f
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	jne	5b
	jmp	8b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	call	opures
	testl	%eax, %eax
	jne	61b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
opurex:						/* an expression */
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	$1, %eax
	testq	%rdi, %rdi
	je	9f
	movl	(%rbx), %ecx
	testl	%ecx, %ecx
	je	9f
	cmpl	$2, %ecx
	je	9f
	cmpl	$8, %ecx
	je	9f
	cmpl	$9, %ecx
	je	9f
	cmpl	$3, %ecx
	je	3f
	cmpl	$4, %ecx
	je	4f
	cmpl	$5, %ecx
	je	4f
8:	xorl	%eax, %eax
	jmp	9f
4:	movq	48(%rbx), %rdi
	call	opurex
	testl	%eax, %eax
	je	9f
	movq	56(%rbx), %rdi
	call	opurex
	jmp	9f
3:	movslq	40(%rbx), %r12
5:	decq	%r12
	js	6f
	movq	32(%rbx), %rdx
	movq	(%rdx,%r12,8), %rdi
	call	opurex
	testl	%eax, %eax
	jne	5b
	jmp	9f
6:	movq	24(%rbx), %rdi
	call	jres
	movq	16(%r11), %rdi
	testq	%rdi, %rdi
	je	7f
	call	opuref
	jmp	9f
7:	movq	24(%rbx), %rdi
	call	ma_find
	testq	%rax, %rax
	je	9f
	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the names and kinds of the function rdi, as jcompile1 does */
onames:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rdi, jfn(%rip)
	movq	(%rdi), %rax
	movq	%rax, chk_mod(%rip)
	movl	$0, jn(%rip)
	movl	$0, jpass(%rip)
	xorl	%r12d, %r12d
1:	cmpl	32(%rbx), %r12d
	jge	2f
	movslq	%r12d, %r13
	shlq	$4, %r13
	addq	24(%rbx), %r13
	movq	(%r13), %rdi
	xorl	%esi, %esi
	movl	$3, %edx
	call	jadd
	movslq	%eax, %rax
	shlq	$5, %rax
	leaq	jv(%rip), %rcx
	movl	8(%r13), %edx
	movl	%edx, 8(%rcx,%rax)
	incl	%r12d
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
	leaq	jv(%rip), %rcx
	movl	jn(%rip), %eax
4:	decl	%eax
	js	6f
	cmpl	$7, 8(%rcx)
	jne	5f
	movl	$6, 8(%rcx)
5:	addq	$32, %rcx
	jmp	4b
6:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the function rdi written here, its arguments at rsi > eax its answer */
	.set	OIF, 32*ONV+104
oinl:
	IN	OIF				/* 0.. jv  then the rest */
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	jn(%rip), %r13d
	cmpl	$ONV, %r13d
	ja	ono
	leaq	jv(%rip), %rsi
	movq	%rsp, %rdi
	movl	%r13d, %ecx
	shll	$2, %ecx
	rep movsq
	.set	OX, 32*ONV
	.macro	SAVE v, o
	movl	\v(%rip), %eax
	movl	%eax, OX+\o(%rsp)
	.endm
	.macro	REST v, o
	movl	OX+\o(%rsp), %eax
	movl	%eax, \v(%rip)
	.endm
	movq	jfn(%rip), %rax
	movq	%rax, OX(%rsp)
	movq	chk_mod(%rip), %rax
	movq	%rax, OX+8(%rsp)
	SAVE	jline, 16
	SAVE	oenv, 20
	SAVE	onv, 24
	SAVE	oretj, 28
	SAVE	olvl, 32
	SAVE	obrk, 36
	SAVE	ocon, 40
	call	omark
	movq	%rax, OX+48(%rsp)
	movslq	oln(%rip), %rax			/* whose call it is */
	cmpl	$24*2046, %eax
	jae	ono
	addl	$24, oln(%rip)
	leaq	oL(%rip), %rcx
	movl	olvl(%rip), %edx
	movl	8(%rcx,%rdx), %r8d
	incl	%r8d
	addq	%rax, %rcx
	movl	%edx, (%rcx)
	movl	jline(%rip), %edx
	movl	%edx, 4(%rcx)
	movl	%r8d, 8(%rcx)
	movq	%rbx, 16(%rcx)
	movl	%eax, olvl(%rip)
	cmpl	odmax(%rip), %r8d
	jle	1f
	movl	%r8d, odmax(%rip)
1:	movq	%rbx, %rdi
	call	onames
	movl	jn(%rip), %eax
	cmpl	$ONV, %eax
	ja	ono
	movl	%eax, onv(%rip)
	call	oenvn
	movl	%eax, oenv(%rip)
	leaq	oEn(%rip), %r8
	leaq	(%r8,%rax,4), %r8
	movl	onv(%rip), %ecx
	movq	%r8, %rdi
	xorl	%eax, %eax
	incl	%ecx
	rep stosl
	xorl	%ecx, %ecx
2:	cmpl	32(%rbx), %ecx
	jge	3f
	movl	(%r12,%rcx,4), %eax
	movl	%eax, 4(%r8,%rcx,4)
	incl	%ecx
	jmp	2b
3:	call	ojoin
	movl	%eax, oretj(%rip)
	movl	%eax, %r14d
	movl	$0, obrk(%rip)
	movl	$0, ocon(%rip)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	osts
	cmpl	$0, odead(%rip)
	jne	4f
	cmpl	$0, 36(%rbx)
	jne	ono
	xorl	%edi, %edi
	call	oconst
	leaq	oEn(%rip), %r8
	movl	oenv(%rip), %ecx
	movl	%eax, (%r8,%rcx,4)
	movl	%r14d, %edi
	call	ojump
4:	movq	OX+48(%rsp), %rdi
	movq	%rdi, %rsi			/* one way out: what is known there stays */
	movl	%r14d, %edi
	call	okeep
	movl	$0, onv(%rip)			/* only its answer is wanted */
	movl	%r14d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	je	5f
	xorl	%edi, %edi
	call	oconst
	movl	%eax, %r15d
	jmp	6f
5:	leaq	oEn(%rip), %r8
	movl	oenv(%rip), %ecx
	movl	(%r8,%rcx,4), %r15d
	testl	%r15d, %r15d
	je	ono
6:	movq	OX(%rsp), %rax
	movq	%rax, jfn(%rip)
	movq	OX+8(%rsp), %rax
	movq	%rax, chk_mod(%rip)
	REST	jline, 16
	REST	oenv, 20
	REST	onv, 24
	REST	oretj, 28
	REST	olvl, 32
	REST	obrk, 36
	REST	ocon, 40
	movl	%r13d, jn(%rip)
	movq	%rsp, %rsi
	leaq	jv(%rip), %rdi
	movl	%r13d, %ecx
	shll	$2, %ecx
	rep movsq
	movl	%r15d, %eax
	OUT	OIF

/* ---- statements ------------------------------------------------------------------------------------------------------------------------ */

/* rdi statements, esi how many */
osts:
	IN	24
	movq	%rdi, %rbx
	movl	%esi, %r12d
.Lot_next:
	decl	%r12d
	js	.Lot_out
	cmpl	$0, odead(%rip)
	jne	.Lot_out
	movl	4(%rbx), %eax
	movl	%eax, jline(%rip)
	movl	(%rbx), %eax
	cmpl	$1, %eax
	jb	.Lot_ex
	cmpl	$2, %eax
	jbe	.Lot_set
	cmpl	$4, %eax
	jb	.Lot_ret
	je	.Lot_if
	cmpl	$6, %eax
	je	.Lot_m
	cmpl	$8, %eax
	je	.Lot_brk
	cmpl	$9, %eax
	je	.Lot_con
	movq	%rbx, %rdi
	call	oloop
.Lot_done:
	subq	$-128, %rbx
	jmp	.Lot_next
.Lot_out:
	OUT	24
.Lot_brk:
	movl	obrk(%rip), %edi
	jmp	1f
.Lot_con:
	movl	ocon(%rip), %edi
1:	testl	%edi, %edi
	je	ono
	call	ojump
	jmp	.Lot_done
.Lot_ex:
	movq	16(%rbx), %rdi
	cmpl	$3, (%rdi)
	jne	1f
	call	jt
	cmpl	$4, %eax
	jbe	1f
	movq	16(%rbx), %rdi
	call	ocall
	jmp	.Lot_done
1:	movq	16(%rbx), %rdi
	call	oex
	jmp	.Lot_done
.Lot_set:
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	ono
	movslq	%eax, %r13
	cmpl	$0, oreg(%rip)
	je	3f
	cmpl	$0, olvl(%rip)
	jne	3f
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%r13)
	je	3f
	movq	16(%rbx), %rax			/* xs = push(xs, e) */
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
	movq	%rdi, 8(%rsp)
	call	jt
	cmpl	opt_elem(%rip), %eax
	jne	ono
	movq	8(%rsp), %rdi
	call	oex
	movl	%eax, %edx
	leaq	olp(%rip), %rcx
	movl	(%rcx,%r13,4), %esi
	leaq	olc(%rip), %rcx
	movl	(%rcx,%r13,4), %r14d
	movl	$O_PUSH|F_KEEP<<16, %edi
	cmpl	$4, opt_elem(%rip)
	jne	2f
	orl	$F_FLO<<16, %edi
2:	call	onew
	leaq	oV(%rip), %r9
	movl	%r14d, IM(%r9,%rax)
	call	oadd
	jmp	.Lot_done
3:	movq	%r13, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	movl	8(%rdx,%rcx), %r14d
	movl	oenv(%rip), %ecx
	leal	1(%rcx,%r13), %r15d
	cmpl	$1, (%rbx)
	je	1f
	leaq	oEn(%rip), %r8
	cmpl	$0, (%r8,%r15,4)
	je	ono
1:	movq	16(%rbx), %rdi
	call	jt
	cmpl	$4, %eax
	ja	ono
	sete	%cl
	cmpl	$4, %r14d
	sete	%dl
	cmpb	%cl, %dl
	jne	ono
	movq	16(%rbx), %rdi
	call	oex
	leaq	oEn(%rip), %r8
	movl	%eax, (%r8,%r15,4)
	jmp	.Lot_done
.Lot_ret:
	movq	16(%rbx), %rdi
	call	jt
	movq	jfn(%rip), %rcx
	cmpl	36(%rcx), %eax
	jne	ono
	cmpl	$0, olvl(%rip)
	jne	1f
	cmpl	$0, oreg(%rip)
	jne	ono
1:	cmpl	$0, other(%rip)
	je	11f
	cmpl	$0, olvl(%rip)
	jne	11f
	movq	16(%rbx), %rdi
	call	oself1
	testl	%eax, %eax
	je	11f
	movq	16(%rbx), %rdi
	call	oagain1
	jmp	.Lot_done
11:	movq	16(%rbx), %rdi
	call	oex
	movl	oretj(%rip), %edi
	testl	%edi, %edi
	je	2f
	movl	oenv(%rip), %ecx
	leaq	oEn(%rip), %r8
	movl	%eax, (%r8,%rcx,4)
	call	ojump
	jmp	.Lot_done
2:	movl	%eax, %esi
	call	oret
	jmp	.Lot_done
.Lot_if:
	movq	%rbx, %rdi
	call	oselect
	testl	%eax, %eax
	jne	.Lot_done
	call	omark
	movq	%rax, (%rsp)
	call	ojoin
	movl	%eax, %r13d
	call	ojoin
	movl	%eax, %r14d
	movq	24(%rbx), %rdi
	movl	%r13d, %esi
	movl	%r14d, %edx
	call	ocond
	movl	%r13d, %edi
	movq	(%rsp), %rsi
	call	okeep
	movl	%r13d, %edi
	call	oplace
	movl	%r13d, %edi
	call	oapply
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	osts
	cmpq	$0, 48(%rbx)
	jne	2f
	movl	%r14d, %edi
	call	ojump
	movq	(%rsp), %rdi
	call	oback
	movl	%r14d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	.Lot_done
	movl	%r14d, %edi
	call	oapply
	jmp	.Lot_done
2:	call	ojoin
	movl	%eax, %r15d
	movl	%eax, %edi
	call	ojump
	movq	(%rsp), %rdi
	call	oback
	movl	%r14d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	3f
	movl	%r14d, %edi
	call	oapply
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	osts
	movl	%r15d, %edi
	call	ojump
	movq	(%rsp), %rdi
	call	oback
3:	movl	%r15d, %edi
	call	oplace
	jmp	.Lot_done
.Lot_m:						/* of an Int */
	movq	24(%rbx), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	24(%rbx), %rdi
	call	oint
	movl	%eax, %r15d
	call	omark
	movq	%rax, (%rsp)
	call	ojoin
	movl	%eax, %ebp			/* the end */
	xorl	%r13d, %r13d
1:	cmpl	$0, odead(%rip)
	jne	8f
	cmpl	104(%rbx), %r13d
	jge	7f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movl	(%rdi), %eax
	cmpl	$14, %eax
	jae	ono
	testl	%eax, %eax
	je	3f
	cmpl	$2, %eax
	jne	6f
	movq	16(%rdi), %rdi
	cmpw	$'_', (%rdi)
	je	2f
	leaq	jk_else(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	6f
2:	call	5f				/* any */
	movl	$1, odead(%rip)
	jmp	8f
3:	movq	8(%rdi), %rdi
	call	oconst
	movl	%eax, 12(%rsp)
	call	ojoin
	movl	%eax, 8(%rsp)
	call	ojoin
	movl	%eax, %r14d
	movl	$4<<24, %edi
	movl	%r15d, %esi
	movl	12(%rsp), %edx
	movl	8(%rsp), %ecx
	movl	%r14d, %r8d
	call	obranch
	movl	8(%rsp), %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	4f
	movl	8(%rsp), %edi
	call	oapply
	call	5f
4:	movq	(%rsp), %rdi
	call	oback
	movl	%r14d, %edi
	call	oplace
6:	incl	%r13d
	jmp	1b
5:	subq	$8, %rsp
	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	call	osts
	movl	%ebp, %edi
	call	ojump
	addq	$8, %rsp
	ret
7:	movl	%ebp, %edi
	call	ojump
8:	movq	(%rsp), %rdi
	call	oback
	movl	%ebp, %edi
	call	oplace
	jmp	.Lot_done

/* Are the statements rdi, esi of them, only assignments of whole numbers with little to compute? oflc less what they take, below 0 no.
 * r12 ends as the only variable that they read (-1 none, -2 more than one) */
oflat:
	pushq	%rbx
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r13d
1:	decl	%r13d
	js	9f
	movl	(%rbx), %eax
	decl	%eax
	cmpl	$1, %eax
	ja	8f
	movq	16(%rbx), %rdi
	call	jt
	cmpl	$1, %eax
	jne	8f
	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	8f
	movslq	%eax, %rax
	shlq	$5, %rax
	leaq	jv(%rip), %rdx
	cmpl	$1, 8(%rdx,%rax)
	jne	8f
	movq	16(%rbx), %rdi
	call	oflatx
	subq	$-128, %rbx
	jmp	1b
8:	movl	$-1000, oflc(%rip)
9:	addq	$8, %rsp
	popq	%r13
	popq	%rbx
	ret
oflatx:						/* the expression rdi */
	pushq	%rbx
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	cmpl	$2, %eax
	je	2f
	cmpl	$4, %eax
	jne	8f
	decl	oflc(%rip)
	movzbl	64(%rbx), %ecx
	cmpb	$'/', %cl
	jne	3f
	movq	56(%rbx), %rax			/* only by a power of 2 */
	cmpl	$0, (%rax)
	jne	8f
	movq	8(%rax), %rcx
	cmpq	$1, %rcx
	jle	8f
	leaq	-1(%rcx), %rdx
	testq	%rcx, %rdx
	jne	8f
3:	movq	48(%rbx), %rdi
	call	oflatx
	movq	56(%rbx), %rdi
	call	oflatx
	jmp	9f
2:	movq	16(%rbx), %rdi
	call	jslot
	cmpl	$-1, %r12d
	je	21f
	cmpl	%eax, %r12d
	je	9f
	movl	$-2, %r12d
	jmp	9f
21:	movl	%eax, %r12d
	jmp	9f
8:	movl	$-1000, oflc(%rip)
9:	popq	%rbx
	ret

/* both ways of the statement rbx, one after the other, and then one of the two for each variable. r13 its condition > eax 0: something in
 * them may be an error, and nothing was made */
	.set	OSF, 8*ONV+72
oboth:
	IN	OSF				/* 0 the variables before  4*(ONV+1) after the first way */
	.set	QB, 8*ONV+8
	movl	otail(%rip), %r14d
	call	omark
	movq	%rax, QB(%rsp)
	movl	oenv(%rip), %eax
	leaq	oEn(%rip), %rsi
	leaq	(%rsi,%rax,4), %r12
	movq	%r12, %rsi
	movq	%rsp, %rdi
	movl	onv(%rip), %ecx
	incl	%ecx
	rep movsl
	leaq	oV(%rip), %rbp
	movl	A(%rbp,%r13), %edi
	movl	B(%rbp,%r13), %esi
	movzbl	CC(%rbp,%r13), %edx
	call	ofact
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	osts
	movq	QB(%rsp), %rdi
	call	oback
	movq	%r12, %rsi
	leaq	4*ONV+4(%rsp), %rdi
	movl	onv(%rip), %ecx
	incl	%ecx
	rep movsl
	movq	%rsp, %rsi
	movq	%r12, %rdi
	movl	onv(%rip), %ecx
	incl	%ecx
	rep movsl
	cmpq	$0, 48(%rbx)
	je	1f
	movl	A(%rbp,%r13), %edi
	movl	B(%rbp,%r13), %esi
	movzbl	CC(%rbp,%r13), %edx
	xorl	$1, %edx
	call	ofact
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	osts
	movq	QB(%rsp), %rdi
	call	oback
1:	movl	%r14d, %eax
2:	movl	NX(%rbp,%rax), %eax
	testl	%eax, %eax
	je	3f
	testb	$F_TRAP, FL(%rbp,%rax)
	je	2b
	movl	%r14d, otail(%rip)		/* as if nothing had been made */
	movl	$0, NX(%rbp,%r14)
	movq	%rsp, %rsi
	movq	%r12, %rdi
	movl	onv(%rip), %ecx
	incl	%ecx
	rep movsl
	xorl	%eax, %eax
	jmp	9f
3:	xorl	%r15d, %r15d
4:	cmpl	onv(%rip), %r15d
	jg	8f
	movl	4*ONV+4(%rsp,%r15,4), %esi
	movl	(%r12,%r15,4), %edx
	cmpl	%esi, %edx
	je	5f
	xorl	%eax, %eax
	testl	%esi, %esi
	je	41f
	testl	%edx, %edx
	je	41f
	movl	$O_SEL, %edi
	call	onew
	leaq	oV(%rip), %rcx
	movl	A(%rcx,%rax), %esi
	movl	B(%rcx,%rax), %edx
	movl	%r13d, IM(%rcx,%rax)
	movq	LO(%rcx,%rsi), %rdi
	cmpq	LO(%rcx,%rdx), %rdi
	cmovg	LO(%rcx,%rdx), %rdi
	movq	%rdi, LO(%rcx,%rax)
	movq	HI(%rcx,%rsi), %rdi
	cmpq	HI(%rcx,%rdx), %rdi
	cmovl	HI(%rcx,%rdx), %rdi
	movq	%rdi, HI(%rcx,%rax)
	call	oadd
41:	movl	%eax, (%r12,%r15,4)
5:	incl	%r15d
	jmp	4b
8:	movl	$1, %eax
9:	OUT	OSF

/* the `?` rdi without jumps, when both ways are short: nobody has to guess which one it will be > eax 1 done */
oselect:
	IN	40
	movq	%rdi, %rbx
	cmpq	onosel(%rip), %rdi
	je	.Los_no
	movq	24(%rbx), %rax
	cmpl	$5, (%rax)
	jne	.Los_no
	cmpb	$'&', 64(%rax)
	je	.Los_no
	cmpb	$'|', 64(%rax)
	je	.Los_no
	movq	48(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Los_no
	movq	24(%rbx), %rax
	movq	56(%rax), %rdi
	call	jt
	cmpl	$1, %eax
	jne	.Los_no
	movl	$5, oflc(%rip)
	movl	$-1, %r12d
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	oflat
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	1f
	call	oflat
1:	cmpl	$0, oflc(%rip)
	js	.Los_no
	movq	24(%rbx), %rdi
	call	oint
	movl	%eax, %r13d
	leaq	oV(%rip), %rbp
	cmpb	$O_SET, (%rbp,%rax)
	jne	.Los_no
	call	oboth
	testl	%eax, %eax
	jne	.Los_yes
	/* v = v + 1: always, but it may be 0 */
	cmpq	$0, 48(%rbx)
	jne	3f
	cmpl	$1, 40(%rbx)
	jne	3f
	movq	32(%rbx), %r14
	movq	16(%r14), %rdi
	cmpl	$4, (%rdi)
	jne	3f
	cmpb	$'+', 64(%rdi)
	jne	3f
	movq	56(%rdi), %rax
	cmpl	$0, (%rax)
	jne	3f
	movq	8(%rax), %r15
	cmpq	$0, %r15
	jle	3f
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	3f
	movq	16(%rax), %rdi
	call	jslot
	movl	%eax, (%rsp)
	movq	8(%r14), %rdi
	call	jslot
	cmpl	%eax, (%rsp)
	jne	3f
	cmpq	$1, %r15			/* one more: with the carry */
	jne	21f
	movzbl	CC(%rbp,%r13), %ecx
	cmpl	$12, %ecx
	jb	21f
	movl	A(%rbp,%r13), %eax
	movl	B(%rbp,%r13), %ecx
	cmpq	$0, LO(%rbp,%rax)
	js	21f
	cmpq	$0, LO(%rbp,%rcx)
	js	21f
	cmpb	$O_CONST, (%rbp,%rax)
	je	21f
	movl	(%rsp), %r14d
	addl	oenv(%rip), %r14d
	leaq	oEn(%rip), %r8
	movl	4(%r8,%r14,4), %esi
	testl	%esi, %esi
	je	ono
	movl	$O_MORE|F_TRAP<<16, %edi
	xorl	%edx, %edx
	call	onew
	movl	%r13d, IM(%rbp,%rax)
	movl	A(%rbp,%rax), %ecx
	movq	LO(%rbp,%rcx), %rdx
	movq	%rdx, LO(%rbp,%rax)
	movq	HI(%rbp,%rcx), %rdx
	incq	%rdx
	jno	22f
	MX	%rdx
22:	movq	%rdx, HI(%rbp,%rax)
	call	oadd
	leaq	oEn(%rip), %r8
	movl	otail(%rip), %eax
	movl	%eax, 4(%r8,%r14,4)
	jmp	.Los_yes
21:	movq	%r15, %rdi
	call	oconst
	movl	%r13d, %edi
	movl	%eax, %esi
	call	oimul
	movl	(%rsp), %r14d
	addl	oenv(%rip), %r14d
	leaq	oEn(%rip), %r8
	movl	4(%r8,%r14,4), %edi
	testl	%edi, %edi
	je	ono
	movl	%eax, %esi
	call	oiadd
	leaq	oEn(%rip), %r8
	movl	%eax, 4(%r8,%r14,4)
	jmp	.Los_yes
3:	/* what may be too big is not when the only variable is below 2^58: then without jumps, and as always when it is not */
	testl	%r12d, %r12d
	js	.Los_no
	addl	oenv(%rip), %r12d
	leaq	oEn(%rip), %r8
	movl	4(%r8,%r12,4), %r12d
	testl	%r12d, %r12d
	je	.Los_no
	cmpq	$0, LO(%rbp,%r12)
	js	.Los_no
	movabsq	$0x400000000000000, %rdi
	cmpq	%rdi, HI(%rbp,%r12)
	jle	.Los_no
	movl	otail(%rip), %eax
	movl	%eax, (%rsp)
	call	oconst
	movl	%eax, 4(%rsp)
	call	ojoin
	movl	%eax, %r14d
	call	ojoin
	movl	%eax, %r15d
	call	ojoin
	movl	%eax, 8(%rsp)
	call	omark
	movq	%rax, 16(%rsp)
	movl	$14<<24, %edi
	movl	%r12d, %esi
	movl	4(%rsp), %edx
	movl	%r14d, %ecx
	movl	%r15d, %r8d
	call	obranch
	movl	%r14d, %edi
	call	oplace
	movl	%r14d, %edi
	call	oapply
	call	oboth
	testl	%eax, %eax
	jne	4f
	movl	(%rsp), %eax			/* neither: as if nothing had been made */
	movl	%eax, otail(%rip)
	movl	$0, NX(%rbp,%rax)
	movl	$0, odead(%rip)
	movq	16(%rsp), %rdi
	call	oback
	jmp	.Los_no
4:	movl	8(%rsp), %edi
	call	ojump
	movq	16(%rsp), %rdi
	call	oback
	movl	%r15d, %edi
	call	oplace
	movq	onosel(%rip), %r12
	movq	%rbx, onosel(%rip)
	movq	%rbx, %rdi
	movl	$1, %esi
	call	osts
	movq	%r12, onosel(%rip)
	movl	8(%rsp), %edi
	call	ojump
	movq	16(%rsp), %rdi
	call	oback
	movl	8(%rsp), %edi
	call	oplace
.Los_yes:
	movl	$1, %eax
	jmp	9f
.Los_no:
	xorl	%eax, %eax
9:	OUT	40

/* is the expression rdi a call of the function that we are making, with arguments of its kinds? > eax */
oself1:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpl	$3, (%rbx)
	jne	8f
	movq	24(%rbx), %rdi
	call	juser
	cmpq	oroot(%rip), %rax
	jne	8f
	movl	40(%rbx), %r12d
	cmpl	32(%rax), %r12d
	jne	8f
1:	decl	%r12d
	js	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	jt
	movl	%r12d, %ecx
	shll	$4, %ecx
	movq	oroot(%rip), %rdx
	addq	24(%rdx), %rcx
	cmpl	8(%rcx), %eax
	je	1b
8:	xorl	%eax, %eax
	jmp	9f
2:	movl	$1, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* it begins again with the arguments of the call rdi */
oagain1:
	IN	40
	movq	%rdi, %rbx
	xorl	%r12d, %r12d
1:	cmpl	40(%rbx), %r12d
	jge	2f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	oex
	movl	%eax, (%rsp,%r12,4)
	incl	%r12d
	jmp	1b
2:	movl	$O_NEXT|F_KEEP<<16, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	call	oadd
	movl	$O_JMP, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r13d
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	movl	other(%rip), %ecx
	movl	%ecx, IM(%r9,%rax)
	call	oadd
	movl	other(%rip), %r14d		/* its phis come after it, in order */
	xorl	%r12d, %r12d
3:	cmpl	40(%rbx), %r12d
	jge	4f
	leaq	oV(%rip), %r9
	movl	NX(%r9,%r14), %r14d
	movl	%r13d, %edi
	movl	%r14d, %esi
	movl	(%rsp,%r12,4), %edx
	call	omove
	incl	%r12d
	jmp	3b
4:	movl	$1, odead(%rip)
	OUT	40
/* do the statements rdi, esi of them, end the function by calling it? > eax */
ofinds:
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
	je	3f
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
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
3:	movq	16(%rbx), %rdi
	call	oself1
	testl	%eax, %eax
	jne	9b
	jmp	8b
4:	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	41f
	call	ofinds
	testl	%eax, %eax
	jne	9b
41:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	jmp	7f
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
7:	call	ofinds
	testl	%eax, %eax
	jne	9b
	jmp	8b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	call	ofinds
	testl	%eax, %eax
	jne	9b
	jmp	61b
/* a place at the beginning of the function rbx to come back to */
ohead:
	IN
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	ofinds
	testl	%eax, %eax
	je	9f
	movl	$1, ocalls(%rip)
	movl	$O_JMP, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r13d
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	call	oadd
	movl	$O_LABEL|1<<24, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, other(%rip)
	leaq	oV(%rip), %r9
	movl	%eax, IM(%r9,%r13)
	call	oadd
	xorl	%r12d, %r12d
1:	cmpl	32(%rbx), %r12d
	jge	2f
	leaq	oEn(%rip), %r8
	movl	4(%r8,%r12,4), %r14d
	leaq	oV(%rip), %r9
	movzbl	TY(%r9,%r14), %edi
	shll	$8, %edi
	orl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r15d
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	call	oadd
	movl	%r13d, %edi
	movl	%r15d, %esi
	movl	%r14d, %edx
	call	omove
	leaq	oEn(%rip), %r8
	movl	%r15d, 4(%r8,%r12,4)
	movslq	oan(%rip), %rcx
	incl	oan(%rip)
	leaq	oA(%rip), %rdx
	movl	%r15d, (%rdx,%rcx,4)
	incl	%r12d
	jmp	1b
2:	movl	oan(%rip), %esi
	subl	%r12d, %esi
	movl	%r12d, %edx
	movl	$O_TAIL, %edi
	call	onew
	call	oadd
9:	OUT

/* the answer is esi */
oret:	movl	$O_RET, %edi
	xorl	%edx, %edx
	subq	$8, %rsp
	call	onew
	call	oadd
	movl	$1, odead(%rip)
	addq	$8, %rsp
	ret

/* which variables do the statements rdi, esi of them, write? rdx a byte for each: 1 it does  2 not only by adding a constant that is not
 * below 0  4 not only by taking one away */
owrs:
	IN
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rdx, %r15
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$2, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$7, %eax
	je	7f
8:	subq	$-128, %rbx
	jmp	1b
9:	OUT
2:	movq	8(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	js	8b
	cmpl	$ONV, %eax
	jae	ono
	movslq	%eax, %r13
	movl	$7, %r14d
	movq	16(%rbx), %rdi			/* v = v + 3 */
	cmpl	$4, (%rdi)
	jne	3f
	movq	48(%rdi), %rax
	cmpl	$2, (%rax)
	jne	3f
	movq	56(%rdi), %rcx
	cmpl	$0, (%rcx)
	jne	3f
	cmpq	$0, 8(%rcx)
	js	3f
	cmpb	$'+', 64(%rdi)
	je	21f
	cmpb	$'-', 64(%rdi)
	jne	3f
21:	pushq	%rdi
	pushq	%rdi
	movq	16(%rax), %rdi
	call	jslot
	popq	%rdi
	popq	%rdi
	cmpl	%eax, %r13d
	jne	3f
	movl	$5, %r14d
	cmpb	$'+', 64(%rdi)
	je	3f
	movl	$3, %r14d
3:	orb	%r14b, (%r15,%r13)
	jmp	8b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	movq	%r15, %rdx
	call	owrs
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
41:	movq	%r15, %rdx
	call	owrs
	jmp	8b
5:	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	jmp	41b
6:	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	movq	%r15, %rdx
	call	owrs
	jmp	61b
7:	movq	%rbx, %rdi
	call	jloopv
	movslq	%eax, %r13
	shlq	$5, %r13
	leaq	jv+12(%rip), %rcx
	addq	%rcx, %r13
	orl	$2, (%r13)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	movq	%r15, %rdx
	call	owrs
	andl	$-3, (%r13)
	jmp	8b

/* the condition rdi is true with the variables as they are: only what needs no new step */
oassume:
	IN
	movq	%rdi, %rbx
	cmpl	$5, (%rbx)
	jne	9f
	cmpb	$'&', 64(%rbx)
	jne	1f
	movq	48(%rbx), %rdi
	call	oassume
	movq	56(%rbx), %rdi
	call	oassume
	jmp	9f
1:	cmpb	$'|', 64(%rbx)
	je	9f
	movq	48(%rbx), %rdi
	call	2f
	movl	%eax, %r12d
	movq	56(%rbx), %rdi
	call	2f
	movl	%eax, %r13d
	testl	%r12d, %r12d
	je	9f
	testl	%r13d, %r13d
	je	9f
	leaq	jc_int(%rip), %rsi
	movzbl	64(%rbx), %eax
11:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	9f
	addq	$2, %rsi
	cmpl	%ecx, %eax
	jne	11b
	movzbl	-1(%rsi), %edx
	movl	%r12d, %edi
	movl	%r13d, %esi
	call	ofact
9:	OUT
2:	subq	$8, %rsp			/* an Int that is a variable or a constant > eax, or 0 */
	movl	(%rdi), %eax
	testl	%eax, %eax
	je	3f
	cmpl	$2, %eax
	jne	4f
	movq	%rdi, %r14
	call	jt
	cmpl	$1, %eax
	jne	4f
	movq	%r14, %rdi
	call	ovar
	jmp	5f
3:	movq	8(%rdi), %rdi
	call	oconst
	jmp	5f
4:	xorl	%eax, %eax
5:	addq	$8, %rsp
	ret

/* what is supposed of the variable esi of the loop rdi: > rcx its row */
oguess:
	leaq	oG(%rip), %rcx
	movl	ogn(%rip), %eax
1:	decl	%eax
	js	2f
	cmpq	%rdi, (%rcx)
	jne	11f
	cmpl	%esi, 8(%rcx)
	je	3f
11:	addq	$24, %rcx
	jmp	1b
2:	cmpl	$249, ogn(%rip)
	jae	ono
	incl	ogn(%rip)
	movq	%rdi, (%rcx)
	movl	%esi, 8(%rcx)
	movl	$0, 12(%rcx)
	MX	%rax
	movq	%rax, 16(%rcx)
3:	ret
/* the loop comes back with the value edx in the variable of the guess rcx, that is from edi on... : it was right, or everything is made again */
ocheck:						/* rcx the guess, edx the value, esi the phi */
	cmpl	$2, otry(%rip)			/* the last times nothing is supposed */
	jbe	9f
	leaq	oV(%rip), %r9
	cmpq	$0, LO(%r9,%rsi)
	js	1f
	cmpq	$0, LO(%r9,%rdx)
	jns	1f
	testl	$1, 12(%rcx)
	jne	1f
	orl	$1, 12(%rcx)
	jmp	oretry
1:	MX	%r8
	movq	HI(%r9,%rdx), %rax
	testl	$8|4, 12(%rcx)
	jne	11f
	cmpq	%rax, HI(%r9,%rsi)
	jge	9f
	orl	$8, 12(%rcx)			/* it can be more: how much, the next time says */
	jmp	oretry
11:	testl	$4, 12(%rcx)
	je	2f
	cmpq	16(%rcx), %rax
	jle	9f
	testl	$2, 12(%rcx)
	jne	9f
	movl	12(%rcx), %eax
	andl	$~4, %eax
	orl	$2, %eax
	movl	%eax, 12(%rcx)
	movq	%r8, 16(%rcx)
	jmp	oretry
2:	testl	$2, 12(%rcx)
	jne	9f
	cmpq	%r8, HI(%r9,%rsi)		/* its end is known already */
	jne	9f
	cmpq	%r8, %rax
	je	9f
	movq	%rax, 16(%rcx)
	orl	$4, 12(%rcx)
	jmp	oretry
9:	ret
oretry:	movl	$1, %eax
	movq	osp(%rip), %rsp
	jmp	ogiven

/* is t = t + x all that the loop rbx does, with x its variable edi, and whole numbers? > eax t, or -1 */
oadds:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movl	%edi, %r12d
	cmpl	$1, opt_elem(%rip)
	jne	8f
	cmpl	$1, 72(%rbx)
	jne	8f
	movq	64(%rbx), %rax
	movl	(%rax), %ecx
	decl	%ecx
	cmpl	$1, %ecx
	ja	8f
	movq	8(%rax), %rdi
	call	jslot
	movl	%eax, %r13d
	cmpl	%eax, %r12d
	je	8f
	movslq	%eax, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	cmpl	$1, 8(%rdx,%rcx)
	jne	8f
	movq	64(%rbx), %rax
	movq	16(%rax), %rdi
	cmpl	$4, (%rdi)
	jne	8f
	cmpb	$'+', 64(%rdi)
	jne	8f
	movq	48(%rdi), %rdi
	movl	%r13d, %esi
	call	9f
	jne	8f
	movq	64(%rbx), %rax
	movq	16(%rax), %rdi
	movq	56(%rdi), %rdi
	movl	%r12d, %esi
	call	9f
	jne	8f
	movl	%r13d, %eax
	jmp	7f
8:	movl	$-1, %eax
7:	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret
9:	cmpl	$2, (%rdi)
	jne	1f
	pushq	%rsi
	movq	16(%rdi), %rdi
	call	jslot
	popq	%rsi
	cmpl	%eax, %esi
1:	ret

/* the loop rdi */
	.set	OLF, 8*ONV+136
oloop:
	IN	OLF				/* 0 written  64 the phi of each  68+4*ONV.. places below */
	.set	Q, 64+4*ONV
	movq	%rdi, %rbx
	movq	%rsp, %rdi
	xorl	%eax, %eax
	movl	$OLF/8, %ecx
	rep stosq
	movl	obrk(%rip), %eax
	movl	%eax, Q(%rsp)
	movl	ocon(%rip), %eax
	movl	%eax, Q+4(%rsp)
	movl	oguard(%rip), %eax
	movl	%eax, Q+8(%rsp)
	movl	$0, oguard(%rip)
	call	ojoin
	movl	%eax, %r12d			/* in */
	call	ojoin
	movl	%eax, %r13d			/* out */
	movl	%eax, Q+12(%rsp)		/* out without being in */
	cmpl	$0, Q+8(%rsp)
	je	1f
	call	ojoin
	movl	%eax, Q+12(%rsp)
1:	call	omark
	movq	%rax, Q+16(%rsp)
	movl	$-1, Q+24(%rsp)			/* the variable of a loop over numbers  28 its end */
	cmpl	$7, (%rbx)
	je	2f
	movq	24(%rbx), %rdi
	movl	%r12d, %esi
	movl	Q+12(%rsp), %edx
	call	ocond
	jmp	3f
2:	movq	120(%rbx), %rdi
	cmpl	$2, (%rdi)
	jne	21f
	cmpl	$0, opt_elem(%rip)		/* over a list: its place in it counts, and it has no name */
	je	ono
	cmpl	$0, olvl(%rip)
	jne	ono
	movq	16(%rdi), %rdi
	call	jslot
	cmpl	$ONV, %eax
	jae	ono
	leaq	orl(%rip), %rcx
	testb	$2, (%rcx,%rax)
	je	ono
	testb	$8, (%rcx,%rax)
	jne	ono
	leaq	olp(%rip), %rcx
	movl	(%rcx,%rax,4), %edx
	movl	%edx, Q+60(%rsp)
	leaq	olc(%rip), %rcx
	movl	(%rcx,%rax,4), %edx
	movl	%edx, Q+28(%rsp)
	movq	%rbx, %rdi
	call	jloopv
	cmpl	$ONV, %eax
	jae	ono
	movl	%eax, Q+52(%rsp)
	movslq	%eax, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	orl	$2, 12(%rdx,%rcx)
	xorl	%edi, %edi
	call	oconst
	movl	%eax, Q+48(%rsp)
	movl	$12<<24, %edi
	movl	%eax, %esi
	movl	Q+28(%rsp), %edx
	movl	%r12d, %ecx
	movl	Q+12(%rsp), %r8d
	call	obranch
	jmp	3f
21:	movq	%rbx, %rdi
	call	jwrites
	testl	%eax, %eax
	jne	ono
	movq	%rbx, %rdi
	call	jloopv
	cmpl	$ONV, %eax
	jae	ono
	movl	%eax, Q+24(%rsp)
	movslq	%eax, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	cmpl	$1, 8(%rdx,%rcx)
	jne	ono
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	(%rax), %rdi
	call	oint
	movl	%eax, %r14d
	movq	120(%rbx), %rax
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
	call	oint
	movl	%eax, Q+28(%rsp)
	movl	oenv(%rip), %ecx
	addl	Q+24(%rsp), %ecx
	leaq	oEn(%rip), %r8
	movl	%r14d, 4(%r8,%rcx,4)
	movslq	Q+24(%rsp), %rcx		/* it has a name in the loop */
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	orl	$2, 12(%rdx,%rcx)
	movl	$12<<24, %edi
	movl	%r14d, %esi
	movl	Q+28(%rsp), %edx
	movl	%r12d, %ecx
	movl	Q+12(%rsp), %r8d
	call	obranch
3:	movl	%r12d, %edi
	movq	Q+16(%rsp), %rsi
	call	okeep
	movl	%r12d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	.Lol_after
	movl	%r12d, %edi
	call	oapply
	cmpl	$0, Q+60(%rsp)
	je	311f
	movl	Q+52(%rsp), %edi
	call	oadds
	testl	%eax, %eax
	js	311f
	movb	$7, (%rsp,%rax)			/* only a sum: many at a time */
	movl	oenv(%rip), %ecx
	leal	1(%rcx,%rax), %r14d
	leaq	oEn(%rip), %r8
	movl	(%r8,%r14,4), %r15d
	testl	%r15d, %r15d
	je	ono
	movq	64(%rbx), %rax			/* its line is that of the sum */
	movl	4(%rax), %eax
	movl	%eax, jline(%rip)
	movl	$O_SUM|F_TRAP<<16, %edi
	movl	Q+60(%rsp), %esi
	movl	Q+28(%rsp), %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	%r15d, IM(%r9,%rax)
	call	oadd
	leaq	oEn(%rip), %r8
	movl	otail(%rip), %eax
	movl	%eax, (%r8,%r14,4)
	movl	%r13d, %edi
	call	ojump
	jmp	.Lol_after
311:
	/* the loop begins */
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	movq	%rsp, %rdx
	call	owrs
	movl	Q+24(%rsp), %eax
	testl	%eax, %eax
	js	32f
	movb	$5, (%rsp,%rax)
32:	movl	$O_PRE, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r14d
	call	oadd
	movl	$O_JMP, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r15d
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	call	oadd
	incl	odep(%rip)
	movl	odep(%rip), %ecx
	cmpl	$60, %ecx
	jae	ono
	shll	$4, %ecx
	leaq	oLp(%rip), %rdx
	movl	%r14d, (%rdx,%rcx)
	movl	$O_LABEL|1<<24, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, Q+32(%rsp)
	leaq	oV(%rip), %r9
	movl	%eax, IM(%r9,%r15)
	call	oadd
	xorl	%ebp, %ebp			/* what changes in it */
4:	cmpl	onv(%rip), %ebp
	jge	5f
	cmpb	$0, (%rsp,%rbp)
	je	43f
	movl	oenv(%rip), %ecx
	leal	1(%rcx,%rbp), %r14d
	leaq	oEn(%rip), %r8
	movl	(%r8,%r14,4), %r12d
	testl	%r12d, %r12d
	je	43f
	leaq	oV(%rip), %r9
	movzbl	TY(%r9,%r12), %edi
	shll	$8, %edi
	orl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, 64(%rsp,%rbp,4)
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	testb	$2, (%rsp,%rbp)
	jne	41f
	movq	LO(%r9,%r12), %rcx
	movq	%rcx, LO(%r9,%rax)
41:	testb	$4, (%rsp,%rbp)
	jne	42f
	movq	HI(%r9,%r12), %rcx
	movq	%rcx, HI(%r9,%rax)
42:	call	oadd
	movl	%eax, Q+36(%rsp)
	movslq	%eax, %rcx
	leaq	oV(%rip), %r9
	cmpb	$0, TY(%r9,%rcx)
	jne	425f
	cmpl	$2, otry(%rip)
	jbe	425f
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	oguess
	leaq	oV(%rip), %r9
	movslq	Q+36(%rsp), %rdx
	testl	$1, 12(%rcx)
	jne	421f
	cmpq	$0, LO(%r9,%r12)
	js	421f
	cmpq	$0, LO(%r9,%rdx)
	jns	421f
	movq	$0, LO(%r9,%rdx)
421:	testl	$8|4, 12(%rcx)			/* the first time: no more than what it begins with, when it is not one that only grows */
	jne	422f
	testb	$2, (%rsp,%rbp)
	je	422f
	MX	%rax
	cmpq	%rax, HI(%r9,%r12)
	je	422f
	movq	HI(%r9,%r12), %rax
	movq	%rax, HI(%r9,%rdx)
	jmp	425f
422:	testl	$4, 12(%rcx)
	je	425f
	movq	16(%rcx), %rax
	cmpq	HI(%r9,%r12), %rax		/* and what it begins with */
	cmovl	HI(%r9,%r12), %rax
	movq	%rax, 16(%rcx)
	cmpq	%rax, HI(%r9,%rdx)
	jle	425f
	movq	%rax, HI(%r9,%rdx)
425:	movl	Q+36(%rsp), %eax
	leaq	oEn(%rip), %r8
	movl	%eax, (%r8,%r14,4)
	movl	%r15d, %edi
	movl	%eax, %esi
	movl	%r12d, %edx
	call	omove
43:	incl	%ebp
	jmp	4b
5:	cmpl	$0, Q+60(%rsp)
	je	50f
	movl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r12d
	leaq	oV(%rip), %r9
	movl	$0, MV(%r9,%rax)
	movq	$0, LO(%r9,%rax)
	call	oadd
	movl	%r15d, %edi
	movl	%r12d, %esi
	movl	Q+48(%rsp), %edx
	call	omove
	movl	%r12d, Q+48(%rsp)
	movl	%r12d, %edi
	movl	Q+28(%rsp), %esi
	movl	$12, %edx
	call	ofact
	movl	Q+60(%rsp), %edi
	movl	%r12d, %esi
	call	oelem
	movl	oenv(%rip), %ecx
	addl	Q+52(%rsp), %ecx
	leaq	oEn(%rip), %r8
	movl	%eax, 4(%r8,%rcx,4)
	jmp	52f
50:	movl	Q+24(%rsp), %eax
	testl	%eax, %eax
	js	51f
	movl	64(%rsp,%rax,4), %edi		/* the counter is below its end */
	movl	Q+28(%rsp), %esi
	movl	$12, %edx
	call	ofact
	jmp	52f
51:	movq	24(%rbx), %rdi
	call	oassume
52:	call	ojoin
	movl	%eax, ocon(%rip)
	movl	%eax, %r15d
	movl	%r13d, obrk(%rip)
	call	omark
	movq	%rax, Q+40(%rsp)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	osts
	movl	%r15d, %edi
	call	ojump
	movl	%r15d, %edi
	movq	Q+40(%rsp), %rsi		/* otherwise only what was known when the body began */
	call	okeep
	movl	%r15d, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	8f
	call	ojoin
	movl	%eax, %r12d			/* and again */
	movl	4(%rbx), %eax
	movl	%eax, jline(%rip)
	movslq	Q+24(%rsp), %rbp
	testl	%ebp, %ebp
	js	6f
	movl	$1, %edi
	call	oconst
	movl	64(%rsp,%rbp,4), %edi
	movl	%eax, %esi
	call	oiadd
	movl	oenv(%rip), %ecx
	addl	%ebp, %ecx
	leaq	oEn(%rip), %r8
	movl	%eax, 4(%r8,%rcx,4)
	movl	$12<<24, %edi
	movl	%eax, %esi
	movl	Q+28(%rsp), %edx
	movl	%r12d, %ecx
	movl	%r13d, %r8d
	call	obranch
	jmp	61f
6:	cmpl	$0, Q+60(%rsp)
	je	62f
	movl	$1, %edi
	call	oconst
	movl	Q+48(%rsp), %edi
	movl	%eax, %esi
	call	oiadd
	movl	%eax, Q+56(%rsp)
	movl	$12<<24, %edi
	movl	%eax, %esi
	movl	Q+28(%rsp), %edx
	movl	%r12d, %ecx
	movl	%r13d, %r8d
	call	obranch
	jmp	61f
62:	movq	24(%rbx), %rdi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	ocond
61:	leaq	oJ(%rip), %rcx			/* those go to the beginning */
	movl	4(%rcx,%r12), %r14d
7:	testl	%r14d, %r14d
	je	8f
	leaq	oI(%rip), %r15
	addq	%r14, %r15
	movl	(%r15), %r14d
	leaq	oV(%rip), %r9
	movl	Q+32(%rsp), %eax
	movl	%eax, IM(%r9,%r14)
	xorl	%ebp, %ebp
71:	cmpl	onv(%rip), %ebp
	jge	73f
	movl	64(%rsp,%rbp,4), %esi
	testl	%esi, %esi
	je	72f
	movl	4(%r15), %ecx
	leal	1(%rcx,%rbp), %ecx
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %edx
	testl	%edx, %edx
	je	ono
	leaq	oV(%rip), %r9
	movb	TY(%r9,%rdx), %al
	cmpb	%al, TY(%r9,%rsi)
	jne	ono
	testb	%al, %al
	jne	711f
	pushq	%rdx
	pushq	%rsi
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	oguess
	popq	%rsi
	popq	%rdx
	call	ocheck
711:	movl	%r14d, %edi
	call	omove
72:	incl	%ebp
	jmp	71b
73:	cmpl	$0, Q+60(%rsp)
	je	74f
	movl	%r14d, %edi
	movl	Q+48(%rsp), %esi
	movl	Q+56(%rsp), %edx
	call	omove
74:	movl	8(%r15), %r14d
	jmp	7b
8:	movl	$O_END, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r14d
	call	oadd
	movslq	olsn(%rip), %rax
	cmpl	$1020, %eax
	jae	ono
	incl	olsn(%rip)
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	Q+32(%rsp), %edx
	movl	%edx, (%rcx,%rax)
	movl	%r14d, 4(%rcx,%rax)
	decl	odep(%rip)
	movl	$1, odead(%rip)
.Lol_after:
	movq	Q+16(%rsp), %rdi
	call	oback
	movslq	Q+24(%rsp), %rax		/* it has no name after the loop */
	testl	%eax, %eax
	js	83f
	movq	%rax, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	andl	$-3, 12(%rdx,%rcx)
83:	cmpl	$0, Q+60(%rsp)
	je	84f
	movslq	Q+52(%rsp), %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	andl	$-3, 12(%rdx,%rcx)
84:	cmpl	$0, Q+8(%rsp)
	je	9f
	/* the loop that we were asked for: who never came in goes out with nothing to say */
	movl	Q+12(%rsp), %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	9f
	movl	$O_OUT, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	call	oadd
	movl	$1, odead(%rip)
9:	movl	%r13d, %edi
	call	oplace
	movslq	Q+24(%rsp), %rax
	testl	%eax, %eax
	js	91f
	addl	oenv(%rip), %eax
	leaq	oEn(%rip), %r8
	movl	$0, 4(%r8,%rax,4)
91:	cmpl	$0, Q+60(%rsp)
	je	95f
	movl	Q+52(%rsp), %eax
	addl	oenv(%rip), %eax
	leaq	oEn(%rip), %r8
	movl	$0, 4(%r8,%rax,4)
95:	movl	Q(%rsp), %eax
	movl	%eax, obrk(%rip)
	movl	Q+4(%rsp), %eax
	movl	%eax, ocon(%rip)
	cmpl	$0, Q+8(%rsp)
	je	99f
	cmpl	$0, odead(%rip)
	jne	99f
	/* its variables go back */
	xorl	%ebp, %ebp
	movl	oan(%rip), %r12d
	movl	%r12d, %r14d
	leaq	oA(%rip), %r15
92:	cmpl	onv(%rip), %ebp
	jge	94f
	cmpb	$0, (%rsp,%rbp)
	je	93f
	movslq	Q+24(%rsp), %rax
	cmpl	%eax, %ebp
	je	93f
	cmpl	$0, Q+60(%rsp)
	je	920f
	cmpl	Q+52(%rsp), %ebp
	je	93f
920:	movl	oenv(%rip), %ecx
	leal	1(%rcx,%rbp), %ecx
	leaq	oEn(%rip), %r8
	movl	(%r8,%rcx,4), %eax
	testl	%eax, %eax
	jne	921f
	leaq	orl(%rip), %rdx			/* of a list that grows, how many it has now */
	testb	$8, (%rdx,%rbp)
	je	922f
	leaq	olc(%rip), %rdx
	movl	(%rdx,%rbp,4), %eax
	movl	%eax, (%r15,%r14,4)
	leal	0x40000000(%rbp), %eax
	movl	%eax, 4(%r15,%r14,4)
	addl	$2, %r14d
	jmp	93f
922:
	movslq	%ebp, %rax			/* the variable of a loop inside of it does not go out; any other has to */
	shlq	$5, %rax
	leaq	jv(%rip), %rdx
	cmpq	$0, 16(%rdx,%rax)
	je	ono
	jmp	93f
921:	movl	%eax, (%r15,%r14,4)
	movl	%ebp, 4(%r15,%r14,4)
	addl	$2, %r14d
	cmpl	$8000, %r14d
	jae	ono
93:	incl	%ebp
	jmp	92b
94:	movl	%r14d, oan(%rip)
	movl	$O_OUT, %edi
	movl	%r12d, %esi
	movl	%r14d, %edx
	subl	%r12d, %edx
	call	onew
	call	oadd
	movl	$1, odead(%rip)
99:	OUT	OLF

/* ---- what is needed, and until when ---------------------------------------------------------------------------------------------------- */

/* rsi is called with eax, each value that the step edi reads */
oeach:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	leaq	oV(%rip), %rbx
	addq	%rdi, %rbx
	movq	%rsi, %r12
	movzbl	(%rbx), %ecx
	cmpl	$O_ADD, %ecx
	jb	9f
	cmpl	$O_FDIV, %ecx
	jbe	2f
	cmpl	$O_ITOF, %ecx
	je	1f
	cmpl	$O_DIVC, %ecx
	je	1f
	cmpl	$O_RET, %ecx
	je	1f
	cmpl	$O_CALL, %ecx
	je	4f
	cmpl	$O_TAIL, %ecx
	je	4f
	cmpl	$O_OUT, %ecx
	je	5f
	cmpl	$O_AND, %ecx
	je	2f
	cmpl	$O_SUM, %ecx
	je	3f
	cmpl	$O_MORE, %ecx
	je	10f
	cmpl	$O_PUSH, %ecx
	je	3f
	cmpl	$O_ELEM, %ecx
	jae	2f
	cmpl	$O_SEL, %ecx
	jne	11f
10:
	movl	IM(%rbx), %eax
	leaq	oV(%rip), %rcx
	movl	A(%rcx,%rax), %eax
	call	*%r12
	movl	IM(%rbx), %eax
	leaq	oV(%rip), %rcx
	movl	B(%rcx,%rax), %eax
	call	*%r12
	jmp	2f
11:	cmpl	$O_BR, %ecx
	ja	9f
	cmpl	$O_FMA, %ecx
	je	3f
	cmpl	$O_STORE, %ecx
	jne	2f
3:	movl	IM(%rbx), %eax
	call	*%r12
2:	movl	B(%rbx), %eax
	testl	%eax, %eax
	je	1f
	call	*%r12
1:	movl	A(%rbx), %eax
	testl	%eax, %eax
	je	9f
	call	*%r12
	jmp	9f
4:	movl	$1, %r14d
	jmp	6f
5:	movl	$2, %r14d
6:	xorl	%r13d, %r13d
7:	cmpl	B(%rbx), %r13d
	jge	9f
	movl	A(%rbx), %eax
	addl	%r13d, %eax
	leaq	oA(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	call	*%r12
	addl	%r14d, %r13d
	jmp	7b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

olives:	movl	obgn(%rip), %ebx		/* and those that are asked before the loop */
1:	decl	%ebx
	js	2f
	leaq	obg(%rip), %rcx
	movl	(%rcx,%rbx,8), %eax
	call	olive
	leaq	obg(%rip), %rcx
	movl	4(%rcx,%rbx,8), %eax
	call	olive
	jmp	1b
2:	ret
olive:						/* eax is needed */
	leaq	oV(%rip), %r9
	incl	US(%r9,%rax)
	testb	$F_LIVE, FL(%r9,%rax)
	jne	1f
	orb	$F_LIVE, FL(%r9,%rax)
	cmpb	$O_FCONST, (%r9,%rax)
	jbe	1f
	movslq	opn(%rip), %rcx
	leaq	oWk(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	incl	opn(%rip)
1:	ret

oalive:						/* all that is needed */
	IN
	movl	$0, opn(%rip)
	call	olives
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	testb	$F_TRAP|F_KEEP, FL(%rbp,%rbx)
	jne	2f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_STORE, %ecx
	je	2f
	cmpl	$O_BR, %ecx
	je	2f
	cmpl	$O_RET, %ecx
	je	2f
	cmpl	$O_OUT, %ecx
	jne	21f
2:	movl	%ebx, %eax
	call	olive
	decl	US(%rbp,%rbx)
	jmp	3f
21:	cmpl	$O_TAIL, %ecx
	je	2b
	jmp	1b
3:	movslq	opn(%rip), %rcx
	decl	%ecx
	js	1b
	movl	%ecx, opn(%rip)
	leaq	oWk(%rip), %rdx
	movl	(%rdx,%rcx,4), %r12d
	cmpb	$O_PHI, (%rbp,%r12)
	je	4f
	movl	%r12d, %edi
	leaq	olive(%rip), %rsi
	call	oeach
	jmp	3b
4:	movl	MV(%rbp,%r12), %r13d
	leaq	oM(%rip), %r14
5:	testl	%r13d, %r13d
	je	3b
	movl	4(%r14,%r13), %eax
	call	olive
	movl	12(%r14,%r13), %r13d
	jmp	5b
9:	OUT

/* x*k + c in one step, when k is a power of 2: then nothing is rounded twice nor once less */
ofuse:
	IN
	cmpl	$1, opt_fma(%rip)
	jne	9f
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_FADD, (%rbp,%rbx)
	jne	1b
	testb	$F_LIVE, FL(%rbp,%rbx)
	je	1b
	movl	A(%rbp,%rbx), %r12d
	movl	B(%rbp,%rbx), %r13d
	cmpb	$O_FCONST, (%rbp,%r12)
	jne	2f
	xchgl	%r12d, %r13d
2:	cmpb	$O_FCONST, (%rbp,%r13)
	jne	1b
	cmpb	$O_FMUL, (%rbp,%r12)
	jne	1b
	cmpl	$1, US(%rbp,%r12)
	jne	1b
	movq	IM(%rbp,%r13), %rax		/* c is not tiny (nor infinite) */
	shrq	$52, %rax
	andl	$2047, %eax
	cmpl	$123, %eax
	jb	1b
	cmpl	$1500, %eax
	ja	1b
	movl	A(%rbp,%r12), %r14d
	movl	B(%rbp,%r12), %r15d
	cmpb	$O_FCONST, (%rbp,%r14)
	jne	3f
	xchgl	%r14d, %r15d
3:	cmpb	$O_FCONST, (%rbp,%r15)
	jne	1b
	cmpb	$O_FCONST, (%rbp,%r14)
	je	1b
	movq	IM(%rbp,%r15), %rax
	movq	%rax, %rcx
	shlq	$12, %rcx
	jne	1b
	shrq	$52, %rax
	andl	$2047, %eax
	cmpl	$900, %eax
	jb	1b
	cmpl	$1100, %eax
	ja	1b
	movb	$O_FMA, (%rbp,%rbx)
	movl	%r14d, A(%rbp,%rbx)
	movl	%r15d, B(%rbp,%rbx)
	movl	%r13d, %r13d
	movq	%r13, IM(%rbp,%rbx)
	andb	$~F_LIVE, FL(%rbp,%r12)
	jmp	1b
9:	OUT

/* eax is read at the place oposn */
ouse:
	leaq	oV(%rip), %r9
	addq	%rax, %r9
	cmpb	$O_FCONST, (%r9)
	jbe	9f
	movl	oposn(%rip), %edx
	leaq	oLs(%rip), %r8
	movl	olsn(%rip), %ecx
	movl	$1, %eax
	movl	%edx, %r10d
1:	decl	%ecx
	js	3f
	cmpl	%edx, 8(%r8)
	ja	2f
	cmpl	%edx, 12(%r8)
	jb	2f
	cmpl	$32768, %eax
	jae	11f
	shll	$3, %eax
11:	movl	PS(%r9), %r11d
	cmpl	8(%r8), %r11d
	jae	2f
	cmpl	12(%r8), %r10d
	cmovb	12(%r8), %r10d
2:	addq	$16, %r8
	jmp	1b
3:	addl	%eax, US(%r9)
	cmpl	EN(%r9), %r10d
	jbe	9f
	movl	%r10d, EN(%r9)
9:	ret

/* the step at r8 wishes to be where edx is, if it has no other wish (its LO is free now) */
owish:	cmpl	$0, LO(%r8)
	jne	1f
	movl	%edx, LO(%r8)
1:	ret

oplaces:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
	movl	$2, %r12d
	movl	$0, ocpn(%rip)
1:	movl	%ebx, %r13d
2:	movl	NX(%rbp,%r13), %ebx
	testl	%ebx, %ebx
	je	4f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PRE, %ecx
	je	3f
	cmpl	$O_SEL, %ecx
	je	211f
	cmpl	$O_ELEM, %ecx
	je	211f
	cmpl	$O_AND, %ecx
	je	211f
	cmpl	$O_BR, %ecx
	jae	21f
211:	testb	$F_LIVE, FL(%rbp,%rbx)
	je	3f
21:	movl	%r12d, PS(%rbp,%rbx)
	movl	$0, EN(%rbp,%rbx)
	movl	$0, US(%rbp,%rbx)
	movq	$0, LO(%rbp,%rbx)
	cmpl	$O_CALL, %ecx
	je	22f
	cmpl	$O_SUM, %ecx
	je	22f
	cmpl	$O_MATH, %ecx
	jne	23f
	leaq	ma_sqrt(%rip), %rax
	cmpq	%rax, IM(%rbp,%rbx)
	je	23f
22:	movslq	ocpn(%rip), %rax
	cmpl	$4090, %eax
	jae	ono
	leaq	oCp(%rip), %rdx
	movl	%r12d, (%rdx,%rax,4)
	incl	ocpn(%rip)
23:	addl	$2, %r12d
	jmp	1b
3:	movl	NX(%rbp,%rbx), %eax		/* nobody needs it */
	movl	%eax, NX(%rbp,%r13)
	jmp	2b
4:	leaq	oLs(%rip), %rcx
	movl	olsn(%rip), %edx
5:	decl	%edx
	js	6f
	movl	(%rcx), %eax
	movl	PS(%rbp,%rax), %eax
	movl	%eax, 8(%rcx)
	movl	4(%rcx), %eax
	movl	PS(%rbp,%rax), %eax
	movl	%eax, 12(%rcx)
	addq	$16, %rcx
	jmp	5b
6:	movl	obgn(%rip), %ebx		/* what is asked before the loop: after all of its variables are there */
61:	decl	%ebx
	js	63f
	leaq	obg(%rip), %r12
	movl	olsn(%rip), %ecx
	leaq	oLs(%rip), %rax			/* before the first loop of all */
	movl	$0x7fffffff, %edx
62:	decl	%ecx
	js	621f
	cmpl	8(%rax), %edx
	cmova	8(%rax), %edx
	addq	$16, %rax
	jmp	62b
621:	decl	%edx
	movl	%edx, oposn(%rip)
	movl	(%r12,%rbx,8), %eax
	call	ouse
	movl	4(%r12,%rbx,8), %eax
	call	ouse
	jmp	61b
63:	movl	$64, %ebx
7:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movl	PS(%rbp,%rbx), %eax
	movl	%eax, oposn(%rip)
	movl	%ebx, %edi
	leaq	ouse(%rip), %rsi
	call	oeach
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_JMP, %ecx
	je	8f
	cmpl	$O_BR, %ecx
	je	8f
	cmpl	$O_CALL, %ecx
	je	75f
	cmpl	$O_PARAM, %ecx
	je	76f
	cmpl	$O_SEL, %ecx
	je	701f
	cmpl	$O_MORE, %ecx
	je	701f
	cmpl	$O_AND, %ecx
	je	701f
	cmpl	$O_ADD, %ecx
	jb	7b
	cmpl	$O_FMA, %ecx
	ja	7b
701:
	movl	A(%rbp,%rbx), %edx		/* where its first one was */
	leaq	(%rbp,%rbx), %r8
	call	owish
	movl	B(%rbp,%rbx), %edx
	leaq	4(%rbp,%rbx), %r8
	call	owish
	jmp	7b
75:	xorl	%r12d, %r12d			/* arguments: where they have to be */
751:	cmpl	B(%rbp,%rbx), %r12d
	jge	7b
	movl	A(%rbp,%rbx), %eax
	addl	%r12d, %eax
	leaq	oA(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	leaq	oargs(%rip), %rcx
	movzbl	(%rcx,%r12), %edx
	incl	%r12d
	cmpl	$3, %edx
	jb	751b
	cmpb	$0, TY(%rbp,%rax)
	jne	751b
	cmpb	$O_CONST, (%rbp,%rax)
	je	751b
	orl	$0x40000000, %edx
	leaq	(%rbp,%rax), %r8
	call	owish
	jmp	751b
76:	cmpl	$0, oreg(%rip)
	jne	7b
	movq	IM(%rbp,%rbx), %rax
	leaq	oargs(%rip), %rcx
	movzbl	(%rcx,%rax), %edx
	cmpl	$3, %edx
	jb	7b
	cmpb	$0, TY(%rbp,%rbx)
	jne	7b
	orl	$0x40000000, %edx
	movl	%edx, LO(%rbp,%rbx)
	jmp	7b
8:	movl	MV(%rbp,%rbx), %r12d
	leaq	oM(%rip), %r14
81:	testl	%r12d, %r12d
	je	7b
	movl	(%r14,%r12), %r13d
	testb	$F_LIVE, FL(%rbp,%r13)
	je	82f
	movl	4(%r14,%r12), %eax
	movl	%eax, %r15d
	call	ouse
	cmpb	$O_FCONST, (%rbp,%r15)
	jbe	82f
	leaq	(%rbp,%r15), %r8
	movl	%r13d, %edx
	call	owish
	leaq	(%rbp,%r13), %r8
	movl	%r15d, %edx
	call	owish
82:	movl	8(%r14,%r12), %r12d
	jmp	81b
9:	OUT
	.section .rodata
oargs:	.byte	7, 6, 2, 1, 8, 9
/* the order in which registers are taken: those that a call may use first */
oorder:	.byte	6, 7, 8, 9, 10, 11, 3, 14, 15, 12, 5
	.set	OCALLER, 0x0fc0			/* rsi rdi r8..r11 */
	.set	OCALLEE, 0xd028			/* rbx rbp r12 r14 r15 */
	.text

/* a register for each value while it is needed, or a place in the frame */
oalloc:
	IN	40				/* 0 registers in use (whole numbers, Floats) */
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
	movl	$0, opn(%rip)			/* those that are alive are in oWk */
	movl	$0, onsp(%rip)
	movl	$0, ousd(%rip)
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_SEL, %ecx
	je	11f
	cmpl	$O_ELEM, %ecx
	je	11f
	cmpl	$O_SUM, %ecx
	je	11f
	cmpl	$O_MORE, %ecx
	je	11f
	cmpl	$O_AND, %ecx
	je	11f
	cmpl	$O_CALL, %ecx
	ja	1b
11:	cmpl	$0, EN(%rbp,%rbx)
	je	1b
	movl	PS(%rbp,%rbx), %r12d
	movl	EN(%rbp,%rbx), %r13d
	movl	$0, (%rsp)
	movl	$0, 4(%rsp)
	xorl	%ecx, %ecx			/* who ended leaves */
	xorl	%edx, %edx
	leaq	oWk(%rip), %rsi
2:	cmpl	opn(%rip), %ecx
	jge	3f
	movl	(%rsi,%rcx,4), %eax
	incl	%ecx
	cmpl	%r12d, EN(%rbp,%rax)
	jbe	2b
	movl	%eax, (%rsi,%rdx,4)
	incl	%edx
	movl	RG(%rbp,%rax), %eax
	btsq	%rax, (%rsp)
	jmp	2b
3:	movl	%edx, opn(%rip)
	leaq	oCp(%rip), %rcx			/* is there a call while it is needed? */
	movl	ocpn(%rip), %edx
	xorl	%r14d, %r14d
4:	decl	%edx
	js	5f
	movl	(%rcx,%rdx,4), %eax
	cmpl	%r12d, %eax
	jbe	4b
	cmpl	%r13d, %eax
	jae	4b
	incl	%r14d
5:	movl	$OCALLER|OCALLEE, %r15d		/* where may it be */
	testl	%r14d, %r14d
	je	51f
	movl	$OCALLEE, %r15d
51:	cmpb	$0, TY(%rbp,%rbx)
	je	52f
	movl	$0xfffc0000, %r15d
	testl	%r14d, %r14d
	je	52f
	xorl	%r15d, %r15d
52:	movl	(%rsp), %ecx
	notl	%ecx
	andl	%r15d, %ecx
	je	7f
	movl	LO(%rbp,%rbx), %eax		/* what it wishes */
	call	8f
	jc	6f
	movl	LO+4(%rbp,%rbx), %eax
	call	8f
	jc	6f
	bsfl	%ecx, %eax
	cmpb	$0, TY(%rbp,%rbx)
	jne	6f
	leaq	oorder(%rip), %rdx
53:	movzbl	(%rdx), %eax
	incq	%rdx
	btl	%eax, %ecx
	jnc	53b
6:	movl	%eax, RG(%rbp,%rbx)
	btsl	%eax, ousd(%rip)
	movslq	opn(%rip), %rcx
	incl	opn(%rip)
	leaq	oWk(%rip), %rdx
	movl	%ebx, (%rdx,%rcx,4)
	jmp	1b
7:	testl	%r15d, %r15d			/* no register: who is used least goes to the frame */
	je	75f
	xorl	%ecx, %ecx
	movl	$-1, %r8d
	movl	US(%rbp,%rbx), %r10d
	leaq	oWk(%rip), %rsi
71:	cmpl	opn(%rip), %ecx
	jge	73f
	movl	(%rsi,%rcx,4), %eax
	movl	RG(%rbp,%rax), %edx
	btl	%edx, %r15d
	jnc	72f
	cmpl	%r10d, US(%rbp,%rax)
	jae	72f
	movl	US(%rbp,%rax), %r10d
	movl	%ecx, %r8d
72:	incl	%ecx
	jmp	71b
73:	testl	%r8d, %r8d
	js	75f
	movl	(%rsi,%r8,4), %eax
	movl	%ebx, (%rsi,%r8,4)
	movl	RG(%rbp,%rax), %edx
	movl	%edx, RG(%rbp,%rbx)
	call	76f
	jmp	1b
75:	movl	%ebx, %eax
	call	76f
	jmp	1b
76:	movl	onsp(%rip), %edx
	incl	onsp(%rip)
	leal	64(,%rdx,8), %edx
	movl	%edx, RG(%rbp,%rax)
	ret
8:	testl	%eax, %eax			/* eax a wish, ecx what is free > eax the register, CF it can be */
	je	82f
	btrl	$30, %eax
	jc	81f
	movl	RG(%rbp,%rax), %eax
	cmpl	$32, %eax
	jae	82f
81:	btl	%eax, %ecx
	ret
82:	clc
	ret
9:	OUT	40

/* ---- machine code --------------------------------------------------------------------------------------------------------------------------- */

	.set	W, 0x10000
	.set	OF, 0x20000
	.set	BYTE, 0x40000
	.set	F2, 0xf2000000
	.set	P66, 0x66000000
	.set	RAX, 0
	.set	RCX, 1
	.set	RDX, 2
	.set	X0, 16
	.set	X1, 17

/* edi opcode and flags, esi register, edx place */
oenc:
	movq	jp(%rip), %r11
	movl	%edi, %eax
	shrl	$24, %eax
	je	1f
	movb	%al, (%r11)
	incq	%r11
1:	movl	%edi, %eax			/* REX: W R B */
	shrl	$13, %eax
	andl	$8, %eax
	movl	%esi, %ecx
	shrl	$1, %ecx
	andl	$4, %ecx
	orl	%ecx, %eax
	cmpl	$32, %edx
	jae	2f
	movl	%edx, %ecx
	shrl	$3, %ecx
	andl	$1, %ecx
	orl	%ecx, %eax
2:	testl	%eax, %eax
	jne	3f
	testl	$BYTE, %edi
	je	4f
3:	orl	$0x40, %eax
	movb	%al, (%r11)
	incq	%r11
4:	testl	$OF, %edi
	je	5f
	movb	$0x0f, (%r11)
	incq	%r11
5:	movb	%dil, (%r11)
	andl	$7, %esi
	shll	$3, %esi
	cmpl	$32, %edx
	jae	6f
	andl	$7, %edx
	leal	0xc0(%rsi,%rdx), %eax
	movb	%al, 1(%r11)
	addq	$2, %r11
	movq	%r11, jp(%rip)
	ret
6:	cmpl	$OADDR, %edx
	jae	7f
	movl	obias(%rip), %eax
	leal	-64(%rdx,%rax,8), %edx
	cmpl	$128, %edx
	jae	61f
	orl	$0x44, %esi
	movb	%sil, 1(%r11)
	movb	$0x24, 2(%r11)
	movb	%dl, 3(%r11)
	addq	$4, %r11
	movq	%r11, jp(%rip)
	ret
61:
	orl	$0x84, %esi
	movb	%sil, 1(%r11)
	movb	$0x24, 2(%r11)
	jmp	8f
7:	leal	-OADDR(%rdx), %ecx		/* our own memory is given with OADDR more */
	cmpl	$0x5f000000, %edx
	cmovb	%ecx, %edx
	orl	$4, %esi
	movb	%sil, 1(%r11)
	movb	$0x25, 2(%r11)
8:	movl	%edx, 3(%r11)
	addq	$7, %r11
	movq	%r11, jp(%rip)
	ret
	.macro	ENC o, r, p
	movl	\p, %edx
	movl	\r, %esi
	movl	$(\o), %edi
	call	oenc
	.endm

/* the same with an address: ecx base, edx index (-1 none), r8d what is added */
omem:
	movq	jp(%rip), %r11
	movl	%edi, %eax
	shrl	$24, %eax
	je	1f
	movb	%al, (%r11)
	incq	%r11
1:	movl	%edi, %eax
	shrl	$13, %eax
	andl	$8, %eax
	movl	%esi, %r9d
	shrl	$1, %r9d
	andl	$4, %r9d
	orl	%r9d, %eax
	movl	%ecx, %r9d
	shrl	$3, %r9d
	andl	$1, %r9d
	orl	%r9d, %eax
	testl	%edx, %edx
	js	2f
	movl	%edx, %r9d
	shrl	$2, %r9d
	andl	$2, %r9d
	orl	%r9d, %eax
2:	testl	%eax, %eax
	jne	3f
	testl	$BYTE, %edi
	je	4f
3:	orl	$0x40, %eax
	movb	%al, (%r11)
	incq	%r11
4:	testl	$OF, %edi
	je	5f
	movb	$0x0f, (%r11)
	incq	%r11
5:	movb	%dil, (%r11)
	incq	%r11
	andl	$7, %esi
	shll	$3, %esi
	movslq	%r8d, %rax			/* how many bytes for r8 */
	movsbq	%r8b, %r9
	movl	$0x80, %r10d
	cmpq	%rax, %r9
	jne	6f
	movl	$0x40, %r10d
6:	orl	%r10d, %esi
	andl	$7, %ecx
	testl	%edx, %edx
	jns	7f
	cmpl	$4, %ecx
	je	61f
	orl	%ecx, %esi
	movb	%sil, (%r11)
	incq	%r11
	jmp	8f
61:	movl	$4, %edx			/* rsp r12: no index */
7:	orl	$4, %esi
	movb	%sil, (%r11)
	andl	$7, %edx
	leal	(%rcx,%rdx,8), %eax
	movb	%al, 1(%r11)
	addq	$2, %r11
8:	movl	%r8d, (%r11)
	leaq	1(%r11), %rax
	addq	$4, %r11
	cmpl	$0x40, %r10d
	cmove	%rax, %r11
	movq	%r11, jp(%rip)
	ret

/* is eax a constant that goes in an instruction? CF yes, rcx it */
oimm:	leaq	oV(%rip), %r9
	cmpb	$O_CONST, (%r9,%rax)
	jne	1f
	movq	IM(%r9,%rax), %rcx
	movslq	%ecx, %r8
	cmpq	%rcx, %r8
	jne	1f
	stc
	ret
1:	clc
	ret

/* rcx goes to the register edi */
onum:	movq	jp(%rip), %r11
	movl	%edi, %eax
	shrl	$3, %eax
	andl	$7, %edi
	testq	%rcx, %rcx
	jne	2f
	testl	%eax, %eax
	je	1f
	movb	$0x45, (%r11)
	incq	%r11
1:	movb	$0x31, (%r11)
	leal	0xc0(%rdi,%rdi,8), %eax
	movb	%al, 1(%r11)
	addq	$2, jp(%rip)
	addq	$2, %r11
	movq	%r11, jp(%rip)
	ret
2:	movl	%ecx, %edx
	cmpq	%rcx, %rdx
	jne	4f
	testl	%eax, %eax
	je	3f
	movb	$0x41, (%r11)
	incq	%r11
3:	leal	0xb8(%rdi), %eax
	movb	%al, (%r11)
	movl	%ecx, 1(%r11)
	addq	$5, %r11
	movq	%r11, jp(%rip)
	ret
4:	orl	$0x48, %eax
	movb	%al, (%r11)
	movslq	%ecx, %rdx
	cmpq	%rcx, %rdx
	jne	5f
	movb	$0xc7, 1(%r11)
	leal	0xc0(%rdi), %eax
	movb	%al, 2(%r11)
	movl	%ecx, 3(%r11)
	addq	$7, %r11
	movq	%r11, jp(%rip)
	ret
5:	leal	0xb8(%rdi), %eax
	movb	%al, 1(%r11)
	movq	%rcx, 2(%r11)
	addq	$10, %r11
	movq	%r11, jp(%rip)
	ret

/* esi goes to the place edi: a place, or a value that is a constant with 2^31 more */
omov:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %ebx
	movl	%esi, %r12d
	btrl	$31, %r12d
	jc	5f
	cmpl	%ebx, %r12d
	je	9f
1:	cmpl	$16, %ebx
	jb	2f
	cmpl	$32, %ebx
	jb	3f
	cmpl	$16, %r12d			/* to memory */
	jb	11f
	cmpl	$32, %r12d
	jb	12f
	ENC	0x8b|W, $RAX, %r12d
	xorl	%r12d, %r12d
11:	ENC	0x89|W, %r12d, %ebx
	jmp	9f
12:	ENC	0x11|OF|F2, %r12d, %ebx
	jmp	9f
2:	cmpl	$16, %r12d			/* to a register */
	jb	21f
	cmpl	$32, %r12d
	jae	21f
	ENC	0x7e|OF|W|P66, %r12d, %ebx
	jmp	9f
21:	ENC	0x8b|W, %ebx, %r12d
	jmp	9f
3:	cmpl	$16, %r12d			/* to an xmm */
	jb	31f
	cmpl	$32, %r12d
	jae	32f
	ENC	0x28|OF, %ebx, %r12d
	jmp	9f
31:	ENC	0x6e|OF|W|P66, %ebx, %r12d
	jmp	9f
32:	ENC	0x10|OF|F2, %ebx, %r12d
	jmp	9f
5:	leaq	oV(%rip), %r9			/* a constant */
	movq	IM(%r9,%r12), %rcx
	cmpl	$16, %ebx
	jae	6f
	movl	%ebx, %edi
	call	onum
	jmp	9f
6:	cmpl	$32, %ebx
	jae	7f
	testq	%rcx, %rcx
	jne	61f
	ENC	0x57|OF, %ebx, %ebx
	jmp	9f
61:	movl	RG(%r9,%r12), %r12d
	jmp	32b
7:	movslq	%ecx, %r8
	cmpq	%rcx, %r8
	jne	8f
	pushq	%rcx
	pushq	%rcx
	ENC	0xc7|W, $0, %ebx
	popq	%rax
	popq	%rax
	call	je4
	jmp	9f
8:	xorl	%edi, %edi
	call	onum
	xorl	%r12d, %r12d
	jmp	11b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* the place of the value eax, or that it is a constant > eax */
owhere:	leaq	oV(%rip), %r9
	cmpb	$O_FCONST, (%r9,%rax)
	jbe	1f
	movl	RG(%r9,%rax), %eax
	ret
1:	btsl	$31, %eax
	ret
/* the value eax goes to the register edi */
oload:	pushq	%rdi
	call	owhere
	popq	%rdi
	movl	%eax, %esi
	jmp	omov
/* the value eax as something that an instruction can read: a place, also of a constant > eax */
oread:	leaq	oV(%rip), %r9
	movl	RG(%r9,%rax), %eax
	ret

/* esi goes to the place edi, opn of them in oPd oPs, all at once */
omoves:
	IN
	leaq	oPd(%rip), %rbx
	leaq	oPs(%rip), %r12
1:	xorl	%r13d, %r13d			/* one whose place nobody reads any more */
	xorl	%r15d, %r15d
2:	cmpl	opn(%rip), %r13d
	jge	5f
	movl	(%rbx,%r13,4), %edi
	movl	(%r12,%r13,4), %esi
	cmpl	%edi, %esi
	je	4f
	xorl	%ecx, %ecx
3:	cmpl	opn(%rip), %ecx
	jge	31f
	cmpl	%ecx, %r13d
	je	32f
	cmpl	%edi, (%r12,%rcx,4)
	je	41f
32:	incl	%ecx
	jmp	3b
31:	call	omov
4:	incl	%r15d
	movl	opn(%rip), %ecx			/* done: the last one takes its place */
	decl	%ecx
	movl	%ecx, opn(%rip)
	movl	(%rbx,%rcx,4), %eax
	movl	%eax, (%rbx,%r13,4)
	movl	(%r12,%rcx,4), %eax
	movl	%eax, (%r12,%r13,4)
	jmp	2b
41:	incl	%r13d
	jmp	2b
5:	cmpl	$0, opn(%rip)
	je	9f
	testl	%r15d, %r15d
	jne	1b
	movl	(%rbx), %r14d			/* a ring: what is in the first place waits elsewhere */
	movl	otemp(%rip), %edi
	cmpl	$16, %r14d
	jb	6f
	cmpl	$32, %r14d
	jae	6f
	movl	$X1, %edi
6:	movl	%edi, %r15d
	movl	%r14d, %esi
	call	omov
	xorl	%ecx, %ecx
7:	cmpl	opn(%rip), %ecx
	jge	1b
	cmpl	%r14d, (%r12,%rcx,4)
	jne	8f
	movl	%r15d, (%r12,%rcx,4)
8:	incl	%ecx
	jmp	7b
9:	OUT

/* one more: edi the place, eax the value */
opair:	pushq	%rdi
	call	owhere
	popq	%rdi
opair1:	movslq	opn(%rip), %rcx
	leaq	oPd(%rip), %rdx
	movl	%edi, (%rdx,%rcx,4)
	leaq	oPs(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	incl	opn(%rip)
	ret

/* the moves of the jump edi, in oPd oPs: only those that change something */
opairs:
	movl	$RCX, otemp(%rip)
	pushq	%rbx
	movl	$0, opn(%rip)
	leaq	oV(%rip), %r9
	movl	MV(%r9,%rdi), %ebx
1:	testl	%ebx, %ebx
	je	9f
	leaq	oM(%rip), %r8
	movl	(%r8,%rbx), %edi
	leaq	oV(%rip), %r9
	testb	$F_LIVE, FL(%r9,%rdi)
	je	2f
	movl	RG(%r9,%rdi), %edi
	movl	4(%r8,%rbx), %eax
	call	owhere
	cmpl	%edi, %eax
	je	2f
	call	opair1
	cmpl	$250, opn(%rip)
	jae	ono
2:	leaq	oM(%rip), %r8
	movl	8(%r8,%rbx), %ebx
	jmp	1b
9:	popq	%rbx
	ret

/* does the jump edi move something? > eax */
omoved:	leaq	oV(%rip), %r9
	leaq	oM(%rip), %r8
	movl	MV(%r9,%rdi), %ecx
1:	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	9f
	movl	(%r8,%rcx), %edx
	testb	$F_LIVE, FL(%r9,%rdx)
	je	2f
	movl	RG(%r9,%rdx), %edx
	movl	4(%r8,%rcx), %esi
	movl	$1, %eax
	cmpb	$O_FCONST, (%r9,%rsi)
	jbe	9f
	cmpl	%edx, RG(%r9,%rsi)
	jne	9f
2:	movl	8(%r8,%rcx), %ecx
	jmp	1b
9:	ret

/* the number of the label edi > eax. When only another jump is there, that of where it goes */
olab:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	$8, %r12d
	movl	%edi, %ebx
1:	leaq	oV(%rip), %r9
2:	movl	NX(%r9,%rdi), %edi
	testl	%edi, %edi
	je	4f
	movzbl	(%r9,%rdi), %eax
	cmpl	$O_LABEL, %eax
	je	2b
	cmpl	$O_PHI, %eax
	je	2b
	cmpl	$O_END, %eax
	je	2b
	cmpl	$O_JMP, %eax
	jne	4f
	pushq	%rdi
	pushq	%rdi
	call	omoved
	popq	%rdi
	popq	%rdi
	testl	%eax, %eax
	jne	4f
	leaq	oV(%rip), %r9
	movl	IM(%r9,%rdi), %edi
	movl	%edi, %ebx
	decl	%r12d
	jne	1b
4:	movl	%ebx, %edi
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
olab1:	leaq	oV(%rip), %r9
	movl	RG(%r9,%rdi), %eax
	testl	%eax, %eax
	jns	1f
	pushq	%rdi
	call	jnewl
	popq	%rdi
	leaq	oV(%rip), %r9
	movl	%eax, RG(%r9,%rdi)
1:	ret

/* does the label esi come right after the step edi? > eax */
onext:	leaq	oV(%rip), %r9
1:	movl	NX(%r9,%rdi), %edi
	testl	%edi, %edi
	je	3f
	cmpl	%edi, %esi
	je	2f
	movzbl	(%r9,%rdi), %eax
	cmpl	$O_LABEL, %eax
	je	1b
	cmpl	$O_PHI, %eax
	je	1b
	cmpl	$O_END, %eax
	je	1b
3:	xorl	%eax, %eax
	ret
2:	movl	$1, %eax
	ret

/* a jump, on the condition edi, to an end that says the error esi of the step rbx */
otrap:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movl	%edi, %r12d
	movl	%esi, %r13d
	call	jnewl
	movslq	osn(%rip), %rcx
	cmpl	$4090, %ecx
	jae	ono
	incl	osn(%rip)
	shlq	$4, %rcx
	leaq	oS(%rip), %rdx
	addq	%rcx, %rdx
	movl	%eax, (%rdx)
	movl	LN(%rbx), %ecx
	movl	%ecx, 4(%rdx)
	movl	MV(%rbx), %ecx
	movl	%ecx, 8(%rdx)
	movl	%r13d, 12(%rdx)
	movl	%eax, %esi
	movl	%r12d, %eax
	call	jjump
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	ret

/* the lines where we are: edi a line, esi the function written here that has it > eax how far its line is from r13 */
olines:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oL(%rip), %rcx
	movl	8(%rcx,%rsi), %r14d
	addl	obase(%rip), %r14d
	shll	$2, %r14d
	movl	%r14d, %r13d
1:	testl	%r12d, %r12d
	jne	2f
	cmpl	$0, oreg(%rip)
	jne	3f
2:	orl	$0x80000000, %ebx
3:	EM	0x41,0xc7,0x45
	movq	jp(%rip), %r11			/* no more than 60: 12 levels */
	movb	%r13b, (%r11)
	incq	jp(%rip)
	movl	%ebx, %eax
	call	je4
	testl	%r12d, %r12d
	je	4f
	leaq	oL(%rip), %rcx
	movl	4(%rcx,%r12), %ebx
	movl	(%rcx,%r12), %r12d
	subl	$4, %r13d
	jmp	1b
4:	movl	%r14d, %eax
	OUT
/* the same with only one store, whatever how deep: a mark, and the lines are kept with the code (osites) */
oline1:
	testl	%esi, %esi
	je	olines
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movslq	osin(%rip), %rcx
	cmpl	$2047, %ecx
	jae	ono
	incl	osin(%rip)
	leaq	(%rcx,%rcx,2), %rcx
	leaq	oSi(%rip), %rbx
	leaq	(%rbx,%rcx,4), %rbx
	movl	%edi, 4(%rbx)
	movl	%esi, 8(%rbx)
	leaq	oL(%rip), %rcx
	movl	8(%rcx,%rsi), %r12d
	addl	obase(%rip), %r12d
	shll	$2, %r12d
	EM	0x41,0xc7,0x45
	movq	jp(%rip), %r11
	movb	%r12b, (%r11)
	incq	%r11
	movl	%r11d, (%rbx)
	addq	$4, %r11
	movq	%r11, jp(%rip)
	movl	%r12d, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* the lines of those marks: how many above, and each, the outermost first */
osites:
	IN
	xorl	%ebx, %ebx
	leaq	oL(%rip), %rbp
	leaq	oSi(%rip), %r12
	xorl	%r15d, %r15d
1:	cmpl	osin(%rip), %ebx
	jge	9f
	testl	%ebx, %ebx
	je	2f
	movl	4(%r12), %eax			/* the same as before it */
	cmpl	%eax, 4-12(%r12)
	jne	2f
	movl	8(%r12), %eax
	cmpl	%eax, 8-12(%r12)
	je	5f
2:	movq	jp(%rip), %r15
	movl	8(%r12), %eax
	movl	8(%rbp,%rax), %r13d
	leal	8(,%r13,4), %ecx
	addq	%rcx, jp(%rip)
	movl	%r13d, (%r15)
	leaq	4(%r15,%r13,4), %rdi		/* from the last one up */
	movl	4(%r12), %edx
3:	testl	%eax, %eax
	jne	31f
	cmpl	$0, oreg(%rip)
	jne	4f
31:	orl	$0x80000000, %edx
4:	movl	%edx, (%rdi)
	subq	$4, %rdi
	testl	%eax, %eax
	je	5f
	movl	4(%rbp,%rax), %edx
	movl	(%rbp,%rax), %eax
	jmp	3b
5:	movl	%r15d, %eax
	subl	jb(%rip), %eax
	orl	$0xfe000000, %eax
	movl	(%r12), %ecx
	movl	%eax, (%rcx)
	addq	$12, %r12
	incl	%ebx
	jmp	1b
9:	OUT
/* eax more for r13 */
oline13:
	testl	%eax, %eax
	je	1f
	pushq	%rax
	EM	0x4d,0x8d,0x6d
	popq	%rax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	ret
1:	ret

/* the shift edi (4 left, 5 right, 7 with sign) of the register esi, by edx */
oshift:	pushq	%rdx
	movl	%edi, %eax
	movl	%esi, %edx
	movl	%eax, %esi
	movl	$0xc1|W, %edi
	call	oenc
	popq	%rdx
	movq	jp(%rip), %r11
	movb	%dl, (%r11)
	incq	jp(%rip)
	ret

/* op register/place, number: edi which (0 add, 7 cmp...), edx place, rcx the number */
oimmop:	pushq	%rcx
	movl	%edi, %esi
	movslq	%ecx, %rax
	movsbq	%cl, %rcx
	cmpq	%rax, %rcx
	jne	1f
	movl	$0x83|W, %edi
	call	oenc
	popq	%rcx
	movq	jp(%rip), %r11
	movb	%cl, (%r11)
	incq	jp(%rip)
	ret
1:	movl	$0x81|W, %edi
	call	oenc
	popq	%rax
	jmp	je4

/* the comparison of the step rbx */
ocmp:
	subq	$8, %rsp
	testb	$F_FLO, FL(%rbx)
	jne	5f
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	movl	B(%rbx), %eax
	call	oimm
	jc	3f
	cmpl	$16, %r12d			/* the first has to be in a register */
	jb	1f
	xorl	%edi, %edi
	movl	%r12d, %esi
	call	omov
	xorl	%r12d, %r12d
1:	movl	B(%rbx), %eax
	call	oread
	ENC	0x3b|W, %r12d, %eax
	jmp	9f
3:	testl	%r12d, %r12d
	jns	31f
	xorl	%edi, %edi
	movl	%r12d, %esi
	pushq	%rcx
	pushq	%rcx
	call	omov
	popq	%rcx
	popq	%rcx
	xorl	%r12d, %r12d
31:	testq	%rcx, %rcx
	jne	4f
	cmpl	$16, %r12d
	jae	4f
	ENC	0x85|W, %r12d, %r12d
	jmp	9f
4:	movl	$7, %edi
	movl	%r12d, %edx
	call	oimmop
	jmp	9f
5:	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$32, %eax
	jb	6f
	movl	$X0, %edi
	movl	%eax, %esi
	call	omov
	movl	$X0, %r12d
6:	movl	B(%rbx), %eax
	call	oread
	ENC	0x2e|OF|P66, %r12d, %eax
9:	addq	$8, %rsp
	ret

/* the address of a LOAD or STORE: > ecx base, edx index, r8d what is added */
oaddr:
	subq	$24, %rsp
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, 16(%rsp)
	cmpl	$16, %eax
	jb	1f
	movl	%eax, %esi
	xorl	%edi, %edi
	movl	%edi, 16(%rsp)
	call	omov
1:	testb	$F_TRAP, FL(%rbx)
	je	2f
	movl	16(%rsp), %r8d
	ENC	0x85|W, %r8d, %r8d
	movl	$4, %edi
	movl	$2, %esi
	call	otrap
2:	movl	B(%rbx), %eax
	call	oimm
	jnc	3f
	movl	%ecx, %r8d
	movl	$-1, %edx
	jmp	9f
3:	movl	B(%rbx), %eax
	call	owhere
	movl	%eax, 12(%rsp)
	cmpl	$16, %eax
	jb	4f
	movl	%eax, %esi
	movl	$RDX, %edi
	movl	%edi, 12(%rsp)
	call	omov
4:	movl	12(%rsp), %edx
	xorl	%r8d, %r8d
9:	movl	16(%rsp), %ecx
	addq	$24, %rsp
	ret

/* last touches: x*2.0 is x+x, that is sooner there; and a jump that only goes to a jump, with nothing to move, is not in the way */
olast:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
11:	testl	%ebx, %ebx
	je	9f
	cmpb	$O_BR, (%rbp,%rbx)
	je	3f
	cmpb	$O_FMUL, (%rbp,%rbx)
	jne	1b
	movl	A(%rbp,%rbx), %eax
	movl	B(%rbp,%rbx), %ecx
	cmpb	$O_FCONST, (%rbp,%rax)
	jne	2f
	xchgl	%eax, %ecx
2:	cmpb	$O_FCONST, (%rbp,%rcx)
	jne	1b
	cmpb	$O_FCONST, (%rbp,%rax)
	je	1b
	movq	IM(%rbp,%rcx), %rdx
	btrq	$62, %rdx
	jnc	1b
	testq	%rdx, %rdx
	jne	1b
	movb	$O_FADD, (%rbp,%rbx)
	movl	%eax, A(%rbp,%rbx)
	movl	%eax, B(%rbp,%rbx)
	jmp	1b
3:	movl	NX(%rbp,%rbx), %r12d		/* br L; jmp X; L: jmp Y; X: */
	cmpb	$O_JMP, (%rbp,%r12)
	jne	1b
	movl	NX(%rbp,%r12), %r13d
	cmpl	%r13d, IM(%rbp,%rbx)
	jne	1b
	cmpb	$O_LABEL, (%rbp,%r13)
	jne	1b
	cmpb	$0, CC(%rbp,%r13)
	jne	1b
	movl	NX(%rbp,%r13), %r14d
	cmpb	$O_JMP, (%rbp,%r14)
	jne	1b
	movl	NX(%rbp,%r14), %eax
	cmpl	%eax, IM(%rbp,%r12)
	jne	1b
	movl	%r14d, %edi
	call	omoved
	testl	%eax, %eax
	jne	1b
	xorl	%ecx, %ecx			/* nobody else goes there */
	movl	$64, %eax
4:	movl	NX(%rbp,%rax), %eax
	testl	%eax, %eax
	je	5f
	movzbl	(%rbp,%rax), %edx
	subl	$O_BR, %edx
	cmpl	$1, %edx
	ja	4b
	cmpl	%r13d, IM(%rbp,%rax)
	jne	4b
	incl	%ecx
	jmp	4b
5:	cmpl	$1, %ecx
	jne	1b
	movq	IM(%rbp,%r14), %rax
	movq	%rax, IM(%rbp,%rbx)
	movl	NX(%rbp,%r14), %eax
	movl	%eax, NX(%rbp,%r12)
	jmp	1b
9:	OUT

/* the code of the list */
ocode:
	IN	24
	call	olast
	leaq	oV(%rip), %rbx
	movl	$64, %eax
.Loe_next:					/* eax the last one that was made */
	leaq	oV(%rip), %r9
	movl	NX(%r9,%rax), %ebp
	testl	%ebp, %ebp
	je	.Loe_out
	leaq	(%r9,%rbp), %rbx
	movq	jp(%rip), %rax			/* 1 MB is left */
	subq	jb(%rip), %rax
	cmpq	$33554432-1048576, %rax
	ja	ono
	movl	RG(%rbx), %r14d			/* where its value goes; when it is no register, by rax or xmm0 */
	cmpl	$32, %r14d
	jb	1f
	movzbl	TY(%rbx), %r14d
	shll	$4, %r14d
1:	movzbl	(%rbx), %eax
	leaq	oe_t(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
oe_t:	.long	.Loe_n-oe_t, .Loe_n-oe_t, .Loe_n-oe_t, .Loe_n-oe_t, .Loe_n-oe_t		/* 0 const fconst param phi */
	.long	.Loe_add-oe_t, .Loe_sub-oe_t, .Loe_mul-oe_t, .Loe_div-oe_t
	.long	.Loe_f-oe_t, .Loe_f-oe_t, .Loe_f-oe_t, .Loe_f-oe_t, .Loe_itof-oe_t
	.long	.Loe_divc-oe_t, .Loe_set-oe_t, .Loe_fma-oe_t, .Loe_load-oe_t, .Loe_store-oe_t
	.long	.Loe_math-oe_t, .Loe_call-oe_t, .Loe_br-oe_t, .Loe_jmp-oe_t, .Loe_label-oe_t
	.long	.Loe_ret-oe_t, .Loe_outs-oe_t, .Loe_n-oe_t, .Loe_n-oe_t, .Loe_and-oe_t, .Loe_tail-oe_t, .Loe_sel-oe_t, .Loe_next1-oe_t, .Loe_elem-oe_t, .Loe_bound-oe_t, .Loe_push-oe_t, .Loe_sum-oe_t, .Loe_more-oe_t
	.text
.Loe_out:
	OUT	24
.Loe_put:					/* its value is in r14: to its place, when that is of the frame */
	movl	RG(%rbx), %edi
	cmpl	$-1, %edi
	je	.Loe_n
	movl	%r14d, %esi
	call	omov
.Loe_n:	movl	%ebp, %eax
	jmp	.Loe_next

/* two whole numbers. r12 r13 the values, r14 where */
.Loe_add:
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	testb	$F_TRAP, FL(%rbx)
	jne	.Loe_two
	movl	%r12d, %eax
	call	owhere
	movl	%eax, %r15d
	cmpl	$16, %eax
	jae	.Loe_two
	movl	%r13d, %eax
	call	oimm
	jnc	1f
	cmpl	%r15d, %r14d
	je	.Loe_two
	movl	%ecx, %r8d			/* lea */
	movl	$-1, %edx
	jmp	2f
1:	movl	%r13d, %eax
	call	owhere
	cmpl	$16, %eax
	jae	.Loe_two
	cmpl	%r15d, %r14d
	je	.Loe_two
	cmpl	%eax, %r14d
	je	.Loe_two
	movl	%eax, %edx
	xorl	%r8d, %r8d
2:	movl	%r15d, %ecx
	movl	%r14d, %esi
	movl	$0x8d|W, %edi
	call	omem
	jmp	.Loe_put
.Loe_sub:
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
.Loe_two:
	/* when the second one is where the answer goes: the other way round, or by rax */
	movl	%r13d, %eax
	call	owhere
	cmpl	%r14d, %eax
	jne	2f
	movl	%r12d, %eax
	call	owhere
	cmpl	%r14d, %eax
	je	2f
	cmpb	$O_SUB, (%rbx)
	je	1f
	xchgl	%r12d, %r13d
	jmp	2f
1:	xorl	%r14d, %r14d
2:	movl	%r14d, %edi
	movl	%r12d, %eax
	call	oload
	movl	%r13d, %eax
	call	oimm
	jnc	3f
	cmpb	$O_MUL, (%rbx)
	je	3f
	xorl	%edi, %edi
	cmpb	$O_SUB, (%rbx)
	jne	21f
	movl	$5, %edi
21:	cmpb	$O_AND, (%rbx)
	jne	22f
	movl	$4, %edi
22:	movl	%r14d, %edx
	call	oimmop
	jmp	5f
3:	movl	%r13d, %eax
	call	oimm
	jnc	32f
	pushq	%rcx				/* imul by a number */
	pushq	%rcx
	ENC	0x69|W, %r14d, %r14d
	popq	%rax
	popq	%rax
	call	je4
	jmp	5f
32:	movl	%r13d, %eax
	call	oread
	movl	%eax, %edx
	movl	%r14d, %esi
	movzbl	(%rbx), %ecx
	movl	$0x23|W, %edi
	cmpl	$O_AND, %ecx
	je	33f
	leaq	oops-4*O_ADD(%rip), %rdi
	movl	(%rdi,%rcx,4), %edi
33:	call	oenc
5:	testb	$F_TRAP, FL(%rbx)
	je	.Loe_put
	xorl	%edi, %edi
	xorl	%esi, %esi
	call	otrap
	jmp	.Loe_put
	.section .rodata
	.balign	4
oops:	.long	0x03|W, 0x2b|W, 0xaf|W|OF
	.text
.Loe_mul:
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	movl	%r13d, %eax
	call	oimm
	jnc	.Loe_two
	movq	%rcx, %r15
	movl	%r12d, %eax
	call	owhere
	testl	%eax, %eax
	js	.Loe_two
	movl	%eax, %r12d
	testb	$F_TRAP, FL(%rbx)
	jne	6f
	leaq	-1(%r15), %rax
	testq	%r15, %rax
	jne	3f
	testq	%r15, %r15
	jle	3f
	movl	%r14d, %edi
	movl	%r12d, %esi
	call	omov
	bsfq	%r15, %rdx
	movl	%r14d, %esi
	movl	$4, %edi
	call	oshift
	jmp	.Loe_put
3:	cmpl	$16, %r12d			/* 3 5 9: lea */
	jae	6f
	movl	$0x40, %eax
	cmpq	$3, %r15
	je	4f
	movl	$0x80, %eax
	cmpq	$5, %r15
	je	4f
	movl	$0xc0, %eax
	cmpq	$9, %r15
	jne	6f
4:	pushq	%rax
	pushq	%rax
	movl	%r12d, %ecx
	movl	%r12d, %edx
	xorl	%r8d, %r8d
	movl	%r14d, %esi
	movl	$0x8d|W, %edi
	call	omem
	popq	%rax
	popq	%rax
	movq	jp(%rip), %r11
	orb	%al, -2(%r11)			/* the scale is in the byte before the last */
	jmp	.Loe_put
6:	ENC	0x69|W, %r14d, %r12d
	movl	%r15d, %eax
	call	je4
	jmp	5b

/* by a constant */
.Loe_divc:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	movzbl	CC(%rbx), %r13d
	cmpl	$1, %r13d
	je	1f
	cmpl	$4, %r13d
	je	4f
	cmpl	$5, %r13d
	je	5f
	xorl	%edi, %edi			/* the high half of x * number */
	movq	IM(%rbx), %rcx
	call	onum
	ENC	0xf7|W, $5, %r12d
	cmpq	$0, IM(%rbx)
	jns	11f
	ENC	0x03|W, $RDX, %r12d
11:	movl	MV(%rbx), %edx
	testl	%edx, %edx
	je	12f
	movl	$RDX, %esi
	movl	$7, %edi
	call	oshift
12:	testl	%r13d, %r13d
	jne	13f
	xorl	%edi, %edi			/* and 1 more when x is below 0 */
	movl	%r12d, %esi
	call	omov
	EM	0x48,0xc1,0xe8,63,0x48,0x01,0xc2
13:	movl	%r14d, %edi
	movl	$RDX, %esi
	call	omov
	jmp	.Loe_put
1:	ENC	0x69|W, %r14d, %r12d
	movl	IM(%rbx), %eax
	call	je4
	movl	IM+4(%rbx), %edx
	movl	%r14d, %esi
	movl	$5, %edi
	call	oshift
	jmp	.Loe_put
4:	movl	%r14d, %edi
	movl	%r12d, %esi
	call	omov
	call	9f
	movl	%r14d, %esi
	movl	$5, %edi
	call	oshift
	jmp	.Loe_put
5:	xorl	%edi, %edi
	movl	%r12d, %esi
	call	omov
	EM	0x48,0x99			/* cqo; shr rdx,64-k; add rax,rdx; sar rax,k */
	call	9f
	negl	%edx
	addl	$64, %edx
	movl	$RDX, %esi
	movl	$5, %edi
	call	oshift
	EM	0x48,0x01,0xd0
	call	9f
	xorl	%esi, %esi
	movl	$7, %edi
	call	oshift
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	.Loe_put
9:	movl	B(%rbx), %eax			/* edx: 2^edx is the divisor */
	leaq	oV(%rip), %r9
	bsfq	IM(%r9,%rax), %rdx
	ret
.Loe_div:
	movl	$RCX, %edi
	movl	B(%rbx), %eax
	call	oload
	xorl	%edi, %edi
	movl	A(%rbx), %eax
	call	oload
	testb	$F_TRAP, FL(%rbx)
	je	1f
	EM	0x48,0x85,0xc9
	movl	$4, %edi
	movl	$1, %esi
	call	otrap
	testb	$F_NEG1, FL(%rbx)
	je	1f
	EM	0x48,0x83,0xf9,0xff,0x75,11,0x48,0xf7,0xd8
	xorl	%edi, %edi
	xorl	%esi, %esi
	call	otrap
	EM	0xeb,21
1:	EM	0x48,0x89,0xc2,0x48,0x09,0xca,0x48,0xc1,0xea,32,0x75,4,0xf7,0xf1,0xeb,5,0x48,0x99,0x48,0xf7,0xf9
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	.Loe_put

/* Floats */
.Loe_f:
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	movl	%r13d, %eax
	call	oread
	movl	%eax, %r15d
	cmpl	%r14d, %eax
	jne	2f
	movl	%r12d, %eax
	call	oread
	cmpl	%r14d, %eax
	je	2f
	movzbl	(%rbx), %ecx
	testl	$1, %ecx			/* + *: the other way round */
	je	1f
	movl	%eax, %r15d
	movl	%r13d, %r12d
	jmp	2f
1:	movl	$X1, %edi
	movl	%r15d, %esi
	call	omov
	movl	$X1, %r15d
2:	movl	%r14d, %edi
	movl	%r12d, %eax
	call	oload
	movzbl	(%rbx), %ecx
	leaq	ofops-4*O_FADD(%rip), %rdi
	movl	(%rdi,%rcx,4), %edi
	movl	%r14d, %esi
	movl	%r15d, %edx
	call	oenc
	jmp	.Loe_put
	.section .rodata
	.balign	4
ofops:	.long	0x58|OF|F2, 0x5c|OF|F2, 0x59|OF|F2, 0x5e|OF|F2
	.text
.Loe_fma:
	movl	%r14d, %edi
	movl	A(%rbx), %eax
	call	oload
	movl	$X1, %edi
	movl	B(%rbx), %eax
	call	oload
	EM	0xc4				/* vfmadd213sd it, xmm1, c */
	movq	jp(%rip), %r11
	movl	%r14d, %eax
	andl	$8, %eax
	shll	$4, %eax
	xorl	$0xe2, %eax
	movb	%al, (%r11)
	movb	$0xf1, 1(%r11)
	movb	$0xa9, 2(%r11)
	movl	%r14d, %eax
	andl	$7, %eax
	leal	4(,%rax,8), %eax
	movb	%al, 3(%r11)
	movb	$0x25, 4(%r11)
	movl	IM(%rbx), %eax
	leaq	oV(%rip), %r9
	movl	RG(%r9,%rax), %eax
	movl	%eax, 5(%r11)
	addq	$9, jp(%rip)
	jmp	.Loe_put
.Loe_itof:
	ENC	0x57|OF, %r14d, %r14d
	movl	A(%rbx), %eax
	call	oread
	ENC	0x2a|OF|W|F2, %r14d, %eax
	jmp	.Loe_put
.Loe_elem:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	1f
	movl	$RCX, %edi
	movl	%eax, %esi
	call	omov
	movl	$RCX, %r12d
1:	movl	$0x8b|W, %r13d
	cmpb	$0, TY(%rbx)
	je	2f
	movl	$0x10|OF|F2, %r13d
2:	movl	B(%rbx), %eax
	call	oimm
	jnc	3f
	cmpq	$0x0fffffff, %rcx
	ja	3f
	leal	(,%rcx,8), %r8d
	movl	$-1, %edx
	jmp	5f
3:	movl	B(%rbx), %eax
	call	owhere
	movl	%eax, %r15d
	cmpl	$16, %eax
	jb	4f
	movl	$RAX, %edi
	movl	%eax, %esi
	call	omov
	xorl	%r15d, %r15d
4:	movl	%r15d, %edx
	xorl	%r8d, %r8d
	movl	%r12d, %ecx
	movl	%r14d, %esi
	movl	%r13d, %edi
	call	omem
	movq	jp(%rip), %r11			/* by 8: the scale is in the byte before the last */
	orb	$0xc0, -2(%r11)
	jmp	.Loe_put
5:	movl	%r12d, %ecx
	movl	%r14d, %esi
	movl	%r13d, %edi
	call	omem
	jmp	.Loe_put
.Loe_push:					/* mov rax,[S+32]; cmp rax,[S+8]; jge; mov rdx,[S+24]; mov [rdx+rax*8],v; inc [S+32] */
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	1f
	movl	$RCX, %edi
	movl	%eax, %esi
	call	omov
	movl	$RCX, %r12d
1:	movl	IM(%rbx), %eax
	call	owhere
	movl	%eax, 8(%rsp)			/* its length is in a register: only written, and nobody waits for it */
	cmpl	$16, %eax
	jb	11f
	movl	$0, 8(%rsp)
	movl	$0x63|W, %edi
	xorl	%esi, %esi
	movl	$32, %r8d
	call	9f
11:	movl	$0x3b|W, %edi
	movl	8(%rsp), %esi
	movl	$8, %r8d
	call	9f
	movl	%ebp, %esi
	shll	$8, %esi
	orl	$5, %esi
	movl	$13, %edi
	call	otrap
	call	jnewl				/* where it comes back to */
	movslq	osn(%rip), %rcx
	shlq	$4, %rcx
	leaq	oS-16+8(%rip), %rdx
	movl	%eax, (%rdx,%rcx)
	movl	%eax, 12(%rsp)
	movl	$0x8b|W, %edi
	movl	$RDX, %esi
	movl	$24, %r8d
	call	9f
	movl	B(%rbx), %eax
	call	owhere
	movl	%eax, %r13d
	cmpl	$16, %eax
	jb	3f
	cmpl	$32, %eax
	jb	4f
	movl	%eax, %esi			/* a constant, or of the frame: by xmm0, that rcx may be taken */
	btl	$31, %eax
	jnc	2f
	call	oimm1
	jc	5f
	btrl	$31, %r13d
	leaq	oV(%rip), %r9
	movl	RG(%r9,%r13), %esi
2:	movl	$X0, %edi
	call	omov
	movl	$X0, %r13d
4:	movl	$0x11|OF|F2, %edi
	jmp	31f
3:	movl	$0x89|W, %edi
31:	movl	%r13d, %esi
	movl	8(%rsp), %edx
	movl	$RDX, %ecx
	xorl	%r8d, %r8d
	call	omem
	movq	jp(%rip), %r11			/* by 8 is the length */
	orb	$0xc0, -2(%r11)
	jmp	6f
5:	pushq	%rcx				/* movq [rdx+rax*8], number */
	pushq	%rcx
	movl	$0xc7|W, %edi
	xorl	%esi, %esi
	movl	24(%rsp), %edx
	movl	$RDX, %ecx
	xorl	%r8d, %r8d
	call	omem
	movq	jp(%rip), %r11
	orb	$0xc0, -2(%r11)
	popq	%rax
	popq	%rax
	call	je4
6:	movl	IM(%rbx), %eax
	call	owhere
	cmpl	$16, %eax
	jae	61f
	xorl	%edi, %edi			/* add 1 */
	movl	%eax, %edx
	movl	$1, %ecx
	call	oimmop
	movl	A(%rbx), %eax			/* when the loop reads it, its variable has to know */
	leaq	oV(%rip), %r9
	movl	IM(%r9,%rax), %eax
	leaq	orl(%rip), %rcx
	testb	$2, (%rcx,%rax)
	je	62f
	movl	$0x89, %edi
	movl	8(%rsp), %esi
	movl	$32, %r8d
	call	9f
	jmp	62f
61:	movl	$0xff, %edi
	xorl	%esi, %esi
	movl	$32, %r8d
	call	9f
62:
	movl	12(%rsp), %edi
	call	jhere
	jmp	.Loe_n
9:	movl	%r12d, %ecx
	movl	$-1, %edx
	jmp	omem
oat:	call	owhere				/* the address 32 after the value eax, for omem; by rax when it is in the frame */
	movl	%eax, %ecx
	cmpl	$16, %eax
	jb	1f
	pushq	%rax
	xorl	%edi, %edi
	movl	%eax, %esi
	call	omov
	popq	%rax
	xorl	%ecx, %ecx
1:	movl	$-1, %edx
	movl	$32, %r8d
	ret
oimm1:	movl	%r13d, %eax
	btrl	$31, %eax
	jmp	oimm
.Loe_sum:
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	movl	A(%rbx), %eax
	movl	$7, %edi
	call	opair
	movl	B(%rbx), %eax
	movl	$6, %edi
	call	opair
	movl	IM(%rbx), %eax
	movl	$RDX, %edi
	call	opair
	call	omoves
	leaq	nat_sum(%rip), %rdi
	call	jcallq
	movl	$2, %edi
	xorl	%esi, %esi
	call	otrap
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	.Loe_put
/* rdx and the rsi numbers at rdi > rax, CF when some sum on the way does not fit. Numbers of 32 bits, fewer than 2^31, cannot do that:
 * they are added many at a time, and in the end we look whether all of them were; if not, one after another */
	.type	nat_sum, @function
nat_sum:
	movq	%rdx, %rax
	cmpq	$32, %rsi
	jb	.Lsu_one
	movq	%rdx, %rcx			/* the first one is not too big either */
	sarq	$62, %rcx
	incq	%rcx
	cmpq	$1, %rcx
	ja	.Lsu_one
	movq	%rdi, %r8
	movq	%rsi, %r9
	movl	$0x80000000, %ecx
	movq	%rcx, %xmm7
	punpcklqdq	%xmm7, %xmm7
	pxor	%xmm0, %xmm0
	pxor	%xmm1, %xmm1
	pxor	%xmm6, %xmm6
	cmpl	$1, avx2(%rip)
	je	3f
	ja	1f
	call	.Lsu_cpu
	cmpl	$1, avx2(%rip)
	je	3f
1:	.irp	o, 0, 32, 64, 96
	movdqu	\o(%r8), %xmm2
	movdqu	\o+16(%r8), %xmm3
	paddq	%xmm2, %xmm0
	paddq	%xmm3, %xmm1
	paddq	%xmm7, %xmm2
	paddq	%xmm7, %xmm3
	por	%xmm2, %xmm6
	por	%xmm3, %xmm6
	.endr
	subq	$-128, %r8
	subq	$16, %r9
	cmpq	$16, %r9
	jae	1b
2:	paddq	%xmm1, %xmm0
	psrlq	$32, %xmm6
	packssdw %xmm6, %xmm6
	movq	%xmm6, %rcx
	testq	%rcx, %rcx
	jne	.Lsu_one
	movq	%xmm0, %rcx
	addq	%rcx, %rax
	punpckhqdq	%xmm0, %xmm0
	movq	%xmm0, %rcx
	addq	%rcx, %rax
	movq	%r8, %rdi
	movq	%r9, %rsi
.Lsu_one:
	testq	%rsi, %rsi
	je	9f
	addq	(%rdi), %rax
	jo	8f
	addq	$8, %rdi
	decq	%rsi
	jmp	.Lsu_one
8:	stc
	ret
9:	clc
	ret
3:	/* four at a time: vpbroadcastq ymm7,xmm7 */
	.byte	0xc4,0xe2,0x7d,0x59,0xff
	.byte	0xc5,0xed,0xef,0xd2		/* vpxor ymm2 */
	.byte	0xc5,0xe5,0xef,0xdb		/* vpxor ymm3 */
4:	.byte	0xc4,0xc1,0x7e,0x6f,0x20	/* vmovdqu ymm4,[r8] */
	.byte	0xc4,0xc1,0x7e,0x6f,0x68,0x20	/* vmovdqu ymm5,[r8+32] */
	.byte	0xc5,0xfd,0xd4,0xc4		/* vpaddq ymm0,ymm0,ymm4 */
	.byte	0xc5,0xf5,0xd4,0xcd		/* vpaddq ymm1,ymm1,ymm5 */
	.byte	0xc5,0xdd,0xd4,0xe7		/* vpaddq ymm4,ymm4,ymm7 */
	.byte	0xc5,0xd5,0xd4,0xef		/* vpaddq ymm5,ymm5,ymm7 */
	.byte	0xc5,0xcd,0xeb,0xf4		/* vpor ymm6,ymm6,ymm4 */
	.byte	0xc5,0xcd,0xeb,0xf5		/* vpor ymm6,ymm6,ymm5 */
	.byte	0xc4,0xc1,0x7e,0x6f,0x60,0x40	/* +64 */
	.byte	0xc4,0xc1,0x7e,0x6f,0x68,0x60	/* +96 */
	.byte	0xc5,0xed,0xd4,0xd4		/* vpaddq ymm2,ymm2,ymm4 */
	.byte	0xc5,0xe5,0xd4,0xdd		/* vpaddq ymm3,ymm3,ymm5 */
	.byte	0xc5,0xdd,0xd4,0xe7
	.byte	0xc5,0xd5,0xd4,0xef
	.byte	0xc5,0xcd,0xeb,0xf4
	.byte	0xc5,0xcd,0xeb,0xf5
	subq	$-128, %r8
	subq	$16, %r9
	cmpq	$16, %r9
	jae	4b
	.byte	0xc5,0xfd,0xd4,0xc2		/* vpaddq ymm0,ymm0,ymm2 */
	.byte	0xc5,0xf5,0xd4,0xcb		/* vpaddq ymm1,ymm1,ymm3 */
	.byte	0xc5,0xfd,0xd4,0xc1		/* vpaddq ymm0,ymm0,ymm1 */
	.byte	0xc4,0xe3,0x7d,0x39,0xc1,0x01	/* vextracti128 xmm1,ymm0,1 */
	.byte	0xc4,0xe3,0x7d,0x39,0xf2,0x01	/* vextracti128 xmm2,ymm6,1 */
	.byte	0xc5,0xf8,0x77			/* vzeroupper */
	por	%xmm2, %xmm6
	jmp	2b
/* What a loop that only adds numbers of a list, or their products with those of another one, does before it begins: rdi the numbers, rsi
 * those of the other one (0 none), rdx the first, rcx the end, r8 what there is > rax what there is then, rdx where the loop goes on.
 * 16 at a time in blocks of 256; when some number of a block is so big that the block could not fit, the block and the rest are of the loop,
 * that says where */
	.type	nat_dot, @function
nat_dot:
	movq	%r8, %rax
	testq	%rdx, %rdx
	js	9f
	cmpl	$1, avx2(%rip)
	je	1f
	ja	9f
	pushq	%rcx
	pushq	%rdx
	call	.Lsu_cpu
	popq	%rdx
	popq	%rcx
	cmpl	$1, avx2(%rip)
	jne	9f
1:	cmpq	%rcx, %rdx
	jge	9f
	subq	%rdx, %rcx			/* how many are left, but the last one: the loop asks at its end */
	decq	%rcx
	leaq	(%rdi,%rdx,8), %rdi
	testq	%rsi, %rsi
	je	2f
	leaq	(%rsi,%rdx,8), %rsi
2:	movq	%r8, %rax
	cmpq	$16, %rcx
	jb	9f
						/* what there is, too: less than 2^62 */
	sarq	$62, %rax
	incq	%rax
	cmpq	$1, %rax
	movq	%r8, %rax
	ja	9f
	movl	$256, %r10d
	cmpq	%r10, %rcx
	cmovb	%rcx, %r10
	andl	$-16, %r10d
	movabsq	$1<<53, %r9
	testq	%rsi, %rsi
	je	3f
	movl	$1<<27, %r9d
3:	pushq	%r10
	.byte	0xc4,0xc1,0xf9,0x6e,0xf9		/* vmovq %r9,%xmm7 */
	.byte	0xc4,0xe2,0x7d,0x59,0xff		/* vpbroadcastq %xmm7,%ymm7 */
	.byte	0xc5,0xf9,0xef,0xc0		/* vpxor %xmm0,%xmm0,%xmm0 */
	.byte	0xc5,0xf1,0xef,0xc9		/* vpxor %xmm1,%xmm1,%xmm1 */
	.byte	0xc5,0xc9,0xef,0xf6		/* vpxor %xmm6,%xmm6,%xmm6 */
	testq	%rsi, %rsi
	jne	5f
4:
	.byte	0xc5,0xfe,0x6f,0x17		/* vmovdqu (%rdi),%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x5f,0x20		/* vmovdqu 0x20(%rdi),%ymm3 */
	.byte	0xc5,0xfd,0xd4,0xc2		/* vpaddq %ymm2,%ymm0,%ymm0 */
	.byte	0xc5,0xf5,0xd4,0xcb		/* vpaddq %ymm3,%ymm1,%ymm1 */
	.byte	0xc5,0xed,0xd4,0xd7		/* vpaddq %ymm7,%ymm2,%ymm2 */
	.byte	0xc5,0xe5,0xd4,0xdf		/* vpaddq %ymm7,%ymm3,%ymm3 */
	.byte	0xc5,0xcd,0xeb,0xf2		/* vpor %ymm2,%ymm6,%ymm6 */
	.byte	0xc5,0xcd,0xeb,0xf3		/* vpor %ymm3,%ymm6,%ymm6 */
	.byte	0xc5,0xfe,0x6f,0x57,0x40		/* vmovdqu 0x40(%rdi),%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x5f,0x60		/* vmovdqu 0x60(%rdi),%ymm3 */
	.byte	0xc5,0xfd,0xd4,0xc2		/* vpaddq %ymm2,%ymm0,%ymm0 */
	.byte	0xc5,0xf5,0xd4,0xcb		/* vpaddq %ymm3,%ymm1,%ymm1 */
	.byte	0xc5,0xed,0xd4,0xd7		/* vpaddq %ymm7,%ymm2,%ymm2 */
	.byte	0xc5,0xe5,0xd4,0xdf		/* vpaddq %ymm7,%ymm3,%ymm3 */
	.byte	0xc5,0xcd,0xeb,0xf2		/* vpor %ymm2,%ymm6,%ymm6 */
	.byte	0xc5,0xcd,0xeb,0xf3		/* vpor %ymm3,%ymm6,%ymm6 */
	subq	$-128, %rdi
	subl	$16, %r10d
	jne	4b
	jmp	6f
5:
	.byte	0xc5,0xfe,0x6f,0x17		/* vmovdqu (%rdi),%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x5f,0x20		/* vmovdqu 0x20(%rdi),%ymm3 */
	.byte	0xc5,0xfe,0x6f,0x26		/* vmovdqu (%rsi),%ymm4 */
	.byte	0xc5,0xfe,0x6f,0x6e,0x20		/* vmovdqu 0x20(%rsi),%ymm5 */
	.byte	0xc4,0x62,0x6d,0x28,0xc4		/* vpmuldq %ymm4,%ymm2,%ymm8 */
	.byte	0xc4,0x62,0x65,0x28,0xcd		/* vpmuldq %ymm5,%ymm3,%ymm9 */
	.byte	0xc5,0xed,0xd4,0xd7		/* vpaddq %ymm7,%ymm2,%ymm2 */
	.byte	0xc5,0xe5,0xd4,0xdf		/* vpaddq %ymm7,%ymm3,%ymm3 */
	.byte	0xc5,0xdd,0xd4,0xe7		/* vpaddq %ymm7,%ymm4,%ymm4 */
	.byte	0xc5,0xd5,0xd4,0xef		/* vpaddq %ymm7,%ymm5,%ymm5 */
	.byte	0xc4,0xc1,0x7d,0xd4,0xc0		/* vpaddq %ymm8,%ymm0,%ymm0 */
	.byte	0xc4,0xc1,0x75,0xd4,0xc9		/* vpaddq %ymm9,%ymm1,%ymm1 */
	.byte	0xc5,0xe5,0xeb,0xd2		/* vpor %ymm2,%ymm3,%ymm2 */
	.byte	0xc5,0xd5,0xeb,0xe4		/* vpor %ymm4,%ymm5,%ymm4 */
	.byte	0xc5,0xcd,0xeb,0xf2		/* vpor %ymm2,%ymm6,%ymm6 */
	.byte	0xc5,0xcd,0xeb,0xf4		/* vpor %ymm4,%ymm6,%ymm6 */
	.byte	0xc5,0xfe,0x6f,0x57,0x40		/* vmovdqu 0x40(%rdi),%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x5f,0x60		/* vmovdqu 0x60(%rdi),%ymm3 */
	.byte	0xc5,0xfe,0x6f,0x66,0x40		/* vmovdqu 0x40(%rsi),%ymm4 */
	.byte	0xc5,0xfe,0x6f,0x6e,0x60		/* vmovdqu 0x60(%rsi),%ymm5 */
	.byte	0xc4,0x62,0x6d,0x28,0xc4		/* vpmuldq %ymm4,%ymm2,%ymm8 */
	.byte	0xc4,0x62,0x65,0x28,0xcd		/* vpmuldq %ymm5,%ymm3,%ymm9 */
	.byte	0xc5,0xed,0xd4,0xd7		/* vpaddq %ymm7,%ymm2,%ymm2 */
	.byte	0xc5,0xe5,0xd4,0xdf		/* vpaddq %ymm7,%ymm3,%ymm3 */
	.byte	0xc5,0xdd,0xd4,0xe7		/* vpaddq %ymm7,%ymm4,%ymm4 */
	.byte	0xc5,0xd5,0xd4,0xef		/* vpaddq %ymm7,%ymm5,%ymm5 */
	.byte	0xc4,0xc1,0x7d,0xd4,0xc0		/* vpaddq %ymm8,%ymm0,%ymm0 */
	.byte	0xc4,0xc1,0x75,0xd4,0xc9		/* vpaddq %ymm9,%ymm1,%ymm1 */
	.byte	0xc5,0xe5,0xeb,0xd2		/* vpor %ymm2,%ymm3,%ymm2 */
	.byte	0xc5,0xd5,0xeb,0xe4		/* vpor %ymm4,%ymm5,%ymm4 */
	.byte	0xc5,0xcd,0xeb,0xf2		/* vpor %ymm2,%ymm6,%ymm6 */
	.byte	0xc5,0xcd,0xeb,0xf4		/* vpor %ymm4,%ymm6,%ymm6 */
	subq	$-128, %rdi
	subq	$-128, %rsi
	subl	$16, %r10d
	jne	5b
6:
	.byte	0xc5,0xfd,0xd4,0xc1		/* vpaddq %ymm1,%ymm0,%ymm0 */
	.byte	0xc4,0xe3,0x7d,0x39,0xc1,0x01		/* vextracti128 $0x1,%ymm0,%xmm1 */
	.byte	0xc5,0xf9,0xd4,0xc1		/* vpaddq %xmm1,%xmm0,%xmm0 */
	.byte	0xc5,0xf9,0x6d,0xc8		/* vpunpckhqdq %xmm0,%xmm0,%xmm1 */
	.byte	0xc5,0xf9,0xd4,0xc1		/* vpaddq %xmm1,%xmm0,%xmm0 */
	.byte	0xc4,0xe3,0x7d,0x39,0xf1,0x01		/* vextracti128 $0x1,%ymm6,%xmm1 */
	.byte	0xc5,0xc9,0xeb,0xf1		/* vpor %xmm1,%xmm6,%xmm6 */
	.byte	0xc5,0xc9,0x6d,0xce		/* vpunpckhqdq %xmm6,%xmm6,%xmm1 */
	.byte	0xc5,0xc9,0xeb,0xf1		/* vpor %xmm1,%xmm6,%xmm6 */
	.byte	0xc4,0xc1,0xf9,0x7e,0xf3		/* vmovq %xmm6,%r11 */
	.byte	0xc4,0xe1,0xf9,0x7e,0xc0		/* vmovq %xmm0,%rax */
	.byte	0xc5,0xf8,0x77		/* vzeroupper */
	popq	%r10
	addq	%r9, %r9
	negq	%r9
	testq	%r9, %r11			/* each one and 2^27 (2^53) more is below 2^28 (2^54) */
	jne	8f
	addq	%rax, %r8
	addq	%r10, %rdx
	subq	%r10, %rcx
	jmp	2b
8:	movq	%r8, %rax
9:	ret
/* the same for a loop that looks for the biggest one, or the smallest (rsi 1) */
	.type	nat_most, @function
nat_most:
	movq	%r8, %rax
	testq	%rdx, %rdx
	js	9f
	cmpl	$1, avx2(%rip)
	je	1f
	ja	9f
	pushq	%rcx
	pushq	%rdx
	call	.Lsu_cpu
	popq	%rdx
	popq	%rcx
	cmpl	$1, avx2(%rip)
	jne	9f
1:	cmpq	%rcx, %rdx
	jge	9f
	subq	%rdx, %rcx
	decq	%rcx
	andq	$-16, %rcx
	jle	9f
	leaq	(%rdi,%rdx,8), %rdi
	addq	%rcx, %rdx
	.byte	0xc4,0xc1,0xf9,0x6e,0xc0		/* vmovq %r8,%xmm0 */
	.byte	0xc4,0xe2,0x7d,0x59,0xc0		/* vpbroadcastq %xmm0,%ymm0 */
	.byte	0xc5,0xfd,0x6f,0xc8		/* vmovdqa %ymm0,%ymm1 */
	.byte	0xc5,0xfd,0x6f,0xd0		/* vmovdqa %ymm0,%ymm2 */
	.byte	0xc5,0xfd,0x6f,0xd8		/* vmovdqa %ymm0,%ymm3 */
	testq	%rsi, %rsi
	jne	3f
2:
	.byte	0xc5,0xfe,0x6f,0x27		/* vmovdqu (%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x5d,0x37,0xe8		/* vpcmpgtq %ymm0,%ymm4,%ymm5 */
	.byte	0xc4,0xe3,0x7d,0x4b,0xc4,0x50		/* vblendvpd %ymm5,%ymm4,%ymm0,%ymm0 */
	.byte	0xc5,0xfe,0x6f,0x67,0x20		/* vmovdqu 0x20(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x5d,0x37,0xe9		/* vpcmpgtq %ymm1,%ymm4,%ymm5 */
	.byte	0xc4,0xe3,0x75,0x4b,0xcc,0x50		/* vblendvpd %ymm5,%ymm4,%ymm1,%ymm1 */
	.byte	0xc5,0xfe,0x6f,0x67,0x40		/* vmovdqu 0x40(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x5d,0x37,0xea		/* vpcmpgtq %ymm2,%ymm4,%ymm5 */
	.byte	0xc4,0xe3,0x6d,0x4b,0xd4,0x50		/* vblendvpd %ymm5,%ymm4,%ymm2,%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x67,0x60		/* vmovdqu 0x60(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x5d,0x37,0xeb		/* vpcmpgtq %ymm3,%ymm4,%ymm5 */
	.byte	0xc4,0xe3,0x65,0x4b,0xdc,0x50		/* vblendvpd %ymm5,%ymm4,%ymm3,%ymm3 */
	subq	$-128, %rdi
	subq	$16, %rcx
	jne	2b
	jmp	4f
3:
	.byte	0xc5,0xfe,0x6f,0x27		/* vmovdqu (%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x7d,0x37,0xec		/* vpcmpgtq %ymm4,%ymm0,%ymm5 */
	.byte	0xc4,0xe3,0x7d,0x4b,0xc4,0x50		/* vblendvpd %ymm5,%ymm4,%ymm0,%ymm0 */
	.byte	0xc5,0xfe,0x6f,0x67,0x20		/* vmovdqu 0x20(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x75,0x37,0xec		/* vpcmpgtq %ymm4,%ymm1,%ymm5 */
	.byte	0xc4,0xe3,0x75,0x4b,0xcc,0x50		/* vblendvpd %ymm5,%ymm4,%ymm1,%ymm1 */
	.byte	0xc5,0xfe,0x6f,0x67,0x40		/* vmovdqu 0x40(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x6d,0x37,0xec		/* vpcmpgtq %ymm4,%ymm2,%ymm5 */
	.byte	0xc4,0xe3,0x6d,0x4b,0xd4,0x50		/* vblendvpd %ymm5,%ymm4,%ymm2,%ymm2 */
	.byte	0xc5,0xfe,0x6f,0x67,0x60		/* vmovdqu 0x60(%rdi),%ymm4 */
	.byte	0xc4,0xe2,0x65,0x37,0xec		/* vpcmpgtq %ymm4,%ymm3,%ymm5 */
	.byte	0xc4,0xe3,0x65,0x4b,0xdc,0x50		/* vblendvpd %ymm5,%ymm4,%ymm3,%ymm3 */
	subq	$-128, %rdi
	subq	$16, %rcx
	jne	3b
4:	subq	$136, %rsp
	.byte	0xc5,0xfe,0x7f,0x04,0x24		/* vmovdqu %ymm0,(%rsp) */
	.byte	0xc5,0xfe,0x7f,0x4c,0x24,0x20		/* vmovdqu %ymm1,0x20(%rsp) */
	.byte	0xc5,0xfe,0x7f,0x54,0x24,0x40		/* vmovdqu %ymm2,0x40(%rsp) */
	.byte	0xc5,0xfe,0x7f,0x5c,0x24,0x60		/* vmovdqu %ymm3,0x60(%rsp) */
	.byte	0xc5,0xf8,0x77		/* vzeroupper */
	movl	$15, %ecx
5:	movq	(%rsp,%rcx,8), %r9
	testq	%rsi, %rsi
	jne	6f
	cmpq	%rax, %r9
	cmovg	%r9, %rax
	jmp	7f
6:	cmpq	%rax, %r9
	cmovl	%r9, %rax
7:	decl	%ecx
	jns	5b
	addq	$136, %rsp
9:	ret
.Lsu_cpu:					/* is there AVX2? 1 yes 2 no */
	pushq	%rax
	pushq	%rbx
	movl	$2, avx2(%rip)
	movl	$1, %eax
	xorl	%ecx, %ecx
	cpuid
	btl	$27, %ecx
	jnc	1f
	xorl	%ecx, %ecx
	xgetbv
	andl	$6, %eax
	cmpl	$6, %eax
	jne	1f
	movl	$7, %eax
	xorl	%ecx, %ecx
	cpuid
	btl	$5, %ebx
	jnc	1f
	movl	$1, avx2(%rip)
1:	popq	%rbx
	popq	%rax
	ret
	.local	avx2
	.comm	avx2, 4, 4
.Loe_bound:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	1f
	xorl	%edi, %edi
	movl	%eax, %esi
	call	omov
	xorl	%r12d, %r12d
1:	movl	B(%rbx), %eax
	call	oread
	ENC	0x3b|W, %r12d, %eax
	movl	$3, %edi			/* also below 0 */
	movl	%ebp, %esi
	shll	$8, %esi
	orl	$4, %esi
	call	otrap
	jmp	.Loe_n
.Loe_sel:					/* D the answer: B, and A when it is true (or the other way round when A is there) */
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	movl	IM(%rbx), %r15d
	leaq	oV(%rip), %r9
	movzbl	CC(%r9,%r15), %ecx
	movl	%ecx, (%rsp)
	movl	%r14d, 4(%rsp)
	movl	%r12d, %eax
	call	owhere
	cmpl	%r14d, %eax
	jne	1f
	xchgl	%r12d, %r13d
	xorl	$1, (%rsp)
1:	leaq	oV(%rip), %r9			/* the comparison needs the register: by rcx */
	movl	A(%r9,%r15), %eax
	call	owhere
	cmpl	%r14d, %eax
	je	2f
	movl	B(%r9,%r15), %eax
	call	owhere
	cmpl	%r14d, %eax
	je	2f
	testl	%r14d, %r14d
	jne	3f
2:	movl	$RCX, 4(%rsp)
3:	movl	%r12d, %eax			/* cmov reads no numbers: rdx */
	call	owhere
	movl	%eax, 8(%rsp)
	testl	%eax, %eax
	jns	4f
	leaq	oV(%rip), %r9
	movl	RG(%r9,%r12), %ecx
	movl	%ecx, 8(%rsp)
	cmpl	$-1, %ecx
	jne	4f
	movl	$RDX, 8(%rsp)
	movl	$RDX, %edi
	movl	%eax, %esi
	call	omov
4:	movl	4(%rsp), %edi
	movl	%r13d, %eax
	call	oload
	pushq	%rbx
	pushq	%rbx
	leaq	oV(%rip), %rbx
	addq	%r15, %rbx
	call	ocmp
	popq	%rbx
	popq	%rbx
	movl	(%rsp), %edi
	orl	$0x40|W|OF, %edi
	movl	4(%rsp), %esi
	movl	8(%rsp), %edx
	call	oenc
	movl	%r14d, %edi
	movl	4(%rsp), %esi
	call	omov
	jmp	.Loe_put
.Loe_more:					/* mov D,v; cmp; adc D,0 (or sbb D,-1) */
	movl	IM(%rbx), %r15d
	movl	%r14d, 4(%rsp)
	leaq	oV(%rip), %r9
	movl	A(%r9,%r15), %eax
	call	owhere
	cmpl	%r14d, %eax
	je	1f
	leaq	oV(%rip), %r9
	movl	B(%r9,%r15), %eax
	call	owhere
	cmpl	%r14d, %eax
	je	1f
	testl	%r14d, %r14d
	jne	2f
1:	movl	$RCX, 4(%rsp)
2:	movl	4(%rsp), %edi
	movl	A(%rbx), %eax
	call	oload
	/* the carry is that the first one is below the second: a<b; b<a for >; and 1 less than that for the other two */
	leaq	oV(%rip), %r9
	movzbl	CC(%r9,%r15), %ecx
	movl	%ecx, 8(%rsp)
	movl	A(%r9,%r15), %r12d
	movl	B(%r9,%r15), %r13d
	cmpl	$12, %ecx
	je	3f
	cmpl	$13, %ecx
	je	3f
	xchgl	%r12d, %r13d
3:	movl	%r12d, %eax
	call	owhere
	cmpl	$16, %eax
	jb	4f
	movl	%eax, %esi
	xorl	%edi, %edi
	call	omov
	xorl	%eax, %eax
4:	movl	%eax, %r12d
	movl	%r13d, %eax
	call	oimm
	jnc	5f
	movl	$7, %edi
	movl	%r12d, %edx
	call	oimmop
	jmp	6f
5:	movl	%r13d, %eax
	call	oread
	ENC	0x3b|W, %r12d, %eax
6:	movl	$2, %edi			/* adc */
	xorl	%ecx, %ecx
	testl	$1, 8(%rsp)
	je	7f
	cmpl	$15, 8(%rsp)
	je	7f
	movl	$3, %edi			/* sbb */
	movq	$-1, %rcx
7:	cmpl	$14, 8(%rsp)
	jne	8f
	movl	$3, %edi
	movq	$-1, %rcx
8:	movl	4(%rsp), %edx
	call	oimmop
	testb	$F_TRAP, FL(%rbx)
	je	9f
	xorl	%edi, %edi
	xorl	%esi, %esi
	call	otrap
9:
	movl	%r14d, %edi
	movl	4(%rsp), %esi
	call	omov
	jmp	.Loe_put
.Loe_set:
	call	ocmp
	EM	0x0f
	movq	jp(%rip), %r11
	movzbl	CC(%rbx), %eax
	orl	$0x90, %eax
	movb	%al, (%r11)
	incq	jp(%rip)
	EM	0xc0,0x0f,0xb6,0xc0
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	.Loe_put

/* memory */
.Loe_load:
	call	oaddr
	movzbl	CC(%rbx), %eax
	movl	$0x8b|W, %edi
	cmpl	$8, %eax
	je	2f
	testb	$F_BE, FL(%rbx)
	jne	1f
	movl	$0x63|W, %edi
	cmpl	$4, %eax
	je	2f
	movl	$0xbf|OF|W, %edi
	cmpl	$2, %eax
	je	2f
	movl	$0xbe|OF|W, %edi
	jmp	2f
1:	movl	$0x8b, %edi
	cmpl	$4, %eax
	je	2f
	movl	$0xb7|OF, %edi
	cmpl	$2, %eax
	je	2f
	movl	$0xb6|OF, %edi
2:	movl	%r14d, %esi
	call	omem
	testb	$F_BE, FL(%rbx)
	je	.Loe_put
	movzbl	CC(%rbx), %eax
	cmpl	$1, %eax
	je	.Loe_put
	cmpl	$2, %eax
	jne	3f
	ENC	0xc1|P66, $0, %r14d		/* rol by 8 */
	movq	jp(%rip), %r11
	movb	$8, (%r11)
	incq	jp(%rip)
	jmp	.Loe_put
3:	movl	%r14d, %ecx			/* bswap */
	shrl	$3, %ecx
	orl	$0x40, %ecx
	cmpl	$8, %eax
	jne	4f
	orl	$8, %ecx
4:	movq	jp(%rip), %r11
	movb	%cl, (%r11)
	movb	$0x0f, 1(%r11)
	movl	%r14d, %eax
	andl	$7, %eax
	orl	$0xc8, %eax
	movb	%al, 2(%r11)
	addq	$3, jp(%rip)
	jmp	.Loe_put
.Loe_store:
	call	oaddr
	movl	%ecx, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r8d, 8(%rsp)
	movl	IM(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	1f
	movl	$RCX, %edi
	movl	%eax, %esi
	call	omov
	movl	$RCX, %r12d
1:	movzbl	CC(%rbx), %eax
	movl	$0x89|W, %edi
	cmpl	$8, %eax
	je	2f
	movl	$0x89, %edi
	cmpl	$4, %eax
	je	2f
	movl	$0x89|P66, %edi
	cmpl	$2, %eax
	je	2f
	movl	$0x88|BYTE, %edi
2:	movl	(%rsp), %ecx
	movl	4(%rsp), %edx
	movl	8(%rsp), %r8d
	movl	%r12d, %esi
	call	omem
	jmp	.Loe_n

/* calls */
.Loe_math:
	leaq	ma_sqrt(%rip), %rax
	cmpq	%rax, IM(%rbx)
	jne	1f
	movl	A(%rbx), %eax
	call	oread
	ENC	0x51|OF|F2, %r14d, %eax
	jmp	.Loe_put
1:	movl	$0, opn(%rip)
	movl	$X0, %edi
	movl	A(%rbx), %eax
	call	opair
	movl	B(%rbx), %eax
	testl	%eax, %eax
	je	2f
	movl	$X1, %edi
	call	opair
2:	call	omoves
	movq	IM(%rbx), %rdi
	call	jcallq
	movl	%r14d, %edi
	movl	$X0, %esi
	call	omov
	jmp	.Loe_put
.Loe_call:
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	xorl	%r12d, %r12d
1:	cmpl	B(%rbx), %r12d
	jge	2f
	leaq	oargs(%rip), %rcx
	movzbl	(%rcx,%r12), %edi
	movl	A(%rbx), %eax
	addl	%r12d, %eax
	leaq	oA(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	call	opair
	incl	%r12d
	jmp	1b
2:	call	omoves
	movl	LN(%rbx), %edi
	movl	MV(%rbx), %esi
	call	oline1
	movl	%eax, %r13d
	call	oline13
	movq	IM(%rbx), %rax
	cmpq	oroot(%rip), %rax
	jne	3f
	cmpl	$0, oreg(%rip)
	jne	3f
	movq	oself(%rip), %rdi
	call	jcallq
	jmp	4f
3:	call	jindex
	movl	%eax, %r12d
	EM	0xb8
	movl	%r12d, %eax
	call	je4
	EM	0xff,0x14,0x25
	movq	jfast(%rip), %rax
	leaq	(%rax,%r12,8), %rax
	call	je4
4:	movl	%r13d, %eax
	negl	%eax
	call	oline13
	cmpl	$-1, RG(%rbx)
	je	.Loe_n
	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	.Loe_put

/* jumps */
.Loe_label:
	cmpb	$1, CC(%rbx)			/* where a loop begins: at 32, that a short one is not in two lines */
	jne	2f
	call	odots
1:	movq	jp(%rip), %rcx
	negl	%ecx
	andl	$31, %ecx
	je	2f
	cmpl	$8, %ecx
	jbe	11f
	movl	$8, %ecx
11:	leaq	onops(%rip), %rsi
	leal	(,%rcx,8), %eax
	addq	%rax, %rsi
	movq	(%rsi), %rax
	movq	jp(%rip), %r11
	movq	%rax, (%r11)
	addq	%rcx, jp(%rip)
	jmp	1b
	.section .rodata
	.balign	8
onops:	.byte	0,0,0,0,0,0,0,0
	.byte	0x90,0,0,0,0,0,0,0
	.byte	0x66,0x90,0,0,0,0,0,0
	.byte	0x0f,0x1f,0x00,0,0,0,0,0
	.byte	0x0f,0x1f,0x40,0,0,0,0,0
	.byte	0x0f,0x1f,0x44,0,0,0,0,0
	.byte	0x66,0x0f,0x1f,0x44,0,0,0,0
	.byte	0x0f,0x1f,0x80,0,0,0,0,0
	.byte	0x0f,0x1f,0x84,0,0,0,0,0
	.text
2:	movl	%ebp, %edi
	call	olab1
	movl	%eax, %edi
	call	jhere
	jmp	.Loe_n
.Loe_jmp:
	movl	%ebp, %edi
	call	opairs
	call	omoves
	movl	%ebp, %edi
	movl	IM(%rbx), %esi
	call	onext
	testl	%eax, %eax
	jne	.Loe_n
	movl	IM(%rbx), %edi
	call	olab
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	jmp	.Loe_n
.Loe_and:					/* only to know whether it is 0, right after: test */
	movl	NX(%rbx), %ecx
	leaq	oV(%rip), %r9
	cmpb	$O_BR, (%r9,%rcx)
	jne	.Loe_sub
	cmpl	%ebp, A(%r9,%rcx)
	jne	.Loe_sub
	movzbl	CC(%r9,%rcx), %eax
	shrl	$1, %eax
	cmpl	$2, %eax
	jne	.Loe_sub
	movl	PS(%r9,%rcx), %eax
	cmpl	EN(%rbx), %eax
	jne	.Loe_sub
	movl	%ecx, %r12d
	movl	B(%r9,%rcx), %eax
	call	oimm
	jnc	.Loe_sub
	testq	%rcx, %rcx
	jne	.Loe_sub
	movl	B(%rbx), %eax
	call	oimm
	jnc	.Loe_sub
	cmpq	$127, %rcx
	ja	.Loe_sub
	movl	%ecx, %r13d
	movl	A(%rbx), %eax
	call	owhere
	cmpl	$16, %eax
	jae	.Loe_sub
	ENC	0xf6|BYTE, $0, %eax
	movq	jp(%rip), %r11
	movb	%r13b, (%r11)
	incq	jp(%rip)
	leaq	oV(%rip), %rbx
	movl	%r12d, %ebp
	addq	%r12, %rbx
	jmp	.Loe_br1
.Loe_br:					/* the next step is the jump of when it is not true */
	call	ocmp
.Loe_br1:
	movzbl	CC(%rbx), %r13d
	movl	NX(%rbx), %r12d
	movl	%r12d, %edi
	call	opairs
	movl	opn(%rip), %r15d		/* has the other one moves? */
	movl	%ebp, %edi
	call	opairs
	cmpl	$0, opn(%rip)
	jne	2f
	testl	%r15d, %r15d
	jne	1f
	movl	%r12d, %edi
	movl	IM(%rbx), %esi
	call	onext
	testl	%eax, %eax
	je	1f
	xorl	$1, %r13d			/* only the other one jumps */
	leaq	oV(%rip), %r9
	movl	IM(%r9,%r12), %edi
	call	olab
	movl	%eax, %esi
	movl	%r13d, %eax
	call	jjump
	movl	%r12d, %eax
	jmp	.Loe_next
1:	movl	IM(%rbx), %edi
	call	olab
	movl	%eax, %esi
	movl	%r13d, %eax
	call	jjump
	jmp	.Loe_n
2:	xorl	$1, %r13d
	testl	%r15d, %r15d
	jne	3f
	leaq	oV(%rip), %r9			/* the other one jumps; ours moves, and goes */
	movl	IM(%r9,%r12), %edi
	call	olab
	movl	%eax, %esi
	movl	%r13d, %eax
	call	jjump
	call	omoves
	movl	%r12d, %edi
	movl	IM(%rbx), %esi
	call	onext
	testl	%eax, %eax
	jne	21f
	movl	IM(%rbx), %edi
	call	olab
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
21:	movl	%r12d, %eax
	jmp	.Loe_next
3:	call	jnewl
	movl	%eax, %r15d
	movl	%eax, %esi
	movl	%r13d, %eax
	call	jjump
	call	omoves
	movl	IM(%rbx), %edi
	call	olab
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r15d, %edi
	call	jhere
	jmp	.Loe_n
.Loe_ret:
	movl	A(%rbx), %eax
	testl	%eax, %eax
	je	1f
	xorl	%edi, %edi
	call	oload
	jmp	2f
1:	EM	0x31,0xc0
2:	call	oout
	jmp	.Loe_n
oout:						/* the answer is in rax: back */
	subq	$8, %rsp
	cmpl	$0, other(%rip)
	je	21f
	ENC	0x8b|W, $13, o13(%rip)
21:	call	oleave
	EM	0xc3
	addq	$8, %rsp
	ret
.Loe_next1:
	movl	LN(%rbx), %edi
	xorl	%esi, %esi
	call	olines
	EM	0x4d,0x8d,0x6d,4
	jmp	.Loe_n
.Loe_tail:					/* are there too many calls? Then by jit.S */
	movl	odmax(%rip), %ecx
	movl	%ecx, %r12d
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	%r12d, %ecx
	call	onear
	movslq	osn(%rip), %rcx
	incl	osn(%rip)
	shlq	$4, %rcx
	leaq	oS(%rip), %rdx
	addq	%rcx, %rdx
	movl	%r13d, (%rdx)
	movl	%ebp, 4(%rdx)
	movl	$3, 12(%rdx)
	jmp	.Loe_n
.Loe_outs:					/* out of a loop: its variables go back */
	cmpl	$0, B(%rbx)
	je	5f
	btl	$12, ousd(%rip)
	jc	1f
	ENC	0x8b|W, $RDX, $12
	jmp	2f
1:	movl	$12, %edi
	call	osaved
	ENC	0x8b|W, $RDX, %eax
2:	xorl	%r13d, %r13d
3:	cmpl	B(%rbx), %r13d
	jge	5f
	movl	A(%rbx), %eax
	addl	%r13d, %eax
	leaq	oA(%rip), %rcx
	movl	(%rcx,%rax,4), %r12d		/* the value */
	movl	4(%rcx,%rax,4), %r15d		/* the variable */
	btrl	$30, %r15d
	jnc	40f
	movl	%r12d, %eax			/* how many it has: in the frame it is not, then its variable knows */
	call	owhere
	cmpl	$16, %eax
	jae	43f
	movl	%eax, %esi
	imull	$48, %r15d, %r8d
	addl	$40, %r8d
	movl	$0x89, %edi
	movl	$RDX, %ecx
	movl	$-1, %edx
	call	omem
	jmp	43f
40:
	movslq	%r15d, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rax
	addq	%rax, %rcx
	movq	%rcx, (%rsp)
	testl	$1, 12(%rcx)
	jne	4f
	movq	(%rcx), %rcx			/* it has a name now, and a kind */
	xorl	%edi, %edi
	call	onum
	imull	$48, %r15d, %r8d
	xorl	%esi, %esi
	call	8f
	movq	(%rsp), %rax
	movl	8(%rax), %ecx
	cmpl	$4, %ecx
	jne	31f
	incl	%ecx
31:	xorl	%edi, %edi
	call	onum
	imull	$48, %r15d, %r8d
	addl	$8, %r8d
	xorl	%esi, %esi
	call	8f
4:	movl	%r12d, %eax
	call	owhere
	imull	$48, %r15d, %r8d
	addl	$16, %r8d
	cmpl	$16, %eax
	jb	42f
	cmpl	$32, %eax
	jae	41f
	movl	%eax, %esi
	movl	$0x11|OF|F2, %edi
	movl	$RDX, %ecx
	movl	$-1, %edx
	call	omem
	jmp	43f
41:	movl	%r8d, 8(%rsp)
	xorl	%edi, %edi
	movl	%eax, %esi
	call	omov
	movl	8(%rsp), %r8d
	xorl	%eax, %eax
42:	movl	%eax, %esi
	call	8f
43:	addl	$2, %r13d
	jmp	3b
8:	movl	$0x89|W, %edi
	movl	$RDX, %ecx
	movl	$-1, %edx
	jmp	omem
5:	call	oleave
	movl	oend(%rip), %esi
	movl	$-1, %eax
	call	jjump
	jmp	.Loe_n

/* where the frame keeps the register edi > eax its place */
osaved:	leaq	osave(%rip), %rcx
	xorl	%eax, %eax
	xorl	%edx, %edx
1:	movzbl	(%rcx,%rdx), %r8d
	incl	%edx
	btl	%r8d, ousd(%rip)
	jnc	1b
	cmpl	%edi, %r8d
	je	2f
	incl	%eax
	jmp	1b
2:	addl	onsp(%rip), %eax
	leal	64(,%rax,8), %eax
	ret
	.section .rodata
osave:	.byte	3, 5, 12, 14, 15
	.text

/* room in the frame, and the registers that are not ours to it (edi 0x89); back (0x8b) */
oregs:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %r12d
	orl	$W, %r12d
	xorl	%ebx, %ebx
1:	leaq	osave(%rip), %rcx
	movzbl	(%rcx,%rbx), %edi
	btl	%edi, ousd(%rip)
	jnc	2f
	movl	%edi, %esi
	pushq	%rsi
	pushq	%rsi
	call	osaved
	popq	%rsi
	popq	%rsi
	movl	%eax, %edx
	movl	%r12d, %edi
	call	oenc
2:	incl	%ebx
	cmpl	$5, %ebx
	jb	1b
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
oenter:
	subq	$8, %rsp
	movl	ousd(%rip), %eax
	andl	$OCALLEE, %eax
	popcntl	%eax, %eax
	addl	onsp(%rip), %eax
	incl	%eax				/* of a function rsp comes with 8 more; in a loop it is a multiple of 16 */
	andl	$-2, %eax
	xorl	$1, %eax
	cmpl	$0, oreg(%rip)
	jne	1f
	cmpl	$1, %eax
	jne	2f
	cmpl	$0, ocalls(%rip)		/* nothing to keep, nobody to call */
	jne	2f
	xorl	%eax, %eax
	jmp	2f
1:	xorl	$1, %eax
2:	shll	$3, %eax
	movl	%eax, oframe(%rip)
	testl	%eax, %eax
	je	3f
	movl	$5, %edi
	call	orsp
	movl	$0x89, %edi
	call	oregs
3:	addq	$8, %rsp
	ret
oleave:
	subq	$8, %rsp
	cmpl	$0, oframe(%rip)
	je	1f
	movl	$0x8b, %edi
	call	oregs
	xorl	%edi, %edi
	call	orsp
1:	addq	$8, %rsp
	ret
orsp:	movslq	oframe(%rip), %rcx		/* rsp + or - (edi 0, 5) the frame */
	movl	$4, %edx
	jmp	oimmop

/* Does the loop of the label rbx only add numbers of a list, or products of two, or look for the biggest? Then most of it is done before it */
odots:
	IN	56				/* 0 the index  4 the sum  8 12 the numbers  16 what is added  20 the new sum  24 the end  28 the new index  32 who is asked to be below  40 it looks for: 1 the biggest 2 the smallest */
	xorl	%eax, %eax
	movq	%rax, 40(%rsp)
	movq	%rax, (%rsp)
	movq	%rax, 8(%rsp)
	movq	%rax, 16(%rsp)
	movq	%rax, 24(%rsp)
	movq	%rax, 32(%rsp)
	leaq	oV(%rip), %r12
	movq	%rbx, %r13
	subq	%r12, %r13			/* the label */
	movl	%r13d, %ebx
	movl	$64, %eax			/* one comes to it from above */
1:	movl	%eax, %ecx
	movl	NX(%r12,%rcx), %eax
	testl	%eax, %eax
	je	9f
	cmpl	%r13d, %eax
	jne	1b
	cmpb	$O_JMP, (%r12,%rcx)
	jne	9f
	cmpl	%r13d, IM(%r12,%rcx)
	jne	9f
2:	movl	NX(%r12,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movzbl	(%r12,%rbx), %ecx
	cmpl	$O_JMP, %ecx			/* to the next one, that is a label */
	jne	21f
	movl	NX(%r12,%rbx), %eax
	cmpl	%eax, IM(%r12,%rbx)
	jne	9f
	cmpl	$0, MV(%r12,%rbx)
	jne	9f
	cmpb	$O_LABEL, (%r12,%rax)
	jne	9f
	cmpb	$0, CC(%r12,%rax)
	jne	9f
	movl	%eax, %ebx
	jmp	2b
21:	cmpl	$O_BR, %ecx
	je	5f
	testb	$F_LIVE, FL(%r12,%rbx)
	je	9f
	cmpb	$0, TY(%r12,%rbx)
	jne	9f
	movl	A(%r12,%rbx), %r14d
	movl	B(%r12,%rbx), %r15d
	cmpl	$O_PHI, %ecx
	jne	22f
	cmpl	$0, 4(%rsp)
	jne	9f
	movl	(%rsp), %eax
	movl	%eax, 4(%rsp)
	movl	%ebx, (%rsp)
	jmp	2b
22:	cmpl	$0, 4(%rsp)
	je	9f
	cmpl	$O_BOUND, %ecx
	jne	23f
	cmpl	$0, 32(%rsp)
	je	221f
	cmpl	32(%rsp), %r15d
	jne	9f
221:	movl	%r15d, 32(%rsp)
	call	8f				/* of the index */
	jne	9f
	jmp	2b
23:	cmpl	$O_ELEM, %ecx
	jne	3f
	call	8f
	jne	9f
	movl	PS(%r12,%r14), %eax		/* the list is from before */
	cmpl	PS(%r12,%r13), %eax
	jae	9f
	cmpl	$0, 12(%rsp)
	jne	9f
	movl	8(%rsp), %eax
	movl	%eax, 12(%rsp)
	movl	%ebx, 8(%rsp)
	movl	%ebx, 16(%rsp)
	jmp	2b
3:	cmpl	$O_MUL, %ecx
	jne	4f
	movl	8(%rsp), %eax
	testl	%eax, %eax
	je	9f
	movl	12(%rsp), %edx
	testl	%edx, %edx
	jne	31f
	cmpl	%eax, %r14d			/* by itself */
	jne	9f
	cmpl	%eax, %r15d
	jne	9f
	movl	%eax, 12(%rsp)
	jmp	33f
31:	cmpl	%eax, %r14d
	jne	32f
	cmpl	%edx, %r15d
	jne	9f
	jmp	33f
32:	cmpl	%edx, %r14d
	jne	9f
	cmpl	%eax, %r15d
	jne	9f
33:	movl	16(%rsp), %eax
	cmpb	$O_ELEM, (%r12,%rax)
	jne	9f
	movl	%ebx, 16(%rsp)
	jmp	2b
4:	cmpl	$O_SEL, %ecx
	jne	43f
	movl	8(%rsp), %edx			/* the number, or what there is */
	testl	%edx, %edx
	je	9f
	cmpl	$0, 12(%rsp)
	jne	9f
	cmpl	$0, 20(%rsp)
	jne	9f
	movl	4(%rsp), %esi
	movslq	IM(%r12,%rbx), %rdi
	testb	$F_FLO, FL(%r12,%rdi)
	jne	9f
	movzbl	CC(%r12,%rdi), %eax
	movl	$1, %ecx
	cmpl	%edx, %r14d
	jne	44f
	cmpl	%esi, %r15d
	jne	9f
	jmp	45f
44:	cmpl	%esi, %r14d			/* who is there stays when it is true: the other way round */
	jne	9f
	cmpl	%edx, %r15d
	jne	9f
	xorl	$3, %ecx
45:	cmpl	%edx, A(%r12,%rdi)
	jne	46f
	cmpl	%esi, B(%r12,%rdi)
	jne	9f
	jmp	47f
46:	cmpl	%esi, A(%r12,%rdi)
	jne	9f
	cmpl	%edx, B(%r12,%rdi)
	jne	9f
	xorl	$3, %ecx
47:	subl	$12, %eax			/* < >= <= > */
	js	9f
	btl	%eax, .Lod_big(%rip)
	jc	48f
	xorl	$3, %ecx
48:	movl	%ecx, 40(%rsp)
	movl	%ebx, 16(%rsp)
	movl	%ebx, 20(%rsp)
	jmp	2b
	.section .rodata
	.balign	4
.Lod_big: .long	0b1010
	.text
43:	cmpl	$O_ADD, %ecx
	jne	9f
	movl	(%rsp), %eax
	cmpl	%eax, %r14d
	je	42f
	movl	4(%rsp), %eax			/* the sum and what is added */
	movl	16(%rsp), %edx
	testl	%edx, %edx
	je	9f
	cmpl	%eax, %r14d
	je	41f
	xchgl	%r14d, %r15d
	cmpl	%eax, %r14d
	jne	9f
41:	cmpl	%edx, %r15d
	jne	9f
	cmpl	$0, 20(%rsp)
	jne	9f
	movl	%ebx, 20(%rsp)
	jmp	2b
42:	cmpb	$O_CONST, (%r12,%r15)		/* the index and 1 */
	jne	9f
	cmpq	$1, IM(%r12,%r15)
	jne	9f
	cmpl	$0, 28(%rsp)
	jne	9f
	movl	%ebx, 28(%rsp)
	jmp	2b
5:	cmpl	%r13d, IM(%r12,%rbx)		/* back while it is below the end */
	jne	9f
	cmpb	$12, CC(%r12,%rbx)
	jne	9f
	movl	20(%rsp), %eax
	testl	%eax, %eax
	je	9f
	movl	16(%rsp), %eax			/* two lists are only multiplied */
	cmpb	$O_MUL, (%r12,%rax)
	je	51f
	cmpl	$0, 12(%rsp)
	jne	9f
51:	movl	28(%rsp), %eax
	testl	%eax, %eax
	je	9f
	cmpl	%eax, A(%r12,%rbx)
	jne	9f
	movl	B(%r12,%rbx), %eax
	movl	%eax, 24(%rsp)
	cmpl	$0, 32(%rsp)
	je	52f
	cmpl	%eax, 32(%rsp)
	jne	9f
52:	cmpb	$O_FCONST, (%r12,%rax)
	jbe	53f
	movl	PS(%r12,%rax), %ecx
	cmpl	PS(%r12,%r13), %ecx
	jae	9f
53:	movl	MV(%r12,%rbx), %ecx		/* and each gets its new one */
	leaq	oM(%rip), %rdx
	xorl	%esi, %esi
54:	testl	%ecx, %ecx
	je	56f
	movl	(%rdx,%rcx), %eax
	movl	4(%rdx,%rcx), %edi
	movl	8(%rdx,%rcx), %ecx
	incl	%esi
	cmpl	(%rsp), %eax
	jne	55f
	cmpl	28(%rsp), %edi
	jne	9f
	jmp	54b
55:	cmpl	4(%rsp), %eax
	jne	9f
	cmpl	20(%rsp), %edi
	jne	9f
	jmp	54b
56:	cmpl	$2, %esi
	jne	9f
	/* that it is: 16 or more? */
	xorl	%edi, %edi
	movl	24(%rsp), %eax
	call	oload
	movl	(%rsp), %eax
	call	owhere
	ENC	0x2b|W, $0, %eax
	movl	$7, %edi
	xorl	%edx, %edx
	movl	$16, %ecx
	call	oimmop
	call	jnewl
	movl	%eax, 36(%rsp)
	movl	%eax, %esi
	movl	$12, %eax
	call	jjump
	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	addl	$22, obias(%rip)
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	movl	8(%rsp), %eax
	movl	A(%r12,%rax), %eax
	movl	$7, %edi
	call	opair
	movl	12(%rsp), %eax
	testl	%eax, %eax
	je	6f
	movl	A(%r12,%rax), %eax
	movl	$6, %edi
	call	opair
6:	movl	(%rsp), %eax
	movl	$RDX, %edi
	call	opair
	movl	24(%rsp), %eax
	movl	$RCX, %edi
	call	opair
	movl	4(%rsp), %eax
	movl	$8, %edi
	call	opair
	call	omoves
	cmpl	$0, 12(%rsp)
	jne	61f
	EM	0x31,0xf6
61:	leaq	nat_dot(%rip), %rdi
	cmpl	$1, 40(%rsp)
	jb	63f
	je	62f
	EM	0x40,0xb6,0x01			/* mov sil,1 */
62:	leaq	nat_most(%rip), %rdi
63:	call	jcallq
	subl	$22, obias(%rip)
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	4(%rsp), %eax
	movl	RG(%r12,%rax), %edi
	xorl	%esi, %esi
	call	omov
	movl	(%rsp), %eax
	movl	RG(%r12,%rax), %edi
	movl	$RDX, %esi
	call	omov
	movl	36(%rsp), %edi
	call	jhere
9:	OUT	56
8:	cmpl	$O_BOUND, %ecx			/* is the index r14 (of a BOUND) or r15 that of the others? the first one says which it is */
	movl	%r15d, %eax
	cmove	%r14d, %eax
	cmpl	Q8(%rsp), %eax
	je	81f
	cmpl	Q8+4(%rsp), %eax
	jne	81f
	cmpl	$0, Q8+8(%rsp)
	jne	81f
	movl	Q8(%rsp), %edx
	movl	%edx, Q8+4(%rsp)
	movl	%eax, Q8(%rsp)
	cmpl	%eax, %eax
81:	ret
	.set	Q8, 8

/* the registers that a call does not keep, to the 160 bytes at rsp (edi 0x89) or back (0x8b) */
okeeps:
	pushq	%r12
	pushq	%r14
	subq	$8, %rsp
	movl	%edi, %r12d
	xorl	%r14d, %r14d
1:	leaq	okeep1(%rip), %rcx
	movzbl	(%rcx,%r14), %esi
	leal	64(,%r14,8), %edx
	movl	%r12d, %edi
	orl	$W, %edi
	cmpl	$16, %esi
	jb	3f
	movl	$0x11|OF|F2, %edi
	cmpl	$0x89, %r12d
	je	3f
	movl	$0x10|OF|F2, %edi
3:	call	oenc
	incl	%r14d
	cmpl	$20, %r14d
	jb	1b
	addq	$8, %rsp
	popq	%r14
	popq	%r12
	ret

/* the ends that say an error */
oends:
	IN
	xorl	%ebx, %ebx
1:	cmpl	osn(%rip), %ebx
	jge	9f
	movslq	%ebx, %r12
	shlq	$4, %r12
	leaq	oS(%rip), %rax
	addq	%rax, %r12
	movl	(%r12), %edi
	call	jhere
	cmpl	$3, 12(%r12)
	je	3f
	cmpb	$4, 12(%r12)
	je	41f
	cmpb	$5, 12(%r12)
	je	51f
4:	movl	4(%r12), %edi
	movl	8(%r12), %esi
	call	olines
	call	oline13
	EM	0xe9
	movl	12(%r12), %eax
	leaq	nat_ovf_c(%rip), %rdi
	testl	%eax, %eax
	je	2f
	leaq	nat_div0_c(%rip), %rdi
	cmpl	$1, %eax
	je	2f
	leaq	nat_null_c(%rip), %rdi
	cmpb	$4, %al
	jne	2f
	leaq	nat_getout_c(%rip), %rdi
2:	call	jrel
21:	incl	%ebx
	jmp	1b
9:	call	osites
	OUT
51:	movl	12(%r12), %r13d			/* there is no room: with all registers kept, and back */
	shrl	$8, %r13d
	leaq	oV(%rip), %rax
	addq	%rax, %r13
	movl	IM(%r13), %eax			/* its variable says how many there are */
	call	owhere
	cmpl	$16, %eax
	jae	511f
	movl	%eax, %r14d
	movl	A(%r13), %eax
	call	oat
	movl	$0x89, %edi
	movl	%r14d, %esi
	call	omem
511:	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	addl	$22, obias(%rip)
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	movl	A(%r13), %eax
	movl	$7, %edi
	call	opair
	movl	B(%r13), %eax
	movl	$6, %edi
	call	opair
	call	omoves
	leaq	nat_pushi(%rip), %rdi
	testb	$F_FLO, FL(%r13)
	je	54f
	leaq	nat_pushf(%rip), %rdi
54:	call	jcallq
	subl	$22, obias(%rip)
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	IM(%r13), %eax			/* and how many there are now */
	call	owhere
	cmpl	$16, %eax
	jae	57f
	movl	%eax, %r14d
	movl	A(%r13), %eax
	call	oat
	movl	$0x63|W, %edi
	movl	%r14d, %esi
	call	omem
57:	movl	8(%r12), %esi
	movl	$-1, %eax
	call	jjump
	jmp	21b
	.section .rodata
okeep1:	.byte	6,7,8,9,10,11,18,19,20,21,22,23,24,25,26,27,28,29,30,31
	.text
41:	movl	$RAX, otemp(%rip)		/* which one was asked, and how many there are */
	movl	$0, opn(%rip)
	movl	12(%r12), %r13d
	shrl	$8, %r13d
	leaq	oV(%rip), %r9
	movl	A(%r9,%r13), %eax
	movl	$7, %edi
	call	opair
	leaq	oV(%rip), %r9
	movl	B(%r9,%r13), %eax
	movl	$6, %edi
	call	opair
	call	omoves
	jmp	4b
3:	leaq	oV(%rip), %r13			/* the arguments, and the usual way in */
	movl	4(%r12), %eax
	addq	%rax, %r13
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	xorl	%r14d, %r14d
31:	cmpl	B(%r13), %r14d
	jge	32f
	leaq	oargs(%rip), %rcx
	movzbl	(%rcx,%r14), %edi
	movl	A(%r13), %eax
	addl	%r14d, %eax
	leaq	oA(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	call	opair
	incl	%r14d
	jmp	31b
32:	call	omoves
	movq	obase0(%rip), %rdi
	call	jcallq
	call	oout
	jmp	21b

/* the constants that do not go in an instruction: before the code */
opool:
	IN
	movq	jp(%rip), %rax
	addq	$7, %rax
	andq	$-8, %rax
	movq	%rax, jp(%rip)
	leaq	oV(%rip), %rbp
	leaq	oC(%rip), %r12
	xorl	%ebx, %ebx
1:	cmpl	ocn(%rip), %ebx
	jge	9f
	movl	(%r12,%rbx,4), %eax
	incl	%ebx
	testb	$F_LIVE, FL(%rbp,%rax)
	je	1b
	movq	jp(%rip), %r11
	movl	%r11d, RG(%rbp,%rax)
	movq	IM(%rbp,%rax), %rcx
	cmpb	$O_CONST, (%rbp,%rax)
	jne	2f
	movslq	%ecx, %rdx
	cmpq	%rcx, %rdx
	jne	2f
	movl	$-1, RG(%rbp,%rax)
	jmp	1b
2:	movq	%rcx, (%r11)
	addq	$8, jp(%rip)
	jmp	1b
9:	OUT

/* the limit of calls may be near: to the label esi, or to obase0 when it is 0. ecx how many lines more than r13 */
onear:
	pushq	%rsi
	testl	%ecx, %ecx
	jne	1f
	EM	0x44,0x3b,0x2c,0x25		/* cmp r13d,[nat_lim] */
	jmp	2f
1:	pushq	%rcx
	EM	0x41,0x8d,0x45			/* lea eax,[r13+..]; cmp eax,[nat_lim] */
	popq	%rax
	shll	$2, %eax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	incq	jp(%rip)
	EM	0x3b,0x04,0x25
2:	leaq	nat_lim(%rip), %rax
	call	je4
	popq	%rsi
	testl	%esi, %esi
	je	3f
	movl	$3, %eax
	jmp	jjump
3:	EM	0x0f,0x83
	movq	obase0(%rip), %rdi
	jmp	jrel

/* ---- in and out ---------------------------------------------------------------------------------------------------------------------------- */

oinit:						/* nothing is known */
	movl	$128, on(%rip)
	movl	$64, otail(%rip)
	leaq	oV(%rip), %rax
	movl	$0, 64(%rax)
	movl	$0, 64+NX(%rax)
	movl	$32, ojn(%rip)
	movl	$24, oln(%rip)
	movl	$20, omn(%rip)
	movl	$12, oin(%rip)
	leaq	oL(%rip), %rax
	movl	$0, 8(%rax)
	xorl	%eax, %eax
	movl	%eax, odep(%rip)
	movl	%eax, odead(%rip)
	movl	%eax, oan(%rip)
	movl	%eax, oavn(%rip)
	movl	%eax, oun(%rip)
	movl	%eax, ocn(%rip)
	movl	%eax, osn(%rip)
	movl	%eax, osin(%rip)
	movl	%eax, olsn(%rip)
	movl	%eax, olvl(%rip)
	movl	%eax, oretj(%rip)
	movl	%eax, obrk(%rip)
	movl	%eax, ocon(%rip)
	movl	%eax, oplain(%rip)
	movl	%eax, odmax(%rip)
	movl	%eax, ocalls(%rip)
	movl	%eax, oguard(%rip)
	movl	%eax, obase(%rip)
	movl	%eax, oold(%rip)
	movl	%eax, other(%rip)
	movl	%eax, onlists(%rip)
	movl	%eax, obgn(%rip)
	movq	%rax, onosel(%rip)
	movl	jn(%rip), %ecx
	movl	%ecx, onv(%rip)
	movl	$0, oenv(%rip)
	movl	$ONV+4, oenx(%rip)
	leaq	oEn(%rip), %rdi
	movl	$ONV+4, %ecx
	rep stosl
	cmpl	$0, opt_fma(%rip)
	jne	1f
	movl	$2, opt_fma(%rip)
	pushq	%rbx
	movl	$1, %eax
	xorl	%ecx, %ecx
	cpuid
	popq	%rbx
	btl	$12, %ecx			/* FMA, and the system keeps the registers of AVX */
	jnc	1f
	btl	$27, %ecx
	jnc	1f
	xorl	%ecx, %ecx
	xgetbv
	andl	$6, %eax
	cmpl	$6, %eax
	jne	1f
	movl	$1, opt_fma(%rip)
1:	ret

ovars:						/* the names as they were (edi 1), or keep them (0) */
	leaq	jv(%rip), %rsi
	leaq	oJv(%rip), %rdx
	movl	oJn(%rip), %ecx
	testl	%edi, %edi
	jne	1f
	movl	jn(%rip), %ecx
	movl	%ecx, oJn(%rip)
	movq	jfn(%rip), %rax
	movq	%rax, oJf(%rip)
	movq	chk_mod(%rip), %rax
	movq	%rax, oJm(%rip)
	movq	%rdx, %rdi
	jmp	2f
1:	movl	%ecx, jn(%rip)
	movq	oJf(%rip), %rax
	movq	%rax, jfn(%rip)
	movq	oJm(%rip), %rax
	movq	%rax, chk_mod(%rip)
	movq	%rsi, %rdi
	movq	%rdx, %rsi
2:	shll	$2, %ecx
	rep movsq
	ret
	.bss
	.balign	8
oJv:	.skip	32*ONV+32
oJf:	.skip	8
oJm:	.skip	8
oJp:	.skip	8
oJn:	.skip	4
oJx:	.skip	4				/* jfix jlab as they were */
oJl:	.skip	4
oJi:	.skip	4
otry:	.skip	4
onneg:	.skip	4
onold:	.skip	4				/* the usual loop is needed too */
ogrow:	.skip	64				/* of each variable: how the loop writes it (owrs) */
	.balign	8
ogh:	.skip	8*64				/* and what it may not be more than, asked before it; 2^63-1 nobody asks */
oloopy:	.skip	4
oflc:	.skip	4
	.globl	opt_elem
opt_elem: .skip	4				/* what is in the lists of this loop: 1 Int, 4 Float; 0 it has none */
olists:	.skip	4
onlists: .skip	4
obgn:	.skip	4
obg:	.skip	8*16				/* before the loop: this one is no more than that one */
orl:	.skip	64				/* of each variable: 1 it is a number  2 a list  4 what it is was not known  8 a list that grows */
olp:	.skip	4*64				/* of a list: its numbers, and how many */
olc:	.skip	4*64
	.balign	16
opk:	.skip	16*16				/* the same, when the loop begins */
	.balign	8
onosel:	.skip	8
ogn:	.skip	4
	.set	OGS, 24*250
oG:	.skip	OGS				/* guesses: 0 the loop  8 its variable  12 what failed: 1 it was not always from 0 on, 2 it had no end; 4 it has one  16 which */
	.text

/* the variable r12, a list, as two steps: where its numbers are, and how many */
oplist:
	pushq	%rbx
	incl	onlists(%rip)
	cmpl	$15, onlists(%rip)
	ja	ono
	movl	$1, %ebx
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%r12)
	je	1f
	movl	$3, %ebx			/* one that grows: where its variable is */
1:	movl	$O_PARAM, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	%r12d, IM(%r9,%rax)
	movl	%ebx, IM+4(%r9,%rax)
	call	oadd
	movl	otail(%rip), %eax
	leaq	olp(%rip), %rcx
	cmpl	$2, %ebx
	jne	2f
	leaq	olc(%rip), %rcx
	leaq	oV(%rip), %r9
	movq	$0, LO(%r9,%rax)
	movl	$0x7fffffff, %edx
	movq	%rdx, HI(%r9,%rax)
2:	movl	%eax, (%rcx,%r12,4)
	incl	%ebx
	cmpl	$2, %ebx
	jbe	1b
	cmpl	$4, %ebx
	jne	3f
	movl	$O_PARAM, %edi			/* and how many it has */
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	%r12d, IM(%r9,%rax)
	movl	%ebx, IM+4(%r9,%rax)
	call	oadd
	movl	otail(%rip), %eax
	leaq	olc(%rip), %rcx
	movl	%eax, (%rcx,%r12,4)
3:	popq	%rbx
	ret

/* the variable eax of who asks is a step now: its number is edx */
oparam:	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%eax, %ebx
	movslq	%eax, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	xorl	%edi, %edi
	cmpl	$4, 8(%rdx,%rcx)
	jne	1f
	movl	$0x100, %edi
1:	orl	$O_PARAM, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r12d
	call	oadd
	leaq	oV(%rip), %r9
	movq	%rbx, IM(%r9,%r12)
	leaq	oEn(%rip), %r8
	movl	%r12d, 4(%r8,%rbx,4)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* does the function give the variable edi a number of the program that is not below 0, and none that is? > eax */
oliteral:
	pushq	%rbx
	movl	%edi, %ebx
	movq	jfn(%rip), %rdi
	movl	88(%rdi), %esi
	movq	80(%rdi), %rdi
	xorl	%eax, %eax
	call	olits
	cmpl	$1, %eax
	sete	%al
	movzbl	%al, %eax
	popq	%rbx
	ret
olits:						/* rdi statements, esi how many, ebx the variable; eax 1 one that is not, 2 one that is */
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movl	%eax, %r15d
	movq	%rdi, %r12
	movl	%esi, %r13d
1:	decl	%r13d
	js	9f
	movl	(%r12), %eax
	cmpl	$1, %eax
	je	2f
	cmpl	$2, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$7, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
8:	subq	$-128, %r12
	jmp	1b
9:	movl	%r15d, %eax
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	ret
2:	movq	8(%r12), %rdi
	call	jslot
	cmpl	%eax, %ebx
	jne	8b
	movq	16(%r12), %rdi
	movl	(%rdi), %eax
	testl	%eax, %eax
	jne	21f
	movl	$1, %ecx
	cmpq	$0, 8(%rdi)
	jns	22f
	incl	%ecx
22:	orl	%ecx, %r15d
	jmp	8b
21:	cmpl	$4, %eax			/* 0 - 5 */
	jne	8b
	cmpb	$'-', 64(%rdi)
	jne	8b
	movq	48(%rdi), %rdi
	cmpl	$0, (%rdi)
	jne	8b
	orl	$2, %r15d
	jmp	8b
4:	movq	48(%r12), %rdi
	movl	56(%r12), %esi
	testq	%rdi, %rdi
	je	41f
	movl	%r15d, %eax
	call	olits
	movl	%eax, %r15d
41:	movq	32(%r12), %rdi
	movl	40(%r12), %esi
	jmp	7f
5:	movq	64(%r12), %rdi
	movl	72(%r12), %esi
7:	movl	%r15d, %eax
	call	olits
	movl	%eax, %r15d
	jmp	8b
6:	movslq	104(%r12), %r14
61:	decq	%r14
	js	8b
	movq	88(%r12), %rdx
	movq	(%rdx,%r14,8), %rdi
	movq	96(%r12), %rdx
	movl	(%rdx,%r14,4), %esi
	movl	%r15d, %eax
	call	olits
	movl	%eax, %r15d
	jmp	61b

/* what the variables of a loop are: numbers, or lists of which it only asks. rdi statements, esi how many */
orole:
	IN
	movq	%rdi, %rbx
	movl	%esi, %r12d
1:	decl	%r12d
	js	9f
	movl	(%rbx), %eax
	cmpl	$2, %eax
	ja	3f
	testl	%eax, %eax
	je	2f
	movq	8(%rbx), %rdi			/* xs = push(xs, e) */
	call	jslot
	cmpl	$ONV, %eax
	jae	ono
	movl	%eax, %esi
	movq	16(%rbx), %rdi
	call	jpackable
	cmpl	$2, %eax
	jne	22f
	movq	8(%rbx), %rdi
	movl	$8, %esi
	call	oroles
	incl	olists(%rip)
	movq	16(%rbx), %rax
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
	call	orolex
	jmp	8f
22:	movq	8(%rbx), %rdi
	movl	$1, %esi
	call	oroles
2:	movq	16(%rbx), %rdi
	call	orolex
8:	subq	$-128, %rbx
	jmp	1b
9:	OUT
3:	cmpl	$3, %eax
	je	2b
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$7, %eax
	jne	8b
	movq	120(%rbx), %rdi
	movl	$1, %r13d
	call	jrange
	testl	%eax, %eax
	jne	32f
	movq	120(%rbx), %rdi			/* range(a,b), also when nobody knows that a and b are whole numbers */
	cmpl	$3, (%rdi)
	jne	31f
	cmpl	$2, 40(%rdi)
	jne	ono
	movq	24(%rdi), %rdi
	leaq	jk_range(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	ono
	jmp	ono				/* its loop is another one in jit.S */
31:	cmpl	$2, (%rdi)
	jne	ono
	movl	opt_elem(%rip), %r13d
	movq	16(%rdi), %rdi
	movl	$2, %esi
	call	oroles
	jmp	33f
32:	movq	120(%rbx), %rdi
	call	orolex
33:	movq	%rbx, %rdi
	call	jloopv
	cmpl	$ONV, %eax
	jae	ono
	movslq	%eax, %r14
	leaq	orl(%rip), %rcx
	orb	$1, (%rcx,%r14)
	shlq	$5, %r14
	leaq	jv(%rip), %rcx
	addq	%rcx, %r14
	movl	%r13d, 8(%r14)
	orl	$2, 12(%r14)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	orole
	andl	$-3, 12(%r14)
	jmp	8b
4:	movq	24(%rbx), %rdi
	call	orolex
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	orole
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	testq	%rdi, %rdi
	je	8b
	call	orole
	jmp	8b
5:	movq	24(%rbx), %rdi
	call	orolex
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	orole
	jmp	8b
6:	movq	24(%rbx), %rdi
	call	orolex
	movslq	104(%rbx), %r13
61:	decq	%r13
	js	8b
	movq	88(%rbx), %rdx
	movq	(%rdx,%r13,8), %rdi
	movq	96(%rbx), %rdx
	movl	(%rdx,%r13,4), %esi
	call	orole
	jmp	61b
oroles:						/* the variable called rdi is esi */
	pushq	%rsi
	call	jslot
	popq	%rsi
	cmpl	$ONV, %eax
	jae	ono
	leaq	orl(%rip), %rcx
	orb	%sil, (%rcx,%rax)
	movslq	%eax, %rdx
	shlq	$5, %rdx
	leaq	jv(%rip), %rcx
	incl	24(%rcx,%rdx)
	cmpl	$2, %esi
	jne	1f
	incl	olists(%rip)
1:	ret
orolex:						/* the expression rdi */
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	cmpl	$8, %eax
	je	9f
	cmpl	$9, %eax
	je	9f
	cmpl	$2, %eax
	je	2f
	cmpl	$4, %eax
	je	4f
	cmpl	$5, %eax
	je	4f
	cmpl	$3, %eax
	jne	ono
	xorl	%r12d, %r12d
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	ono
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	3f
	movq	24(%rbx), %rdi
	call	jkit
	cmpl	$4, %eax
	je	31f
	cmpl	$5, %eax
	jne	3f
31:	cmpl	$0, 40(%rbx)
	jle	ono
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	ono
	movq	16(%rdi), %rdi
	movl	$2, %esi
	call	oroles
	incl	%r12d
3:	cmpl	40(%rbx), %r12d
	jge	9f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	orolex
	incl	%r12d
	jmp	3b
2:	movq	16(%rbx), %rdi
	movl	$1, %esi
	call	oroles
	jmp	9f
4:	movq	48(%rbx), %rdi
	call	orolex
	movq	56(%rbx), %rdi
	call	orolex
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* what kind of number the statements rdi, esi of them, give first to the variable ebx > eax, 0 they do not say */
ohint:
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movl	%esi, %r13d
1:	xorl	%eax, %eax
	decl	%r13d
	js	9f
	movl	(%r12), %ecx
	cmpl	$1, %ecx
	je	2f
	cmpl	$2, %ecx
	je	2f
	cmpl	$4, %ecx
	je	4f
	cmpl	$5, %ecx
	je	5f
	cmpl	$7, %ecx
	je	5f
	cmpl	$6, %ecx
	je	6f
8:	subq	$-128, %r12
	jmp	1b
9:	popq	%r14
	popq	%r13
	popq	%r12
	ret
2:	movq	8(%r12), %rdi
	call	jslot
	cmpl	%eax, %ebx
	jne	8b
	movq	16(%r12), %rdi
	call	jt
	cmpl	$1, %eax
	je	9b
	cmpl	$3, %eax
	je	9b
	cmpl	$4, %eax
	je	9b
	jmp	8b
4:	movq	48(%r12), %rdi
	movl	56(%r12), %esi
	testq	%rdi, %rdi
	je	41f
	call	ohint
	testl	%eax, %eax
	jne	9b
41:	movq	32(%r12), %rdi
	movl	40(%r12), %esi
	jmp	7f
5:	movq	64(%r12), %rdi
	movl	72(%r12), %esi
7:	call	ohint
	testl	%eax, %eax
	jne	9b
	jmp	8b
6:	movslq	104(%r12), %r14
61:	decq	%r14
	js	8b
	movq	88(%r12), %rdx
	movq	(%rdx,%r14,8), %rdi
	movq	96(%r12), %rdx
	movl	(%rdx,%r14,4), %esi
	call	ohint
	testl	%eax, %eax
	jne	9b
	jmp	61b
/* and then what kind of number each is, supposing that lists have opt_elem in them */
okinds:
	IN
	leaq	orl(%rip), %rdi
	xorl	%eax, %eax
	movl	$8, %ecx
	rep stosq
	movl	$0, olists(%rip)
	movq	oroot(%rip), %rdi
	movl	$1, %esi
	call	orole
	xorl	%ebx, %ebx
	leaq	jv(%rip), %r12
	leaq	orl(%rip), %r13
1:	cmpl	jn(%rip), %ebx
	jge	3f
	movzbl	(%r13,%rbx), %eax
	testl	$10, %eax
	je	11f
	testl	$1, %eax
	jne	ono
	testl	$8, %eax
	je	12f
	leaq	jpk(%rip), %rcx
	cmpb	$0, (%rcx,%rbx)
	je	ono
12:	cmpl	$6, 8(%r12)
	jne	ono
	testl	$1, 12(%r12)
	je	ono
	movl	$8, 8(%r12)
	jmp	2f
11:	cmpl	$1, %eax
	jne	2f
	cmpl	$6, 8(%r12)
	jne	2f
	orb	$4, (%r13,%rbx)
	movl	$7, 8(%r12)
	movq	jfn(%rip), %rax			/* what it gets first in the function, if that says it */
	movq	80(%rax), %rdi
	movl	88(%rax), %esi
	call	ohint
	testl	%eax, %eax
	je	2f
	movl	%eax, 8(%r12)
2:	addq	$32, %r12
	incl	%ebx
	jmp	1b
3:	movl	$1, jpass(%rip)
4:	movl	$0, jchg(%rip)
	movq	oroot(%rip), %rdi
	movl	$1, %esi
	call	jwalk
	cmpl	$0, jchg(%rip)
	jne	4b
	leaq	jv(%rip), %r12			/* who is only read, and nobody knows */
	movl	jn(%rip), %ebx
	xorl	%edx, %edx
5:	decl	%ebx
	js	7f
	cmpl	$7, 8(%r12)
	jne	6f
	movl	$1, 8(%r12)
	incl	%edx
6:	addq	$32, %r12
	jmp	5b
7:	testl	%edx, %edx
	jne	4b
	OUT

/* the function rdi, that has code by jit.S at rsi: another way in > rax, 0 when it cannot be */
	.globl	opt_fn
	.type	opt_fn, @function
opt_fn:
	xorl	%eax, %eax
	cmpl	$ONV, jn(%rip)
	ja	1f
	movq	%rdi, oroot(%rip)
	movq	%rsi, obase0(%rip)
	movl	$0, oreg(%rip)
	jmp	ostart
1:	ret

/* the loop rdi, in the function being made > eax 0 it cannot be  1 done  2 done, and the usual one has to follow, before the label edx */
	.globl	opt_loop
	.type	opt_loop, @function
opt_loop:
	xorl	%eax, %eax
	cmpl	$ONV, jn(%rip)
	ja	1f
	movq	%rdi, oroot(%rip)
	movl	$1, oreg(%rip)
	jmp	ostart
1:	ret

ostart:
	IN
	movq	%rsp, osp(%rip)
	movq	jsp(%rip), %rax
	movq	%rax, (%rsp)
	movq	jp(%rip), %rax
	movq	%rax, oJp(%rip)
	movl	jfix(%rip), %eax
	movl	%eax, oJx(%rip)
	movl	jlab(%rip), %eax
	movl	%eax, oJl(%rip)
	movl	jline(%rip), %eax
	movl	%eax, oJi(%rip)
	movl	$1, opt_on(%rip)
	movl	$30, otry(%rip)
	movl	$0, ogn(%rip)
	movl	oreg(%rip), %eax
	movl	%eax, opt_elem(%rip)
	movl	$0, olists(%rip)
	xorl	%edi, %edi
	call	ovars
	jmp	2f
ogiven:						/* rsp is as it was; eax 1: again */
	movl	%eax, %ebx
	movl	$1, %edi
	call	ovars
	movq	oJp(%rip), %rax
	movq	%rax, jp(%rip)
	movl	oJx(%rip), %eax
	movl	%eax, jfix(%rip)
	movl	oJl(%rip), %eax
	movl	%eax, jlab(%rip)
	xorl	%eax, %eax
	testl	%ebx, %ebx
	je	8f
	decl	otry(%rip)
	je	8f
2:	call	oinit
	cmpl	$0, oreg(%rip)
	jne	5f
	/* a function */
	movq	oroot(%rip), %rbx
	xorl	%r12d, %r12d
3:	cmpl	32(%rbx), %r12d
	jge	4f
	movl	%r12d, %eax
	call	oparam
	incl	%r12d
	jmp	3b
4:	call	ohead
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	osts
	cmpl	$0, odead(%rip)
	jne	41f
	cmpl	$0, 36(%rbx)
	jne	ono
	xorl	%esi, %esi
	call	oret
41:	cmpl	$0, other(%rip)
	je	411f
	movl	$O_END, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r12d
	call	oadd
	movslq	olsn(%rip), %rax
	incl	olsn(%rip)
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	other(%rip), %edx
	movl	%edx, (%rcx,%rax)
	movl	%r12d, 4(%rcx,%rax)
411:	call	opasses
	movl	onsp(%rip), %eax
	leal	64(,%rax,8), %eax
	movl	%eax, o13(%rip)
	cmpl	$0, other(%rip)
	je	412f
	incl	onsp(%rip)
412:
	call	opool
	movq	jp(%rip), %rax			/* at 16 */
	addq	$15, %rax
	andq	$-16, %rax
	movq	%rax, jp(%rip)
	movq	%rax, oself(%rip)
	call	oremember
	cmpl	$0, other(%rip)
	jne	411f
	movl	odmax(%rip), %ecx
	xorl	%esi, %esi
	call	onear
411:
	movl	$1, obase(%rip)			/* r13 stays at the line of who called: ours is the next one */
42:	call	oenter
	cmpl	$0, other(%rip)
	je	421f
	ENC	0x89|W, $13, o13(%rip)
421:
	movl	$0, opn(%rip)			/* the arguments, to where they are wanted */
	movl	$RAX, otemp(%rip)
	leaq	oV(%rip), %r13
	movl	NX+64(%r13), %ebx
43:	cmpb	$O_PARAM, (%r13,%rbx)
	jne	44f
	movl	RG(%r13,%rbx), %edi
	movq	IM(%r13,%rbx), %rcx
	leaq	oargs(%rip), %rdx
	movzbl	(%rdx,%rcx), %eax
	call	opair1
	movl	NX(%r13,%rbx), %ebx
	jmp	43b
44:	call	omoves
	call	ocode
	call	oends
	movq	oself(%rip), %rax
	jmp	8f
	/* a loop */
5:	leaq	jv(%rip), %rcx
	movl	jn(%rip), %edx
51:	decl	%edx
	js	52f
	movl	$0, 24(%rcx)
	addq	$32, %rcx
	jmp	51b
52:	call	okinds
	movq	oroot(%rip), %rax		/* who only grows in it */
	movq	64(%rax), %rdi
	movl	72(%rax), %esi
	leaq	ogrow(%rip), %rdx
	movq	$0, (%rdx)
	movq	$0, 8(%rdx)
	movq	$0, 16(%rdx)
	movq	$0, 24(%rdx)
	movq	$0, 32(%rdx)
	movq	$0, 40(%rdx)
	movq	$0, 48(%rdx)
	movq	$0, 56(%rdx)
	call	owrs
	movl	$0, onneg(%rip)
	movl	$0, onold(%rip)
	xorl	%r12d, %r12d
53:	cmpl	jn(%rip), %r12d
	jge	55f
	movslq	%r12d, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	addq	%rdx, %rcx
	cmpl	$0, 24(%rcx)
	je	54f
	movl	8(%rcx), %eax
	cmpl	$8, %eax
	jne	530f
	call	oplist
	jmp	54f
530:
	cmpl	$1, %eax
	je	531f
	cmpl	$3, %eax
	je	531f
	cmpl	$4, %eax
	jne	ono
531:	testl	$1, 12(%rcx)
	je	54f
	movl	%r12d, %eax
	call	oparam
	leaq	oEn(%rip), %r8			/* it is asked before the loop that it is not below 0, and not above what is supposed */
	movl	4(%r8,%r12,4), %ebx
	leaq	ogrow(%rip), %rcx
	movzbl	(%rcx,%r12), %r13d
	movb	$0, (%rcx,%r12)
	leaq	ogh(%rip), %rcx
	MX	%rax
	movq	%rax, (%rcx,%r12,8)
	leaq	oV(%rip), %r9
	cmpb	$0, TY(%r9,%rbx)
	jne	54f
	testl	%r13d, %r13d
	je	54f
	movl	%r12d, %edi
	call	oliteral
	testl	%eax, %eax
	je	54f
	movq	oroot(%rip), %rdi
	movl	%r12d, %esi
	call	oguess
	cmpl	$5, %r13d
	je	541f
	cmpl	$2, otry(%rip)
	jbe	54f
	testl	$1, 12(%rcx)
	jne	542f
541:	leaq	oV(%rip), %r9
	movq	$0, LO(%r9,%rbx)
	leaq	ogrow(%rip), %rdx
	orb	$1, (%rdx,%r12)
	incl	onneg(%rip)
542:	testl	$4, 12(%rcx)
	je	54f
	movq	16(%rcx), %rax
	movslq	%eax, %rdx
	cmpq	%rax, %rdx
	jne	54f
	cmpl	$2, otry(%rip)
	jbe	54f
	leaq	oV(%rip), %r9
	movq	%rax, HI(%r9,%rbx)
	leaq	ogh(%rip), %rdx
	movq	%rax, (%rdx,%r12,8)
	leaq	ogrow(%rip), %rdx
	orb	$2, (%rdx,%r12)
	incl	onneg(%rip)
54:	incl	%r12d
	jmp	53b
55:	movl	$1, oguard(%rip)
	movq	oroot(%rip), %rdi
	movl	4(%rdi), %eax
	movl	%eax, jline(%rip)
	call	oloop
	call	opasses
	call	jnewl
	movl	%eax, oend(%rip)
	call	jnewl				/* the constants are jumped over: there are few */
	movl	%eax, %r14d
	call	jnewl
	movl	%eax, oold(%rip)
	movl	odmax(%rip), %r15d
	testl	%r15d, %r15d
	je	56f
	leal	-1(%r15), %ecx
	movl	%eax, %esi
	call	onear
56:	call	okindsq
	cmpl	$0, onneg(%rip)
	je	562f
	incl	%r15d				/* the usual one is needed too */
	xorl	%ebx, %ebx
561:	leaq	ogrow(%rip), %rcx
	testb	$1, (%rcx,%rbx)
	je	564f
	xorl	%ecx, %ecx
	movl	$12, %r12d
	call	565f
564:	leaq	ogrow(%rip), %rcx
	testb	$2, (%rcx,%rbx)
	je	563f
	leaq	ogh(%rip), %rcx
	movl	(%rcx,%rbx,8), %ecx
	movl	$15, %r12d
	call	565f
	jmp	563f
565:	subq	$8, %rsp			/* cmpq $ecx, its place; the usual loop when it is */
	movl	%ecx, (%rsp)
	movl	$0x81|W, %edi
	movl	$7, %esi
	movl	$12, %ecx
	movl	$-1, %edx
	imull	$48, %ebx, %r8d
	addl	$16, %r8d
	call	omem
	movl	(%rsp), %eax
	call	je4
	movl	oold(%rip), %esi
	movl	%r12d, %eax
	call	jjump
	addq	$8, %rsp
	ret
563:	incl	%ebx
	cmpl	jn(%rip), %ebx
	jl	561b
562:	cmpl	$0, ocn(%rip)
	je	57f
	movl	%r14d, %esi
	movl	$-1, %eax
	call	jjump
	call	opool
57:	movl	%r14d, %edi
	call	jhere
	movl	$0, obase(%rip)
	call	olistsq
	call	oenter
	leaq	oV(%rip), %r13			/* its variables, to where they are wanted. The one that goes to r12 is the last */
	movl	NX+64(%r13), %ebx
	xorl	%r14d, %r14d
58:	cmpb	$O_PARAM, (%r13,%rbx)
	jne	59f
	movl	IM+4(%r13,%rbx), %eax
	testl	%eax, %eax
	je	580f
	cmpl	$-1, RG(%r13,%rbx)		/* a list: from opk */
	je	584f
	cmpl	$4, %eax
	jne	589f
	imull	$48, IM(%r13,%rbx), %r8d	/* how many a list that grows has: movslq */
	addl	$40, %r8d
	movl	$0x63|W, %edi
	movl	RG(%r13,%rbx), %esi
	cmpl	$12, %esi
	jne	581f
	movl	%r8d, %r14d
	orl	$0x20000000, %r14d
	jmp	584f
589:	cmpl	$3, %eax
	jne	586f
	imull	$48, IM(%r13,%rbx), %r8d	/* where its variable is: lea */
	addl	$8, %r8d
	movl	RG(%r13,%rbx), %esi
	cmpl	$12, %esi
	jne	587f
	movl	%r8d, %r14d
	orl	$0x40000000, %r14d
	jmp	584f
587:	cmpl	$32, %esi
	jb	588f
	xorl	%esi, %esi
588:	movl	$12, %ecx
	movl	$-1, %edx
	movl	$0x8d|W, %edi
	call	omem
	movl	RG(%r13,%rbx), %edi
	cmpl	$32, %edi
	jb	584f
	xorl	%esi, %esi
	call	omov
	jmp	584f
586:	movl	IM(%r13,%rbx), %ecx
	call	opkof
	movl	%eax, %r12d
	xorl	%edi, %edi
	cmpl	$32, RG(%r13,%rbx)
	jae	585f
	movl	RG(%r13,%rbx), %edi
	cmpl	$12, %edi
	jne	585f
	movl	%r12d, %r14d
	orl	$0x80000000, %r14d
	jmp	584f
585:	movl	%edi, %esi
	movl	%r12d, %edx
	movl	$0x8b|W, %edi
	pushq	%rsi
	pushq	%rsi
	call	oenc
	popq	%rsi
	popq	%rsi
	movl	RG(%r13,%rbx), %edi
	cmpl	$32, %edi
	jb	584f
	call	omov
	jmp	584f
580:
	imull	$48, IM(%r13,%rbx), %r8d
	addl	$16, %r8d
	movl	RG(%r13,%rbx), %esi
	cmpl	$12, %esi
	jne	5811f
	movl	%r8d, %r14d
	jmp	584f
5811:	movl	$0x8b|W, %edi
581:	cmpl	$16, %esi
	jb	583f
	cmpl	$32, %esi
	jae	582f
	movl	$0x10|OF|F2, %edi
	jmp	583f
582:	xorl	%esi, %esi
583:	movl	$12, %ecx
	movl	$-1, %edx
	call	omem
	movl	RG(%r13,%rbx), %edi
	cmpl	$32, %edi
	jb	584f
	xorl	%esi, %esi
	call	omov
584:	movl	NX(%r13,%rbx), %ebx
	jmp	58b
59:	testl	%r14d, %r14d
	je	591f
	jns	592f
	andl	$0x7fffffff, %r14d
	ENC	0x8b|W, $12, %r14d
	jmp	591f
592:	btrl	$30, %r14d
	jnc	593f
	movl	%r14d, %r8d
	movl	$12, %esi
	movl	$12, %ecx
	movl	$-1, %edx
	movl	$0x8d|W, %edi
	call	omem
	jmp	591f
593:	movl	$0x8b|W, %edi
	btrl	$29, %r14d
	jnc	594f
	movl	$0x63|W, %edi
594:	movl	%r14d, %r8d
	movl	$12, %esi
	movl	$12, %ecx
	movl	$-1, %edx
	call	omem
591:	call	obgs
	call	ocode
	call	oends
	movl	$2, %eax
	movl	oend(%rip), %edx
	addl	onold(%rip), %r15d
	jne	7f
	movl	%edx, %edi
	call	jhere
	movl	$1, %eax
	jmp	8f
7:	movl	oold(%rip), %edi
	pushq	%rax
	pushq	%rdx
	call	jhere
	popq	%rdx
	popq	%rax
8:	cmpl	$0, oreg(%rip)			/* a loop with lists: they had no whole numbers in them, it seems; Floats? */
	je	81f
	testl	%eax, %eax
	jne	81f
	cmpl	$1, opt_elem(%rip)
	jne	81f
	cmpl	$0, olists(%rip)
	je	81f
	movl	$4, opt_elem(%rip)
	movl	$30, otry(%rip)
	movl	$0, ogn(%rip)
	jmp	2b
81:	movl	$0, opt_on(%rip)
	movl	$0, opt_elem(%rip)
	pushq	%rax				/* what it was supposed of variables is only true in it */
	pushq	%rdx
	movl	$1, %edi
	call	ovars
	popq	%rdx
	popq	%rax
	movq	(%rsp), %rcx
	movq	%rcx, jsp(%rip)
	movl	oJi(%rip), %ecx
	movl	%ecx, jline(%rip)
	movl	$-1, jlined(%rip)
	OUT

/* A function that only computes, of up to three whole numbers, and that calls itself from more than one place, is asked the same many
 * times: it keeps its last answers. When that does not help (4096 more questions that were new than answers that were known, 16 for each)
 * it stops. The code of it begins right after this. Nobody notices but the clock: its arguments say its answer */
oremember:
	IN
	movq	oroot(%rip), %rbx
	movl	32(%rbx), %r12d
	leal	-1(%r12), %eax
	cmpl	$2, %eax
	ja	9f
	movl	36(%rbx), %eax
	cmpl	$1, %eax
	je	1f
	cmpl	$3, %eax
	jne	9f
1:	movq	24(%rbx), %rdx
	movl	%r12d, %ecx
2:	cmpl	$4, 8(%rdx)
	je	9f
	addq	$16, %rdx
	decl	%ecx
	jne	2b
	movq	%rbx, %rdi
	call	opure
	testl	%eax, %eax
	je	9f
	movq	%rbx, %rax
	call	jindex
	cmpl	$8191, %eax
	jae	9f
	leal	1(%rax), %r13d
	leaq	oV(%rip), %rdx			/* how many calls of itself are left? */
	movl	$64, %eax
	xorl	%ecx, %ecx
3:	movl	NX(%rdx,%rax), %eax
	testl	%eax, %eax
	je	4f
	cmpb	$O_CALL, (%rdx,%rax)
	jne	3b
	cmpq	%rbx, IM(%rdx,%rax)
	jne	3b
	incl	%ecx
	jmp	3b
4:	cmpl	$2, %ecx
	jb	9f
	leaq	omissed(%rip), %r14
	leaq	(%r14,%r13,4), %r14
	movl	$0, (%r14)
	EM	0x83,0x3c,0x25			/* cmpl $0,[nat_lim]: somebody counts calls */
	leaq	nat_lim(%rip), %rax
	call	je4
	EM	0
	call	jnewl
	movl	%eax, %r15d			/* without all of this */
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	EM	0x48,0x69,0xc7,0xb1,0x79,0x37,0x1e	/* imul rax,rdi */
	cmpl	$2, %r12d
	jb	5f
	EM	0x48,0x69,0xce,0x77,0xca,0xeb,0x05,0x48,0x01,0xc8	/* imul rcx,rsi; add rax,rcx */
	jbe	5f
	EM	0x48,0x69,0xca,0x3d,0xae,0xb2,0x42,0x48,0x01,0xc8	/* rdx */
5:	EM	0x48,0x89,0xc1,0x48,0xc1,0xe9,15,0x48,0x31,0xc8		/* mov rcx,rax; shr rcx,15; xor rax,rcx */
	EM	0x25,0xff,0x1f,0,0,0xc1,0xe0,6		/* and eax,8191; shl eax,6 */
	EM	0x48,0x8d,0x88			/* lea rcx,[rax+omemo] */
	leaq	omemo(%rip), %rax
	call	je4
	EM	0x81,0x39			/* cmpl $who,[rcx] */
	movl	%r13d, %eax
	call	je4
	call	jnewl
	movl	%eax, %ebp			/* it is new */
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	EM	0x48,0x3b,0x79,8
	movl	%ebp, %esi
	movl	$5, %eax
	call	jjump
	cmpl	$2, %r12d
	jb	6f
	EM	0x48,0x3b,0x71,16
	movl	%ebp, %esi
	movl	$5, %eax
	call	jjump
	cmpl	$2, %r12d
	je	6f
	EM	0x48,0x3b,0x51,24
	movl	%ebp, %esi
	movl	$5, %eax
	call	jjump
6:	EM	0x48,0x8b,0x41,32		/* mov rax,[rcx+32]; cmpl $-2^28,[credit]; jl +8; subl $16,[credit]; ret */
	EM	0x81,0x3c,0x25
	movl	%r14d, %eax
	call	je4
	EM	0,0,0,0xf0,0x7c,8,0x83,0x2c,0x25
	movl	%r14d, %eax
	call	je4
	EM	16,0xc3
	movl	%ebp, %edi
	call	jhere
	EM	0xff,0x04,0x25			/* incl [credit]; cmpl $4096,[credit]; jg */
	movl	%r14d, %eax
	call	je4
	EM	0x81,0x3c,0x25
	movl	%r14d, %eax
	call	je4
	EM	0,0x10,0,0
	movl	%r15d, %esi
	movl	$15, %eax
	call	jjump
	EM	0x51,0x57,0x56,0x52,0x50,0xe8	/* push rcx rdi rsi rdx rax; call what comes after */
	movq	jp(%rip), %rbp
	call	je4
	EM	0x59,0x5a,0x5e,0x5f,0x59	/* pop rcx rdx rsi rdi rcx */
	EM	0xc7,0x01
	movl	%r13d, %eax
	call	je4
	EM	0x48,0x89,0x79,8,0x48,0x89,0x71,16,0x48,0x89,0x51,24,0x48,0x89,0x41,32,0xc3
	movl	%r15d, %edi
	call	jhere
	movq	jp(%rip), %rax
	subq	%rbp, %rax
	subq	$4, %rax
	movl	%eax, (%rbp)
9:	OUT

/* where the list of the variable ecx is told, eax 1 its numbers 2 how many > eax */
opkof:	pushq	%rbx
	movl	%eax, %ebx
	leaq	orl(%rip), %rdx
	xorl	%eax, %eax
	xorl	%r8d, %r8d
1:	cmpl	%ecx, %r8d
	jge	2f
	testb	$2|8, (%rdx,%r8)
	je	11f
	incl	%eax
11:	incl	%r8d
	jmp	1b
2:	shll	$4, %eax
	leal	-8(%rax,%rbx,8), %eax
	leaq	opk(%rip), %rdx
	addl	%edx, %eax
	addl	$OADDR, %eax
	popq	%rbx
	ret
/* before anything: who was supposed to be a number of some kind is one, or the usual loop */
okindsq:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	xorl	%ebx, %ebx
1:	cmpl	jn(%rip), %ebx
	jge	9f
	cmpl	$ONV, %ebx
	jge	9f
	leaq	orl(%rip), %rcx
	testb	$4, (%rcx,%rbx)
	je	2f
	movslq	%ebx, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	addq	%rcx, %rdx
	testl	$1, 12(%rdx)
	je	2f
	movl	8(%rdx), %r12d
	cmpl	$4, %r12d
	jne	11f
	incl	%r12d
11:	incl	onold(%rip)
	movl	$0x83, %edi			/* cmpl $kind, its place */
	movl	$7, %esi
	movl	$12, %ecx
	movl	$-1, %edx
	imull	$48, %ebx, %r8d
	addl	$8, %r8d
	call	omem
	movq	jp(%rip), %r11
	movb	%r12b, (%r11)
	incq	jp(%rip)
	movl	oold(%rip), %esi
	movl	$5, %eax
	call	jjump
2:	incl	%ebx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* and the numbers of each list, one after another (nat_packed) */
olistsq:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	xorl	%ebx, %ebx
1:	cmpl	jn(%rip), %ebx
	jge	9f
	cmpl	$ONV, %ebx
	jge	9f
	leaq	orl(%rip), %rcx
	testb	$2|8, (%rcx,%rbx)
	je	2f
	incl	onold(%rip)
	movl	$0x8d|W, %edi
	movl	$7, %esi
	movl	$12, %ecx
	movl	$-1, %edx
	imull	$48, %ebx, %r8d
	addl	$8, %r8d
	call	omem
	EM	0xbe
	movl	opt_elem(%rip), %eax
	call	je4
	leaq	nat_packed(%rip), %rdi
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%rbx)
	je	11f
	leaq	nat_grows(%rip), %rdi
11:	call	jcallq
	EM	0x48,0x85,0xc0
	movl	oold(%rip), %esi
	movl	$4, %eax
	call	jjump
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%rbx)
	jne	2f
	movl	%ebx, %ecx
	movl	$1, %eax
	call	opkof
	movl	%eax, %r12d
	ENC	0x89|W, $RAX, %r12d
	addl	$8, %r12d
	ENC	0x89|W, $RDX, %r12d
2:	incl	%ebx
	jmp	1b
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* is each one of obg no more than the other? The usual loop when it is not */
obgs:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	cmpl	$0, obgn(%rip)
	je	9f
	incl	onold(%rip)
	call	jnewl
	movl	%eax, %r12d
	xorl	%ebx, %ebx
1:	leaq	obg(%rip), %rcx
	movl	4(%rcx,%rbx,8), %eax		/* the length has a register, or it goes by rax */
	call	owhere
	movl	%eax, %r13d
	cmpl	$16, %eax
	jb	2f
	movl	%eax, %esi
	xorl	%edi, %edi
	call	omov
	xorl	%r13d, %r13d
2:	leaq	obg(%rip), %rcx
	movl	(%rcx,%rbx,8), %eax
	call	oimm
	jnc	3f
	movl	$7, %edi
	movl	%r13d, %edx
	call	oimmop
	jmp	4f
3:	leaq	obg(%rip), %rcx
	movl	(%rcx,%rbx,8), %eax
	call	oread
	ENC	0x3b|W, %r13d, %eax
4:	movl	%r12d, %esi
	movl	$12, %eax
	call	jjump
	incl	%ebx
	cmpl	obgn(%rip), %ebx
	jl	1b
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	%r12d, %edi
	call	jhere
	call	oleave
	movl	oold(%rip), %esi
	movl	$-1, %eax
	call	jjump
	movl	%r13d, %edi
	call	jhere
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* Who starts at no more than 2^62 and only gets 1 more at a time does not reach 2^63: that takes more than thirty years of doing nothing else.
 * Nobody asks it then. A variable of before the loop is asked once, before it */
oforever:
	IN	136				/* 0 those to look at  128 how many */
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	testb	$F_TRAP, FL(%rbp,%rbx)
	je	1b
	movl	%ebx, %eax
	call	8f
	jne	1b
	movl	A(%rbp,%rbx), %eax
	movl	%eax, (%rsp)
	movl	$1, 128(%rsp)
	xorl	%r12d, %r12d
2:	cmpl	128(%rsp), %r12d
	jge	6f
	movl	(%rsp,%r12,4), %eax
	incl	%r12d
	movabsq	$1<<62, %rcx
	movzbl	(%rbp,%rax), %edx
	cmpl	$O_CONST, %edx
	jne	3f
	cmpq	%rcx, IM(%rbp,%rax)
	jg	1b
	jmp	2b
3:	cmpq	%rcx, HI(%rbp,%rax)
	jle	2b
	cmpl	$O_PHI, %edx
	je	5f
	cmpl	$O_PARAM, %edx
	je	4f
	call	8f
	jne	1b
	movl	A(%rbp,%rax), %eax
	call	7f
	jc	1b
	jmp	2b
4:	cmpl	$0, oreg(%rip)
	je	1b
	cmpl	$0, IM+4(%rbp,%rax)
	jne	1b
	jmp	2b
5:	movl	MV(%rbp,%rax), %r13d
	leaq	oM(%rip), %r14
51:	testl	%r13d, %r13d
	je	2b
	movl	4(%r14,%r13), %eax
	call	7f
	jc	1b
	movl	12(%r14,%r13), %r13d
	jmp	51b
6:	andb	$~F_TRAP, FL(%rbp,%rbx)
	xorl	%r12d, %r12d			/* and those of before are asked */
61:	cmpl	128(%rsp), %r12d
	jge	1b
	movl	(%rsp,%r12,4), %eax
	incl	%r12d
	cmpb	$O_PARAM, (%rbp,%rax)
	jne	61b
	movabsq	$1<<62, %rcx
	cmpq	%rcx, HI(%rbp,%rax)
	jle	61b
	movl	$0x7fffffff, %ecx
	movq	%rcx, HI(%rbp,%rax)
	movslq	IM(%rbp,%rax), %rax
	leaq	ogh(%rip), %rdx
	movq	%rcx, (%rdx,%rax,8)
	leaq	ogrow(%rip), %rdx
	orb	$2, (%rdx,%rax)
	incl	onneg(%rip)
	jmp	61b
7:	xorl	%ecx, %ecx			/* eax too, once. CF there are too many */
71:	cmpl	128+8(%rsp), %ecx
	jge	72f
	cmpl	%eax, 8(%rsp,%rcx,4)
	je	73f
	incl	%ecx
	jmp	71b
72:	cmpl	$32, %ecx
	jae	74f
	movl	%eax, 8(%rsp,%rcx,4)
	incl	128+8(%rsp)
73:	clc
	ret
74:	stc
	ret
8:	movzbl	(%rbp,%rax), %edx		/* ZF is eax something and 1 more? */
	cmpl	$O_MORE, %edx
	je	81f
	cmpl	$O_ADD, %edx
	jne	81f
	movl	B(%rbp,%rax), %edx
	cmpb	$O_CONST, (%rbp,%rdx)
	jne	81f
	cmpq	$1, IM(%rbp,%rdx)
81:	ret
9:	OUT	136

opasses:
	subq	$8, %rsp
	call	oforever
	call	oalive
	call	ofuse
	call	oplaces
	call	oalloc
	addq	$8, %rsp
	ret
