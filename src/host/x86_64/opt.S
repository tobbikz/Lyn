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
	.set	OLASTS, 0x5A			/* in a call, at 84: it is for the code of osmall */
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
	.set	O_SAME, 37			/* A */
	.set	O_REM, 38			/* what is left of A/B */
	.set	O_DIV2, 39			/* A/B, and at once IM/IM+4, that O_HIGH takes right after */
	.set	O_HIGH, 40
	.set	O_LEA, 41			/* A by CC (2 3 4 5 8 9) and IM more */
	.set	O_CODE, 42			/* the letter at the byte B of the text A, that has IM bytes; CC 0 its number * 8 + how many bytes it takes  1 its number
						   2 only that byte. 0 when there is no such place; with F_BE nobody has to ask */
	.set	O_APP, 43			/* the text whose variable is at A, and that has IM bytes now, gets more at its end. CC: how much, of the text at HI
						   8 the letter number B  9 the number B in letters  10 from B up to IM+4 of the text told at HI  11 all of that text
						   12 the text HI, that is a long one */
	.set	O_FTOI, 44			/* the Float A without what goes after its point */
	.set	O_BITS, 45			/* the Float A, its bits */
	.set	O_BIT, 46			/* A and B by CC: 0 or 1 xor 2 and 3 shl 4 shr 5 shr0 (with F_TRAP B may be no number of places)  6 what is left of A/B */
	.set	O_SEL, 30			/* A when the comparison IM (in no list) is true, B otherwise */

	.set	K_STRLEN, 9			/* as jit.S has them */
	.set	K_SLICE, 12
	.set	K_CODE, 14
	.set	K_SINT, 18
	.set	K_CHR, 19
	.set	OMAX, 6144
	.set	MEMO, 8192
	.set	ONV, 62				/* variables at most */
	.set	OENV, 131072
	.set	OMOV, 16384
	.set	OADDR, 0x10000000

	.globl	oz_from, oz_to
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
oz_from:					/* from here to oz_to nothing says anything once a function is made: images do not look at it */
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
oBd:	.skip	16*4096				/* for those of owithin: 0 where it goes on  4 register of the address, how many bytes<<8  8 register of how far, or -1  12 how far */
oWk:	.skip	4*OMAX
oRd:	.skip	OMAX				/* in othread: how many steps read each one, or more */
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
	.globl	opt_both
opt_both: .skip	4				/* 1 for an image */
ofused:	.skip	4				/* 1 FMA was used */
fma_is:	.skip	4				/* what nat_fma says, 0 not known yet */
	.globl	opt_fma
opt_fma: .skip	4				/* 1 this processor has it, 2 not */
oagn:	.skip	4
odeep1:	.skip	4				/* 1 it goes deep, by one way */
odeep:	.skip	4				/* one that calls itself is written in itself up to so many times */
osites0: .skip	4				/* from how many places it calls itself, but for those that end it */
olastc:	.skip	4				/* the next call ends the function that is being written: only how it begins is */
opeel:	.skip	4				/* oinl writes so many statements, and then a call */
onn:	.skip	4				/* supposed: 1 no argument is below 0 (asked at the way in)  2 nor what it answers to such ones  4 nor when it begins again  8 and they are below 2^obits */
obits:	.skip	4				/* 31 when it multiplies or divides them by one another, 47 otherwise */
ohard:	.skip	4
onnbad:	.skip	4				/* which of them is not so */
osmk:	.skip	4				/* it is being made for the last calls: the argument osmj is below this, and nobody is called */
osmj:	.skip	4
oscall:	.skip	4				/* the call that is being written is that one */
osmn:	.skip	4				/* what osmk was */
osmm:	.skip	4
	.balign	8
osmb:	.skip	8				/* what the function was before osmall put its question there */
	.balign	8
osmat:	.skip	8				/* where that code is, 0 there is none */
osmat2:	.skip	8				/* and past its question of whether the arguments are as it supposes */
oself3:	.skip	4				/* 1 it calls itself, with a whole number */
	.balign	8
oelse:	.skip	8				/* the function without supposing */
oself2:	.skip	8				/* its way in after having asked */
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
	testl	$(F_TRAP|F_BE)<<16, %ebx
	jne	5f
	cmpb	$O_DIV, %bl			/* by something that is not 0 in the loop, but may be before it */
	je	5f
	cmpb	$O_BIT, %bl			/* a division, or places that are right only here */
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
	je	74f
	movl	B(%r9,%r12), %ecx		/* c no constant */
	cmpb	$O_DIV, (%r9,%rax)
	je	72f
	xchgl	%eax, %ecx
	cmpb	$O_DIV, (%r9,%rax)
	jne	82f
72:	cmpl	%ecx, B(%r9,%rax)
	jne	82f
	cmpl	%ebx, A(%r9,%rax)
	jne	82f
	movl	$O_SUB, %edi
	xorl	%eax, %eax
	movq	LO(%r9,%rbx), %rdx
	testq	%rdx, %rdx
	cmovg	%rax, %rdx
	movq	%rdx, olo(%rip)
	movq	HI(%r9,%rbx), %rdx
	testq	%rdx, %rdx
	cmovs	%rax, %rdx
	cmpq	%rax, LO(%r9,%rcx)		/* and below c, when that is not below 0 */
	js	73f
	movq	HI(%r9,%rcx), %rcx
	decq	%rcx
	cmpq	%rcx, %rdx
	cmovg	%rcx, %rdx
73:	testq	%rdx, %rdx
	cmovs	%rax, %rdx
	movq	%rdx, ohi(%rip)
	jmp	82f
74:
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
6:	movl	%ebx, %eax			/* the same when c is no constant */
	movl	%r12d, %ecx
	cmpb	$O_DIV, (%r9,%rax)
	je	63f
	xchgl	%eax, %ecx
	cmpb	$O_DIV, (%r9,%rax)
	jne	64f
63:	cmpl	%ecx, B(%r9,%rax)
	jne	64f
	movl	A(%r9,%rax), %eax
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
64:	ISC	%r12
	je	641f
	movl	$1, ohard(%rip)
641:	MX	%r14				/* the four corners */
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
	cmpb	$O_CONST, (%r9,%r12)		/* by 2 and more: no more than the last one that fits */
	jne	65f
	movq	IM(%r9,%r12), %rcx
	cmpq	$2, %rcx
	jl	65f
	MX	%rax
	xorl	%edx, %edx
	divq	%rcx
	imulq	%rcx, %rax
	movq	%rax, ohi(%rip)
	MN	%rax
	cqto
	idivq	%rcx
	imulq	%rcx, %rax
	movq	%rax, olo(%rip)
65:	movl	$O_MUL|F_TRAP<<16, %edi
	movq	LO(%r9,%rbx), %rax		/* of two that are not below 0, neither */
	movq	LO(%r9,%r12), %rcx
	orq	%rcx, %rax
	js	62f
	movq	$0, olo(%rip)
62:	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
9:	OUT

/* edi and esi by edx, as O_BIT says it > eax */
oibit:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r15d
	leaq	oV(%rip), %r9
	cmpl	$2, %r15d
	ja	1f
	ISC	%rbx				/* or xor and: a number goes second */
	jne	1f
	xchgl	%ebx, %r12d
1:	ISC	%r12
	jne	.Lob_any
	movq	IM(%r9,%r12), %rcx
	cmpl	$3, %r15d
	jb	2f
	cmpl	$6, %r15d
	je	.Lob_modc
	cmpq	$63, %rcx			/* it says an error */
	ja	.Lob_any
	testq	%rcx, %rcx
	je	.Lob_a
2:	ISC	%rbx
	jne	.Lob_c
	movq	IM(%r9,%rbx), %rdi		/* both are known */
	cmpl	$1, %r15d
	jb	20f
	je	21f
	cmpl	$3, %r15d
	jb	22f
	je	23f
	cmpl	$4, %r15d
	je	24f
	shrq	%cl, %rdi
	jmp	25f
20:	orq	%rcx, %rdi
	jmp	25f
21:	xorq	%rcx, %rdi
	jmp	25f
22:	andq	%rcx, %rdi
	jmp	25f
23:	shlq	%cl, %rdi
	jmp	25f
24:	sarq	%cl, %rdi
25:	call	oconst
	OUT
.Lob_a:	movl	%ebx, %eax
	OUT
/* by the number rcx */
.Lob_c:	testq	%rcx, %rcx
	jne	3f
	cmpl	$2, %r15d
	jb	.Lob_a				/* or xor with nothing */
	xorl	%edi, %edi
	jmp	25b
3:	cmpl	$2, %r15d
	jne	.Lob_any
	cmpq	$-1, %rcx
	je	.Lob_a
	leaq	1(%rcx), %rax			/* the lower ones: as what is left of a division by 2^n */
	testq	%rax, %rcx
	jne	.Lob_any
	testq	%rcx, %rcx
	js	.Lob_any
	movslq	%ecx, %rdx
	cmpq	%rcx, %rdx
	jne	.Lob_any
	movq	%rcx, %rax
	movl	%ebx, %edi
	call	oand
	OUT
/* what is left of a division by a number: x-x/c*c, that is known. Of c and -c it is the same */
.Lob_modc:
	MN	%rax
	cmpq	%rax, %rcx
	je	.Lob_any
	movq	%rcx, %rdi
	negq	%rcx
	cmovns	%rcx, %rdi
	testq	%rdi, %rdi
	je	.Lob_any
	cmpq	$1, %rdi
	jne	4f
	xorl	%edi, %edi
	jmp	25b
4:	call	oconst
	movl	%eax, %r12d
	movl	%ebx, %edi
	movl	%eax, %esi
	call	oidiv
	movl	%eax, %edi
	movl	%r12d, %esi
	call	oimul
	movl	%ebx, %edi
	movl	%eax, %esi
	call	oisub
	OUT
.Lob_any:
	call	ofull
	leaq	oV(%rip), %r9
	movq	LO(%r9,%rbx), %r10		/* r10 r11 the first, r13 r14 the second: from, up to */
	movq	HI(%r9,%rbx), %r11
	movq	LO(%r9,%r12), %r13
	movq	HI(%r9,%r12), %r14
	movl	%r15d, %edi
	shll	$24, %edi
	orl	$O_BIT, %edi
	cmpl	$2, %r15d
	je	.Lob_and
	jb	.Lob_or
	cmpl	$6, %r15d
	je	.Lob_mod
	testq	%r13, %r13			/* how far is no question */
	js	5f
	cmpq	$63, %r14
	jle	6f
5:	orl	$F_TRAP<<16, %edi
	jmp	.Lob_mk
6:	cmpq	%r13, %r14
	jne	7f
	movl	%r13d, %ecx
	cmpl	$4, %r15d
	je	64f
	ja	65f
	movq	%r10, %rax			/* shl: when nothing is lost */
	movq	%r11, %rdx
	shlq	%cl, %rax
	shlq	%cl, %rdx
	movq	%rax, %rsi
	sarq	%cl, %rsi
	cmpq	%rsi, %r10
	jne	.Lob_mk
	movq	%rdx, %rsi
	sarq	%cl, %rsi
	cmpq	%rsi, %r11
	jne	.Lob_mk
	jmp	61f
64:	sarq	%cl, %r10
	sarq	%cl, %r11
	movq	%r10, %rax
	movq	%r11, %rdx
	jmp	61f
65:	testq	%r10, %r10
	jns	64b
	xorl	%eax, %eax
	movq	$-1, %rdx
	shrq	%cl, %rdx
61:	movq	%rax, olo(%rip)
	movq	%rdx, ohi(%rip)
	jmp	.Lob_mk
7:	testq	%r10, %r10			/* to the right, what is not below 0 does not grow */
	js	.Lob_mk
	cmpl	$3, %r15d
	je	.Lob_mk
	xorl	%eax, %eax
	movq	%r11, %rdx
	jmp	61b
.Lob_and:					/* no more than one that is not below 0 */
	movq	%r10, %rax
	andq	%r13, %rax
	js	.Lob_mk
	xorl	%eax, %eax
	MX	%rdx
	testq	%r10, %r10
	js	8f
	movq	%r11, %rdx
8:	testq	%r13, %r13
	js	61b
	cmpq	%rdx, %r14
	cmovl	%r14, %rdx
	jmp	61b
.Lob_or:					/* none below 0: all the bits of the largest */
	movq	%r10, %rax
	orq	%r13, %rax
	js	.Lob_mk
	movq	%r11, %rdx
	orq	%r14, %rdx
	je	9f
	bsrq	%rdx, %rcx
	xorl	$63, %ecx
	MX	%rdx
	decl	%ecx
	js	9f
	shrq	%cl, %rdx
9:	xorl	%eax, %eax
	jmp	61b
.Lob_mod:
	orl	$F_TRAP<<16, %edi
	testq	%r13, %r13
	jle	.Lob_mod1
	andl	$~(F_TRAP<<16), %edi
.Lob_mod1:
	movl	$1, ohard(%rip)
	xorl	%ecx, %ecx			/* between 0 and the first one */
	movq	%r10, %rax
	testq	%rax, %rax
	cmovg	%rcx, %rax
	movq	%r11, %rdx
	testq	%rdx, %rdx
	cmovs	%rcx, %rdx
	testq	%r13, %r13
	jle	61b
	decq	%r14				/* and below the second one */
	cmpq	%r14, %rdx
	cmovg	%r14, %rdx
	negq	%r14
	cmpq	%r14, %rax
	cmovl	%r14, %rax
	jmp	61b
.Lob_mk:
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	omk
	OUT

oidiv:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %r9
	ISC	%r12
	jne	5f
	movq	IM(%r9,%r12), %r13
	cmpb	$O_CODE, (%r9,%rbx)		/* str_packed(s, i)/8 */
	jne	1f
	cmpq	$8, %r13
	jne	1f
	cmpb	$0, CC(%r9,%rbx)
	jne	1f
	movl	A(%r9,%rbx), %edi
	movl	B(%r9,%rbx), %esi
	movl	IM(%r9,%rbx), %edx
	movl	$1, %ecx
	call	oletter
	OUT
1:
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
	movl	$1, ohard(%rip)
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
	cmpl	$0, ounk(%rip)			/* those that nobody knows */
	je	12f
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
	movq	%rbx, %rdi
	call	otslice
	testq	%rax, %rax
	jne	.Loc_text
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
	movzbl	64(%rbx), %eax			/* a < b is asked as b > a: what is no number (NaN) is not so then, and also when it is turned round */
	cmpb	$'<', %al
	je	41f
	cmpb	$'L', %al
	jne	4f
	movl	$'G', %eax
	jmp	42f
41:	movl	$'>', %eax
42:	xchgl	%r14d, %r15d
	jmp	5f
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
.Loc_text:
	movq	%rax, %rdi
	movl	%r12d, %ecx
	movl	%r13d, %r8d
	cmpb	$'!', 64(%rbx)
	jne	1f
	xchgl	%ecx, %r8d
1:	call	opiece
	jmp	9f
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

/* a call of the function rdi with what is at rsi; edx it is pure > eax its answer */
ocallit:
	IN	72
	movq	%rdi, %r12
	movl	32(%r12), %r13d
	movl	%edx, 48(%rsp)
	xorl	%ecx, %ecx
1:	cmpl	%r13d, %ecx
	jge	5f
	movl	(%rsi,%rcx,4), %eax
	movl	%eax, 8(%rsp,%rcx,4)
	incl	%ecx
	jmp	1b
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
	cmpq	oroot(%rip), %r12
	jne	522f
	cmpl	$0, oreg(%rip)
	jne	522f
	xorl	%ecx, %ecx
	xorl	%esi, %esi			/* is some of them maybe below 0? */
520:	cmpl	%r13d, %ecx
	jge	521f
	movslq	8(%rsp,%rcx,4), %rdx
	incl	%ecx
	movl	%ecx, %edi
	shll	$4, %edi
	addq	24(%r12), %rdi
	cmpl	$1, 8-16(%rdi)
	jne	520b
	movl	$1, oself3(%rip)
	movq	HI(%r9,%rdx), %rdi
	pushq	%rcx
	movzbl	obits(%rip), %ecx
	shrq	%cl, %rdi
	popq	%rcx
	testq	%rdi, %rdi
	je	523f
	btsl	$31, %esi			/* or bigger */
523:	cmpq	$0, LO(%r9,%rdx)
	jns	520b
	btsl	$0, %esi
	jmp	520b
521:	cmpl	$0, oscall(%rip)
	je	5211f
	testl	%esi, %esi			/* that code: 2 all is as it supposes  3 it has to ask */
	sete	%cl
	movzbl	%cl, %ecx
	xorl	$3, %ecx
	movb	%cl, CC(%r9,%r15)
	jmp	525f
5211:	testl	$1, onn(%rip)
	je	522f
	testl	$1, %esi
	jne	522f
	testl	%esi, %esi
	je	524f
	testl	$8, onn(%rip)
	jne	525f
524:	movb	$1, CC(%r9,%r15)
525:
	testl	$2, onn(%rip)
	je	522f
	cmpl	$1, 36(%r12)
	jne	522f
	movq	$0, LO(%r9,%r15)
522:	call	oadd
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
	movl	$0, oscall(%rip)
	movl	%r15d, %eax
	cmpl	$0, 48(%rsp)
	je	9f
	call	oput
	movl	%r15d, %eax
9:	OUT	72

/* with how many statements `?..{^..}` that call nobody does the function rdi begin? > eax. Only of one that is small and calls itself */
opeels:
	IN
	xorl	%r13d, %r13d
	movq	%rdi, %r12
	movl	$0, opeel(%rip)
	cmpl	$64*2300, on(%rip)
	ja	9f
	cmpl	$ONV-8, jn(%rip)
	jae	9f
	movl	olvl(%rip), %ecx
	leaq	oL(%rip), %rdx
	testl	%ecx, %ecx
	je	1f
	movl	8(%rdx,%rcx), %ecx
	subl	odeep(%rip), %ecx
	cmpl	$10, %ecx
	jge	9f
1:	cmpq	oroot(%rip), %r12		/* it goes on calling itself: from inside of it */
	jne	9f
	cmpl	$0, oreg(%rip)
	jne	9f
	movq	48(%r12), %rax
	orq	56(%r12), %rax
	orb	72(%r12), %al
	jne	9f
	cmpl	$1, 36(%r12)
	je	11f
	cmpl	$3, 36(%r12)
	je	11f
	cmpl	$4, 36(%r12)
	jne	9f
11:	movq	80(%r12), %rbx
	movl	88(%r12), %r14d
2:	decl	%r14d				/* the last one is not one of them */
	jle	9f
	cmpl	$4, (%rbx)
	jne	9f
	cmpl	$0, 56(%rbx)
	jne	9f
	cmpl	$1, 40(%rbx)
	jne	9f
	movq	32(%rbx), %rcx
	cmpl	$3, (%rcx)
	jne	9f
	movq	16(%rcx), %rdi
	testq	%rdi, %rdi
	je	9f
	movl	$1, %esi
	call	olight
	testl	%eax, %eax
	je	9f
	movq	24(%rbx), %rdi
	movl	$1, %esi
	call	olight
	testl	%eax, %eax
	je	9f
	incl	%r13d
	subq	$-128, %rbx
	jmp	2b
9:	movl	%r13d, %eax
	OUT
/* is the expression rdi of variables, numbers and what is done with two? > eax */
olight:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$2, %eax
	je	1f
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	cmpl	$3, %eax
	jne	3f
	cmpl	$OLASTS, 84(%rbx)
	je	1f
3:	xorl	%eax, %eax
	popq	%rbx
	ret
2:	movq	48(%rbx), %rdi
	call	olight
	testl	%eax, %eax
	je	3f
	movq	56(%rbx), %rdi
	call	olight
3:	popq	%rbx
	ret
1:	movl	$1, %eax
	popq	%rbx
	ret

/* is a call here of the function r12, that only computes, with the esi arguments at rdi, always the same one in the loop that we are in, and the first
 * thing that it does? And the function calls itself: written here it would be in pieces. Then it is a call, that oonce takes out > eax */
oonceq:
	pushq	%rbx
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r13
	movl	%esi, %r14d
	leaq	oV(%rip), %rdx
	movl	$64, %eax
	xorl	%ebx, %ebx			/* the place where this loop begins */
1:	movl	NX(%rdx,%rax), %eax
	testl	%eax, %eax
	je	3f
	movzbl	(%rdx,%rax), %ecx
	cmpl	$O_PHI, %ecx
	je	1b
	cmpl	$O_LABEL, %ecx
	jne	2f
	xorl	%ebx, %ebx
	cmpb	$1, CC(%rdx,%rax)
	cmovel	%eax, %ebx
	jmp	1b
2:	subl	$O_ADD, %ecx
	cmpl	$O_MUL-O_ADD, %ecx
	ja	21f
	testb	$F_TRAP, FL(%rdx,%rax)
	je	1b
21:	xorl	%ebx, %ebx
	jmp	1b
3:	testl	%ebx, %ebx
	je	8f
4:	decl	%r14d
	js	6f
	movl	(%r13,%r14,4), %eax
	movl	%ebx, %ecx
5:	cmpl	%ecx, %eax			/* of the loop? */
	je	8f
	movl	NX(%rdx,%rcx), %ecx
	testl	%ecx, %ecx
	jne	5b
	jmp	4b
6:	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	movq	%r12, oself5(%rip)
	movl	$0, oself4(%rip)
	movl	$0, r_stop(%rip)
	leaq	rnone(%rip), %rax
	movq	%rax, r_s(%rip)
	leaq	7f(%rip), %rax
	movq	%rax, r_e(%rip)
	call	rwalk
	movl	oself4(%rip), %eax
	jmp	9f
7:	movq	(%rdi), %rax
	cmpl	$3, (%rax)
	jne	71f
	movq	24(%rax), %rdi
	pushq	%rdi
	call	juser
	popq	%rdi
	cmpq	%rax, oself5(%rip)
	jne	71f
	movl	$1, oself4(%rip)
71:	xorl	%eax, %eax
	ret
8:	xorl	%eax, %eax
9:	popq	%r14
	popq	%r13
	popq	%rbx
	ret
	.local	oself4, oself5
	.comm	oself5, 8, 8
	.comm	oself4, 4, 4

/* the call rdi > eax its answer (0 of one that gives nothing) */
	.set	OCF, 24+6*4
ocall:
	IN	72				/* 0 a mark  8 its arguments  40 plain  48 pure */
	movq	%rdi, %rbx
	movl	oplain(%rip), %eax
	movl	%eax, 40(%rsp)
	movl	$0, oplain(%rip)
	movl	olastc(%rip), %eax
	movl	%eax, 44(%rsp)
	movl	$0, olastc(%rip)
	movq	24(%rbx), %rdi
	call	juser
	movq	%rax, %r12
	cmpq	oroot(%rip), %rax
	jne	0f
	cmpl	$0, olvl(%rip)
	jne	0f
	incl	osites0(%rip)
0:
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
	cmpl	$OLASTS, 84(%rbx)
	jne	21f
	movl	$1, oscall(%rip)
	jmp	59f
21:	testl	%eax, %eax
	je	4f
	cmpl	$0, odep(%rip)
	je	210f
	cmpl	$0, olvl(%rip)
	jne	210f
	leaq	8(%rsp), %rdi
	movl	%r13d, %esi
	call	oonceq
	testl	%eax, %eax
	jne	59f
210:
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
	cmpl	$0, 44(%rsp)
	jne	5f
	call	oworth
	testl	%eax, %eax
	je	5f
	movq	%r12, %rdi
	leaq	8(%rsp), %rsi
	call	oinl
	jmp	9f
5:	cmpl	$0, 40(%rsp)			/* not here. But when it begins by asking whether it is done, that is */
	jne	59f
	movq	%r12, %rdi
	call	opeels
	testl	%eax, %eax
	je	59f
	movl	%eax, opeel(%rip)
	movq	%r12, %rdi
	leaq	8(%rsp), %rsi
	call	oinl
	jmp	9f
59:	movq	%r12, %rdi
	leaq	8(%rsp), %rsi
	movl	48(%rsp), %edx
	call	ocallit
	jmp	9f
.Loq_kit:					/* mathematics, memory */
	movq	%rbx, %rdi
	call	opt_conv
	testl	%eax, %eax
	je	2f
	movq	32(%rbx), %rcx
	movq	(%rcx), %rdi
	cmpl	$1, %eax
	jne	1f
	call	oflt				/* a whole number is one also as it is */
	jmp	9f
1:	call	oflt
	movl	%eax, %r12d
	call	ofull
	movl	$O_FTOI|F_KEEP<<16, %edi	/* also when nobody wants its answer: it may end in an error */
	movl	%r12d, %esi
	xorl	%edx, %edx
	call	omk
	jmp	9f
2:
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
	cmpl	$3, 40(%rbx)
	jne	55f
	movq	32(%rbx), %rax			/* fma */
	movq	16(%rax), %rdi
	call	oflt
	movl	%eax, %r12d
	movl	$O_FMA|0x100|2<<24, %edi
	movl	%r14d, %esi
	movl	%r15d, %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	%r12d, IM(%r9,%rax)
	movl	$1, ofused(%rip)
	cmpl	$1, opt_fma(%rip)
	je	56f
	movl	$1, ocalls(%rip)
	jmp	56f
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
	cmpl	$K_STRLEN, %eax
	je	.Loq_text
	cmpl	$K_CODE, %eax
	je	.Loq_text
	cmpl	$0x80, %eax			/* K_BIT */
	jae	.Loq_bit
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
	movl	%r15d, %edx
	call	oelem
	jmp	9f
.Loq_bit:
	movl	$2, %r13d
	cmpl	$0x87, %eax
	jne	1f
	decl	%r13d
1:	cmpl	%r13d, 40(%rbx)
	jne	ono
2:	decl	%r13d
	js	3f
	movq	(%r14,%r13,8), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	jmp	2b
3:	movq	(%r14), %rdi
	call	oint
	movl	%eax, %r13d
	cmpl	$0x87, %r12d
	jne	4f
	movq	$-1, %rdi			/* not: xor with all of them */
	call	oconst
	movl	$1, %edx
	jmp	5f
4:	movq	8(%r14), %rdi
	call	oint
	leal	-0x80(%r12), %edx
5:	movl	%r13d, %edi
	movl	%eax, %esi
	call	oibit
	jmp	9f
.Loq_text:					/* str_len str_packed, of a text */
	movq	(%r14), %rdi
	call	otvar
	cmpl	$K_CODE, %r12d
	je	1f
	testl	%edx, %edx			/* one that grows */
	je	9f
	movl	%edx, %edi
	decl	%edi
	movl	$32, %esi
	movl	$4<<24, %edx
	call	ofield
	leaq	oV(%rip), %r9
	movl	$0x7fffffff, %ecx
	movq	%rcx, HI(%r9,%rax)
	movq	$0, LO(%r9,%rax)
	jmp	9f
1:	testl	%edx, %edx
	jne	ono
	cmpl	$2, 40(%rbx)
	jne	ono
	movl	%eax, %r13d
	movl	%ecx, %r15d
	movq	8(%r14), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	8(%r14), %rdi
	call	oint
	movl	%r15d, %edi
	movl	%eax, %esi
	movl	%r13d, %edx
	xorl	%ecx, %ecx
	call	oletter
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
	cmpl	$2, %r12d			/* ffi_get of one byte is mem_be of one: 0 to 255 */
	jne	621f
	cmpl	$1, %r13d
	jne	621f
	movl	$1, %r12d
621:	movl	8(%rsp), %esi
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
64:	orl	$F_TRAP<<16, %edi		/* is it in what ffi_mem gave? */
	call	onew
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
/* what is in the list of the expression rdi (0 no lists here), or of the variable eax: what the function says, or what is supposed now > eax. Others are kept */
	.globl	opt_listk
opt_listk:
	pushq	%rcx
	pushq	%rdx
	movl	opt_elem(%rip), %eax
	testl	%eax, %eax
	je	1f
	cmpl	$2, (%rdi)
	jne	1f
	movq	16(%rdi), %rdi
	call	jslot
	call	olk
1:	popq	%rdx
	popq	%rcx
	ret
olk:	pushq	%rbx
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	pushq	%r8
	pushq	%r12
	cmpl	$ONV, %eax
	jae	8f
	movl	%eax, %ebx
	leaq	oelk(%rip), %r12
	movzbl	(%r12,%rbx), %eax
	testl	%eax, %eax
	jne	6f
	movq	jfn(%rip), %rdx			/* a parameter? */
	movl	32(%rdx), %ecx
	movq	24(%rdx), %rdx
	movq	%rbx, %rax
	shlq	$5, %rax
	leaq	jv(%rip), %rsi
	movq	(%rsi,%rax), %r8
	testq	%r8, %r8
	je	5f
1:	decl	%ecx
	js	5f
	movl	%ecx, %eax
	shlq	$4, %rax
	movq	(%rdx,%rax), %rdi
	movq	%r8, %rsi
	pushq	%rcx
	pushq	%rdx
	pushq	%rax
	pushq	%r8
	call	qcmp
	testl	%eax, %eax
	popq	%r8
	popq	%rax
	popq	%rdx
	popq	%rcx
	jne	1b
	movl	12(%rdx,%rax), %eax
	cmpl	$1, %eax
	je	7f
	cmpl	$4, %eax
	je	7f
5:	movl	$255, %eax
	incl	ounk(%rip)
7:	movb	%al, (%r12,%rbx)
6:	cmpl	$255, %eax
	jne	9f
8:	movl	opt_elem(%rip), %eax
9:	popq	%r12
	popq	%r8
	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rcx
	popq	%rbx
	ret
/* number esi of the list edx, whose numbers are edi > eax */
oelem:	movl	%edx, %eax
	call	olk
	movl	%eax, oelkn(%rip)
	pushq	%rbx
	movl	%edi, %ebx
	movl	%esi, %edx
	pushq	%rdx
	subq	$8, %rsp
	call	ofull
	movl	8(%rsp), %edx
	movl	%ebx, %esi
	movl	$O_ELEM, %edi
	cmpl	$4, oelkn(%rip)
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
	movl	8(%rdx,%rcx), %ecx
	subl	odeep(%rip), %ecx
	cmpl	$8, %ecx
	jge	9f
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
	cmpl	odeep(%rip), %eax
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
7:	cmpl	$0x80, 32(%r11)			/* K_BIT */
	jae	71f
	movq	24(%rbx), %rdi
	call	ma_find
	testq	%rax, %rax
	je	9f
71:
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
	movl	opeel(%rip), %eax
	movl	$0, opeel(%rip)
	testl	%eax, %eax
	je	31f
	movl	%eax, %esi			/* only how it begins; and then it is called, as who asked would have done */
	call	osts
	cmpl	$0, odead(%rip)
	jne	4f
	REST	jline, 16
	REST	olvl, 32
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	opure
	movl	%eax, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	ocallit
	leaq	oEn(%rip), %r8
	movl	oenv(%rip), %ecx
	movl	%eax, (%r8,%rcx,4)
	movl	%r14d, %edi
	call	ojump
	jmp	4f
31:	call	osts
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
.Lot_app:
	movq	16(%rbx), %rdi
	movl	%r13d, %esi
	call	oapp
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
	testb	$32, (%rcx,%r13)
	jne	.Lot_app
	testb	$8, (%rcx,%r13)
	je	3f
	movq	16(%rbx), %rax			/* xs = push(xs, e) */
	movq	32(%rax), %rax
	movq	8(%rax), %rdi
	movq	%rdi, 8(%rsp)
	call	jt
	movl	%eax, %ecx
	movl	%r13d, %eax
	call	olk
	cmpl	%ecx, %eax
	jne	ono
	movq	8(%rsp), %rdi
	call	oex
	movl	%eax, %edx
	leaq	olp(%rip), %rcx
	movl	(%rcx,%r13,4), %esi
	leaq	olc(%rip), %rcx
	movl	(%rcx,%r13,4), %r14d
	movl	$O_PUSH|F_KEEP<<16, %edi
	movl	%r13d, %eax
	call	olk
	cmpl	$4, %eax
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
	movq	16(%rbx), %rdi
	call	oself1
	testl	%eax, %eax
	je	11f
	cmpl	$0, olvl(%rip)
	je	12f
	movq	jfn(%rip), %rax			/* the same function, written in itself: it does not grow by this one too */
	cmpq	oroot(%rip), %rax
	sete	%al
	movzbl	%al, %eax
	movl	%eax, olastc(%rip)
	jmp	11f
12:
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
	jae	20f
	cmpl	$4, %ecx			/* the same as a number, or not: that is a - n below 1 */
	jb	21f
	cmpl	$5, %ecx
	ja	21f
	testb	$F_FLO, FL(%rbp,%r13)
	jne	21f
	movl	B(%rbp,%r13), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	21f
	movq	IM(%rbp,%rax), %rcx
	leaq	0x40000000(%rcx), %rcx
	shrq	$31, %rcx
	jne	21f
	movl	A(%rbp,%r13), %eax
	jmp	201f
20:	movl	A(%rbp,%r13), %eax
	movl	B(%rbp,%r13), %ecx
	cmpq	$0, LO(%rbp,%rax)
	js	21f
	cmpq	$0, LO(%rbp,%rcx)
	js	21f
201:	cmpb	$O_CONST, (%rbp,%rax)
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
	movslq	(%rsp,%r12,4), %rdx
	cmpb	$0, TY(%r9,%rdx)
	jne	31f
	cmpq	$0, LO(%r9,%r14)
	js	31f
	cmpq	$0, LO(%r9,%rdx)
	jns	31f
	orl	$4, onnbad(%rip)
31:	call	omove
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
	testl	$4, onn(%rip)
	je	11f
	cmpb	$0, TY(%r9,%r15)
	jne	11f
	movq	LO(%r9,%r14), %rcx
	testq	%rcx, %rcx
	js	11f
	movq	$0, LO(%r9,%r15)
11:	call	oadd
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
oret:	leaq	oV(%rip), %r9
	testl	%esi, %esi
	je	1f
	cmpb	$0, TY(%r9,%rsi)
	jne	1f
	cmpq	$0, LO(%r9,%rsi)
	jns	1f
	orl	$2, onnbad(%rip)
1:	movl	$O_RET, %edi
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
	movq	120(%rbx), %rdi
	testq	%rdi, %rdi
	je	8f
	call	opt_listk
	cmpl	$1, %eax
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
	movq	120(%rbx), %rdi
	movq	16(%rdi), %rdi
	call	jslot
	movl	%eax, %edx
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
	testb	$32, (%rdx,%rbp)		/* a text says it each time */
	jne	93f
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
	cmpl	$O_CODE, %ecx
	je	3f
	cmpl	$O_APP, %ecx
	je	13f
	cmpl	$O_DIV2, %ecx
	jne	12f
13:	movl	IM+4(%rbx), %eax
	testl	%eax, %eax
	je	3f
	call	*%r12
	jmp	3f
12:	cmpl	$O_ELEM, %ecx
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

/* what a call gets that is x + c, is done right before it: it does not wait in a register, and questions about it are about x */
onearcall:
	IN	24
	leaq	oV(%rip), %rbp
	leaq	oA(%rip), %r15
	movl	$64, %ebx
1:	movl	%ebx, (%rsp)
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_CALL, (%rbp,%rbx)
	jne	1b
	cmpl	$64*(OMAX-100), on(%rip)
	jae	9f
	xorl	%r12d, %r12d
2:	cmpl	B(%rbp,%rbx), %r12d
	jge	1b
	movl	A(%rbp,%rbx), %r14d
	addl	%r12d, %r14d
	incl	%r12d
	movl	(%r15,%r14,4), %r13d
	cmpb	$O_ADD, (%rbp,%r13)
	jne	2b
	testb	$F_TRAP, FL(%rbp,%r13)
	jne	2b
	cmpl	$1, US(%rbp,%r13)
	jle	2b
	movl	B(%rbp,%r13), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	2b
	movl	(%rbp,%r13), %edi
	movl	A(%rbp,%r13), %esi
	movl	%eax, %edx
	call	onew
	movq	LO(%rbp,%r13), %rcx
	movq	%rcx, LO(%rbp,%rax)
	movq	HI(%rbp,%r13), %rcx
	movq	%rcx, HI(%rbp,%rax)
	movl	LN(%rbp,%r13), %ecx
	movl	%ecx, LN(%rbp,%rax)
	movl	MV(%rbp,%r13), %ecx
	movl	%ecx, MV(%rbp,%rax)
	movl	$1, US(%rbp,%rax)
	decl	US(%rbp,%r13)
	movl	A(%rbp,%r13), %ecx
	incl	US(%rbp,%rcx)
	movl	%eax, (%r15,%r14,4)
	movl	(%rsp), %ecx
	movl	%eax, NX(%rbp,%rcx)
	movl	%ebx, NX(%rbp,%rax)
	movl	%eax, (%rsp)
	jmp	2b
9:	OUT	24

/* a letter that is only compared with numbers below 128 is as good as its byte: those of the others are from 128 on, as they are */
oascii:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	4f
	movzbl	(%rbp,%rbx), %ecx
	movl	%ebx, %eax
	cmpl	$O_BR, %ecx
	je	3f
	testb	$F_LIVE, FL(%rbp,%rbx)		/* what nobody reads does not read it either */
	je	1b
	cmpl	$O_SET, %ecx
	je	3f
	cmpl	$O_SEL, %ecx
	je	2f
	cmpl	$O_MORE, %ecx
	jne	1b
2:	movl	IM(%rbp,%rbx), %eax
3:	testb	$F_FLO, FL(%rbp,%rax)
	jne	1b
	movl	B(%rbp,%rax), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	1b
	cmpq	$127, IM(%rbp,%rcx)
	ja	1b
	movl	A(%rbp,%rax), %eax
	cmpb	$O_CODE, (%rbp,%rax)
	jne	1b
	incl	EN(%rbp,%rax)
	jmp	1b
4:	movl	$64, %ebx
5:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_CODE, (%rbp,%rbx)
	jne	5b
	movl	EN(%rbp,%rbx), %eax
	movl	$0, EN(%rbp,%rbx)
	testl	%eax, %eax
	je	5b
	cmpl	US(%rbp,%rbx), %eax
	jne	5b
	cmpb	$1, CC(%rbp,%rbx)
	jne	5b
	movb	$2, CC(%rbp,%rbx)
	jmp	5b
9:	OUT

/* what is left of a division comes with it; and divisions of 32 bits */
orems:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %ebx			/* how many comparisons with a constant read each one: EN */
60:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	63f
	movzbl	(%rbp,%rbx), %ecx
	movl	%ebx, %eax
	cmpl	$O_BR, %ecx
	je	62f
	testb	$F_LIVE, FL(%rbp,%rbx)		/* one that nobody needs asks nothing */
	je	60b
	cmpl	$O_SEL, %ecx
	je	61f
	cmpl	$O_MORE, %ecx
	jne	60b
61:	movl	IM(%rbp,%rbx), %eax
62:	testb	$F_FLO, FL(%rbp,%rax)
	jne	60b
	movl	B(%rbp,%rax), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	60b
	movl	A(%rbp,%rax), %eax
	incl	EN(%rbp,%rax)
	jmp	60b
63:	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_BR, %ecx
	je	4f
	testb	$F_LIVE, FL(%rbp,%rbx)		/* one that nobody needs was not counted: it is not who reads something */
	je	1b
	cmpl	$O_DIV, %ecx
	jne	2f
	movl	A(%rbp,%rbx), %eax
	movl	B(%rbp,%rbx), %ecx
	movq	LO(%rbp,%rax), %rdx
	orq	LO(%rbp,%rcx), %rdx
	js	1b
	movq	HI(%rbp,%rax), %rdx
	orq	HI(%rbp,%rcx), %rdx
	shrq	$32, %rdx
	jne	1b
	testb	$F_NEG1, FL(%rbp,%rbx)
	jne	1b
	movb	$1, CC(%rbp,%rbx)
	jmp	1b
2:	cmpl	$O_SEL, %ecx
	je	41f
	cmpl	$O_MORE, %ecx
	je	41f
	cmpl	$O_ADD, %ecx
	je	5f
	cmpl	$O_SUB, %ecx
	jne	1b
	movl	A(%rbp,%rbx), %r12d
	movl	B(%rbp,%rbx), %r13d
	cmpb	$O_MUL, (%rbp,%r13)
	jne	1b
	cmpl	$1, US(%rbp,%r13)
	jne	1b
	testb	$F_TRAP, FL(%rbp,%r13)
	jne	1b
	movl	A(%rbp,%r13), %eax
	movl	B(%rbp,%r13), %ecx
	cmpb	$O_DIV, (%rbp,%rax)
	je	3f
	xchgl	%eax, %ecx
	cmpb	$O_DIV, (%rbp,%rax)
	jne	1b
3:	cmpl	$1, US(%rbp,%rax)
	jne	1b
	cmpl	%r12d, A(%rbp,%rax)
	jne	1b
	cmpl	%ecx, B(%rbp,%rax)
	jne	1b
	movb	$O_REM, (%rbp,%rax)
	andb	$~F_LIVE, FL(%rbp,%r13)
	movb	$O_SAME, (%rbp,%rbx)
	andb	$~F_TRAP, FL(%rbp,%rbx)
	movl	%eax, A(%rbp,%rbx)
	movl	$0, B(%rbp,%rbx)
	jmp	1b
41:	movl	IM(%rbp,%rbx), %r12d
	jmp	42f
4:	movl	%ebx, %r12d			/* x + c below k: x below k - c */
42:	testb	$F_FLO, FL(%rbp,%r12)
	jne	1b
	movl	A(%rbp,%r12), %eax
	movl	B(%rbp,%r12), %ecx
	cmpb	$O_ADD, (%rbp,%rax)
	jne	1b
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	1b
	testb	$F_TRAP, FL(%rbp,%rax)
	jne	1b
	movl	US(%rbp,%rax), %edx		/* all who read it are like this one */
	cmpl	EN(%rbp,%rax), %edx
	jne	1b
	movl	B(%rbp,%rax), %edx
	cmpb	$O_CONST, (%rbp,%rdx)
	jne	1b
	movq	IM(%rbp,%rcx), %rdi
	subq	IM(%rbp,%rdx), %rdi
	jo	1b
	movslq	%edi, %rsi
	cmpq	%rsi, %rdi
	jne	1b
	movl	%eax, %r13d
	decl	US(%rbp,%rax)
	decl	EN(%rbp,%rax)
	call	oconst
	orb	$F_LIVE, FL(%rbp,%rax)
	movl	%eax, B(%rbp,%r12)
	movl	A(%rbp,%r13), %eax
	movl	%eax, A(%rbp,%r12)
	incl	US(%rbp,%rax)
	cmpl	$0, US(%rbp,%r13)
	jne	1b
	andb	$~F_LIVE, FL(%rbp,%r13)
	decl	US(%rbp,%rax)
	jmp	1b
51:	/* x + 1 + 1, of the same line: x + 2. It goes over when one of them would */
	cmpb	$0, TY(%rbp,%rbx)
	jne	1b
	movl	A(%rbp,%rbx), %r12d
	cmpb	$O_ADD, (%rbp,%r12)
	jne	1b
	cmpl	$1, US(%rbp,%r12)
	jne	1b
	movl	LN(%rbp,%r12), %eax
	cmpl	%eax, LN(%rbp,%rbx)
	jne	1b
	movl	B(%rbp,%rbx), %eax
	movl	B(%rbp,%r12), %ecx
	cmpb	$O_CONST, (%rbp,%rax)
	jne	1b
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	1b
	movq	IM(%rbp,%rax), %rdi
	movq	IM(%rbp,%rcx), %rsi
	testq	%rdi, %rdi
	jle	1b
	testq	%rsi, %rsi
	jle	1b
	addq	%rsi, %rdi
	cmpq	$0x7fffffff, %rdi
	ja	1b
	call	oconst
	orb	$F_LIVE, FL(%rbp,%rax)
	movl	%eax, B(%rbp,%rbx)
	movl	A(%rbp,%r12), %eax
	movl	%eax, A(%rbp,%rbx)
	andb	$~(F_LIVE|F_TRAP), FL(%rbp,%r12)
	jmp	1b
5:	testb	$F_TRAP, FL(%rbp,%rbx)		/* x*k + c: lea */
	jne	51b
	movl	A(%rbp,%rbx), %r12d
	movl	B(%rbp,%rbx), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	1b
	cmpb	$O_ADD, (%rbp,%r12)		/* x + 1, and 1 more: rounds that were made one (ounroll). Then nobody waits for the first */
	jne	50f
	testb	$F_TRAP, FL(%rbp,%r12)
	jne	1b
	cmpb	$0, TY(%rbp,%r12)
	jne	1b
	cmpl	$0, EN(%rbp,%r12)		/* those that are compared are counted for something else (42) */
	jne	1b
	movl	B(%rbp,%r12), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	1b
	movq	IM(%rbp,%rcx), %rdi
	addq	IM(%rbp,%rax), %rdi
	jo	1b
	movslq	%edi, %rsi
	cmpq	%rsi, %rdi
	jne	1b
	call	oconst
	orb	$F_LIVE, FL(%rbp,%rax)
	movl	%eax, B(%rbp,%rbx)
	movl	A(%rbp,%r12), %eax
	movl	%eax, A(%rbp,%rbx)
	incl	US(%rbp,%rax)
	decl	US(%rbp,%r12)
	jne	1b
	decl	US(%rbp,%rax)
	andb	$~F_LIVE, FL(%rbp,%r12)
	jmp	1b
50:	cmpb	$O_MUL, (%rbp,%r12)
	jne	1b
	testb	$F_TRAP, FL(%rbp,%r12)
	jne	1b
	cmpl	$1, US(%rbp,%r12)
	jne	1b
	movq	IM(%rbp,%rcx), %rsi
	movslq	%esi, %rdi
	cmpq	%rsi, %rdi
	jne	1b
	movl	B(%rbp,%r12), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	1b
	movl	A(%rbp,%r12), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	je	1b
	movq	IM(%rbp,%rcx), %rdx
	cmpq	$9, %rdx
	ja	1b
	movl	$4, %ecx			/* 2: those with a scale are not sooner */
	btl	%edx, %ecx
	jnc	1b
	movb	$O_LEA, (%rbp,%rbx)
	movb	%dl, CC(%rbp,%rbx)
	movl	%eax, A(%rbp,%rbx)
	movl	$0, B(%rbp,%rbx)
	movq	%rsi, IM(%rbp,%rbx)
	andb	$~F_LIVE, FL(%rbp,%r12)
	jmp	1b
9:	OUT

/* x + a number, that only one step needs, after some `?`: it is done there, and who goes the other way does not do it */
osink:
	IN	24
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	%ebx, (%rsp)			/* the one before */
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_ADD, (%rbp,%rbx)
	jne	1b
	movzbl	FL(%rbp,%rbx), %eax
	andl	$F_LIVE|F_TRAP, %eax
	cmpl	$F_LIVE, %eax
	jne	1b
	cmpl	$1, US(%rbp,%rbx)
	jne	1b
	cmpb	$0, TY(%rbp,%rbx)
	jne	1b
	movl	B(%rbp,%rbx), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	1b
	movl	%ebx, %r12d			/* who reads it? r13d 1 there was a label before */
	xorl	%r13d, %r13d
	movl	$60, 4(%rsp)
2:	movl	%r12d, %r14d
	movl	NX(%rbp,%r12), %r12d
	testl	%r12d, %r12d
	je	1b
	decl	4(%rsp)
	js	1b
	movzbl	(%rbp,%r12), %ecx
	cmpl	$O_LABEL, %ecx
	je	5f
	cmpl	$O_END, %ecx
	je	1b
	cmpl	$O_JMP, %ecx
	je	3f
	cmpl	$O_BR, %ecx
	je	3f
	testb	$F_LIVE, FL(%rbp,%r12)		/* who is not needed does not read: it was not counted either (olive) */
	je	2b
	movl	%ebx, osinkv(%rip)
	movl	$0, osinkn(%rip)
	movl	%r12d, %edi
	leaq	6f(%rip), %rsi
	call	oeach
	cmpl	$0, osinkn(%rip)
	je	2b
	jmp	4f
3:	movl	MV(%rbp,%r12), %eax		/* what a jump takes with it */
	leaq	oM(%rip), %rdx
31:	testl	%eax, %eax
	je	32f
	cmpl	%ebx, 4(%rdx,%rax)
	je	33f
311:	movl	8(%rdx,%rax), %eax
	jmp	31b
33:	movl	(%rdx,%rax), %edi		/* nor a phi that nobody needs */
	testb	$F_LIVE, FL(%rbp,%rdi)
	je	311b
	cmpl	$O_BR, %ecx
	je	1b
	jmp	4f
32:	cmpl	$O_BR, %ecx
	jne	2b
	cmpl	%ebx, A(%rbp,%r12)
	je	1b
	cmpl	%ebx, B(%rbp,%r12)
	je	1b
	jmp	2b
4:	testl	%r13d, %r13d
	je	1b
	cmpb	$O_BR, (%rbp,%r14)		/* nothing goes between a question and the jump of when it is not so */
	je	1b
	movl	(%rsp), %eax			/* out of there, and before r12 */
	movl	NX(%rbp,%rbx), %ecx
	movl	%ecx, NX(%rbp,%rax)
	movl	%ebx, NX(%rbp,%r14)
	movl	%r12d, NX(%rbp,%rbx)
	movl	%eax, %ebx
	jmp	1b
5:	cmpb	$0, CC(%rbp,%r12)		/* not in another loop */
	jne	1b
	incl	%r13d
	jmp	2b
6:	cmpl	osinkv(%rip), %eax
	jne	7f
	incl	osinkn(%rip)
7:	ret
9:	OUT	24
	.bss
	.balign	4
osinkv:	.skip	4
osinkn:	.skip	4
	.text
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
	movl	$1, ofused(%rip)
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
	cmpl	$O_MORE, %ecx
	jae	211f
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
	cmpl	$O_FMA, %ecx
	jne	221f
	cmpb	$2, CC(%rbp,%rbx)		/* one that was asked for, and there is no such unit */
	jne	23f
	cmpl	$1, opt_fma(%rip)
	je	23f
	jmp	22f
221:	cmpl	$O_MATH, %ecx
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
	cmpl	$O_SAME, %ecx
	je	701f
	cmpl	$O_AND, %ecx
	je	701f
	cmpl	$O_BIT, %ecx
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
	jae	11f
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
5:
oenct:	movb	%dil, (%r11)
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
	cmpl	%edi, ofar(%rip)		/* what comes after it in the list does not in the code */
	je	3f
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
	movl	%edi, %eax			/* #1010: the code after these stores is of the innermost line */
	call	code_mark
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
	movl	%edi, %eax
	call	code_mark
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
	movzbl	CC(%rbx), %eax			/* the same number? With a NaN: no */
	shrl	$1, %eax
	cmpl	$2, %eax
	jne	9f
	EM	0x0f,0x95,0xc0,0x0f,0x9a,0xc4,0x08,0xe0	/* setne al; setp ah; or al,ah */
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
1:	movl	B(%rbx), %eax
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
	testb	$F_TRAP, FL(%rbx)
	je	91f
	movl	%edx, 12(%rsp)
	movl	%r8d, 8(%rsp)
	call	owithin
	movl	16(%rsp), %ecx
	movl	12(%rsp), %edx
	movl	8(%rsp), %r8d
91:	addq	$24, %rsp
	ret

/* #1120: is what LOAD or STORE asks in what ffi_mem gave? ecx edx r8d as oaddr. It is nat_at (jit.S) written here: [address-8] has how big that is, not (size xor address).
 * With a doubt it goes to an end (oends), that asks and comes back */
owithin:
	IN	40
	movl	%ecx, %r12d
	movl	%edx, %r13d
	movl	%r8d, 24(%rsp)
	movl	$RCX, %r14d			/* rax rcx rdx are nobody's */
	cmpl	%r14d, %r12d
	je	1f
	cmpl	%r14d, %r13d
	jne	3f
1:	movl	$RAX, %r14d
	cmpl	%r14d, %r12d
	je	2f
	cmpl	%r14d, %r13d
	jne	3f
2:	movl	$RDX, %r14d
3:	call	jnewl
	movl	%eax, 16(%rsp)
	call	jnewl
	movl	%eax, 20(%rsp)
	movslq	osn(%rip), %rcx
	cmpl	$4090, %ecx
	jae	ono
	incl	osn(%rip)
	shlq	$4, %rcx
	leaq	oS(%rip), %rdx
	addq	%rcx, %rdx
	movl	16(%rsp), %eax
	movl	%eax, (%rdx)
	movl	LN(%rbx), %eax
	movl	%eax, 4(%rdx)
	movl	MV(%rbx), %eax
	movl	%eax, 8(%rdx)
	movl	$10, 12(%rdx)
	leaq	oBd(%rip), %rdx
	addq	%rcx, %rdx
	movl	20(%rsp), %eax
	movl	%eax, (%rdx)
	movl	%r12d, 4(%rdx)
	movl	%r13d, 8(%rdx)
	movzbl	CC(%rbx), %eax
	shll	$8, %eax
	orl	%eax, 4(%rdx)
	movl	24(%rsp), %eax
	movl	%eax, 12(%rdx)
	ENC	0xf7, $0, %r12d			/* in the first 8 bytes of a page, and 0 */
	movl	$4088, %eax
	call	je4
	movl	$4, %eax
	movl	16(%rsp), %esi
	call	jjump
	movl	$0x8b|W, %edi
	movl	%r14d, %esi
	movl	%r12d, %ecx
	movl	$-1, %edx
	movl	$-8, %r8d
	call	omem
	ENC	0x33|W, %r14d, %r12d
	ENC	0xf7|W, $2, %r14d
	movzbl	CC(%rbx), %r15d
	testl	%r13d, %r13d
	jns	5f
	movslq	24(%rsp), %rax			/* so many bytes from its beginning */
	addq	%rax, %r15
	testq	%rax, %rax
	js	6f
	cmpq	$0x7fffffff, %r15
	ja	6f
	cmpl	$127, %r15d
	ja	4f
	ENC	0x83|W, $7, %r14d
	movq	jp(%rip), %r11
	movb	%r15b, (%r11)
	incq	jp(%rip)
	jmp	55f
4:	ENC	0x81|W, $7, %r14d
	movl	%r15d, %eax
	call	je4
	jmp	55f
5:	ENC	0x83|W, $5, %r14d
	movq	jp(%rip), %r11
	movb	%r15b, (%r11)
	incq	jp(%rip)
	movl	$2, %eax
	movl	16(%rsp), %esi
	call	jjump
	ENC	0x3b|W, %r14d, %r13d
55:	movl	$2, %eax
	jmp	7f
6:	movl	$-1, %eax
7:	movl	16(%rsp), %esi
	call	jjump
	movl	20(%rsp), %edi
	call	jhere
	OUT	40

/* last touches: x*2.0 is x+x, that is sooner there; and a jump that only goes to a jump, with nothing to move, is not in the way */
olast:
	IN
	leaq	oV(%rip), %rbp
	leaq	oPh(%rip), %r15			/* how many go to each label: none of what is done here changes it */
	movq	%r15, %rdi
	xorl	%eax, %eax
	movl	on(%rip), %ecx
	shrl	$7, %ecx
	incl	%ecx
	rep stosq
	movl	$64, %ebx
4:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	5f
	movzbl	(%rbp,%rbx), %edx
	subl	$O_BR, %edx
	cmpl	$1, %edx
	ja	4b
	movl	IM(%rbp,%rbx), %eax
	shrl	$6, %eax
	incl	(%r15,%rax,4)
	jmp	4b
5:	movl	$64, %ebx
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
	movl	%r13d, %eax			/* nobody else goes there */
	shrl	$6, %eax
	cmpl	$1, (%r15,%rax,4)
	jne	1b
	movq	IM(%rbp,%r14), %rax
	movq	%rax, IM(%rbp,%rbx)
	movl	NX(%rbp,%r14), %eax
	movl	%eax, NX(%rbp,%r12)
	jmp	1b
9:	OUT

	.bss
	.balign	4
ofar:	.skip	4				/* after this step the code is not that of the next one */
olatn:	.skip	4
oLat:	.skip	8*256				/* steps for later: the first one, the last one */
	.text
/* Is the question rbx (its flags are there) whether a whole number is a certain one? It seldom is: what is done then goes after everything
 * else, that it is not in the way. > eax the step after which to go on, 0 it is something else */
oseldom:
	IN
	leaq	oV(%rip), %r9
	cmpb	$4, CC(%rbx)
	jne	8f
	testb	$F_FLO, FL(%rbx)
	jne	8f
	cmpl	$0, MV(%rbx)
	jne	8f
	movl	B(%rbx), %eax
	cmpb	$O_CONST, (%r9,%rax)
	jne	8f
	movl	A(%rbx), %eax
	cmpb	$O_AND, (%r9,%rax)
	je	8f
	cmpb	$O_REM, (%r9,%rax)
	je	8f
	cmpb	$O_SUB, (%r9,%rax)
	je	8f
	cmpb	$O_SAME, (%r9,%rax)
	je	8f
	movl	NX(%rbx), %r12d			/* the jump of when it is not; then what is done when it is */
	cmpb	$O_JMP, (%r9,%r12)
	jne	8f
	movl	NX(%r9,%r12), %r13d
	cmpl	%r13d, IM(%rbx)
	jne	8f
	cmpl	%r12d, ofar(%rip)
	je	8f
	movl	IM(%r9,%r12), %r14d
	movl	%r13d, %eax			/* up to where it goes on */
	movl	$200, %edx
1:	movl	%eax, %r15d
	cmpl	%eax, ofar(%rip)
	je	8f
	movl	NX(%r9,%rax), %eax
	testl	%eax, %eax
	je	8f
	cmpl	%eax, %r14d
	je	2f
	decl	%edx
	jne	1b
	jmp	8f
2:	movzbl	(%r9,%r15), %ecx		/* it has to go somewhere by itself */
	cmpl	$O_JMP, %ecx
	je	3f
	cmpl	$O_RET, %ecx
	jne	8f
3:	movslq	olatn(%rip), %rcx
	cmpl	$250, %ecx
	jae	8f
	incl	olatn(%rip)
	leaq	oLat(%rip), %rdx
	movl	%r13d, (%rdx,%rcx,8)
	movl	%r15d, 4(%rdx,%rcx,8)
	movl	%r13d, %edi			/* there it goes; the other way moves, and is next */
	call	olab1
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	movl	%r12d, %edi
	call	opairs
	call	omoves
	leaq	oV(%rip), %r9
	movl	%r15d, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	OUT

/* the code of the list */
ocode:
	IN	24
	call	olast
	movl	$0, ofar(%rip)
	movl	$0, olatn(%rip)
	leaq	oV(%rip), %rbx
	movl	$64, %eax
.Loe_next:					/* eax the last one that was made */
	leaq	oV(%rip), %r9
	cmpl	%eax, ofar(%rip)
	jne	11f
.Loe_later:					/* now what was left for later */
	movl	$0, ofar(%rip)
	decl	olatn(%rip)
	js	.Loe_out
	movslq	olatn(%rip), %rcx
	leaq	oLat(%rip), %rdx
	movl	4(%rdx,%rcx,8), %eax
	movl	%eax, ofar(%rip)
	movl	(%rdx,%rcx,8), %ebp
	jmp	12f
11:
	movl	NX(%r9,%rax), %ebp
	testl	%ebp, %ebp
	je	.Loe_later
12:	leaq	(%r9,%rbp), %rbx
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
	.long	.Loe_ret-oe_t, .Loe_outs-oe_t, .Loe_n-oe_t, .Loe_n-oe_t, .Loe_and-oe_t, .Loe_tail-oe_t, .Loe_sel-oe_t, .Loe_next1-oe_t, .Loe_elem-oe_t, .Loe_bound-oe_t, .Loe_push-oe_t, .Loe_sum-oe_t, .Loe_more-oe_t, .Loe_same-oe_t, .Loe_div-oe_t, .Loe_div2-oe_t, .Loe_high-oe_t, .Loe_lea-oe_t, .Loe_code-oe_t, .Loe_app-oe_t, .Loe_ftoi-oe_t, .Loe_bits-oe_t, .Loe_bit-oe_t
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
22:	cmpb	$O_BIT, (%rbx)
	jne	221f
	movl	$1, %edi			/* or xor and */
	cmpb	$1, CC(%rbx)
	jb	221f
	movl	$6, %edi
	je	221f
	movl	$4, %edi
221:	movl	%r14d, %edx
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
	cmpl	$O_BIT, %ecx
	jne	321f
	cmpb	$1, CC(%rbx)
	ja	33f
	movl	$0x33|W, %edi
	je	33f
	movl	$0x0b|W, %edi
	jmp	33f
321:	leaq	oops-4*O_ADD(%rip), %rdi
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
6:	cmpq	$2, %r15			/* x + x, sooner */
	jne	61f
	movl	%r14d, %edi
	movl	%r12d, %esi
	call	omov
	ENC	0x03|W, %r14d, %r14d
	jmp	5b
61:	ENC	0x69|W, %r14d, %r12d
	movl	%r15d, %eax
	call	je4
	jmp	5b

/* by a constant */
.Loe_divc:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	testl	%eax, %eax			/* a number: when rounds are copied (ocopy) one may come here, and it is in no place */
	jns	10f
	movl	%eax, %esi
	movl	$RCX, %edi
	movl	%edi, %r12d
	call	omov
10:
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
.Loe_div2:					/* xmm0 = both above, xmm1 = both below */
	movl	IM(%rbx), %edx
	movl	A(%rbx), %eax
	movl	$X0, %edi
	call	9f
	movl	IM+4(%rbx), %edx
	movl	B(%rbx), %eax
	movl	$X1, %edi
	call	9f
	ENC	0x5e|OF|P66, $X0, $X1
	movl	%r14d, %edi
	movl	$X0, %esi
	call	omov
	jmp	.Loe_put
9:	movl	%edi, %r12d			/* eax low and edx high, in the register edi */
	movl	%edx, %r13d
	call	oload
	movl	%r13d, %eax
	call	oread
	movl	%eax, %r13d
	leaq	oV(%rip), %r9
	cmpl	$-1, %eax			/* a constant that is in no place: 0 */
	je	ono
	movl	$0x14|OF|P66, %edi		/* unpcklpd, or movhpd from memory */
	cmpl	$32, %r13d
	jb	91f
	movl	$0x16|OF|P66, %edi
91:	movl	%r12d, %esi
	movl	%r13d, %edx
	jmp	oenc
.Loe_high:					/* the other one: also in xmm0 still */
	movl	%r14d, %edi
	movl	$X0, %esi
	call	omov
	ENC	0x15|OF|P66, %r14d, %r14d
	jmp	.Loe_put
.Loe_lea:
	movl	A(%rbx), %eax
	call	owhere
	cmpl	$16, %eax
	jb	1f
	movl	%eax, %esi
	xorl	%edi, %edi
	call	omov
	xorl	%eax, %eax
1:	movl	%eax, %ecx
	movl	%eax, %edx
	movl	IM(%rbx), %r8d
	movl	%r14d, %esi
	movl	$0x8d|W, %edi
	movzbl	CC(%rbx), %r12d
	cmpl	$4, %r12d
	je	3f
	cmpl	$8, %r12d
	je	3f
	call	omem				/* x + x*1 2 4 8: the scale is before what is added */
	movl	$0x00, %eax
	cmpl	$2, %r12d
	je	4f
	movl	$0x40, %eax
	cmpl	$3, %r12d
	je	4f
	movl	$0x80, %eax
	cmpl	$5, %r12d
	je	4f
	movl	$0xc0, %eax
4:	movslq	IM(%rbx), %rcx
	movsbq	%cl, %rdx
	movl	$2, %esi
	cmpq	%rcx, %rdx
	je	41f
	movl	$5, %esi
41:	movq	jp(%rip), %r11
	subq	%rsi, %r11
	orb	%al, (%r11)
	jmp	.Loe_put
3:	/* 0(,x,4 8) + 4 bytes: base 5, no other */
	movl	$0x48, %eax
	movl	%r14d, %ecx
	shrl	$1, %ecx
	andl	$4, %ecx
	orl	%ecx, %eax
	movl	%edx, %ecx
	shrl	$2, %ecx
	andl	$2, %ecx
	orl	%ecx, %eax
	movq	jp(%rip), %r11
	movb	%al, (%r11)
	movb	$0x8d, 1(%r11)
	movl	%r14d, %eax
	andl	$7, %eax
	leal	4(,%rax,8), %eax
	movb	%al, 2(%r11)
	andl	$7, %edx
	leal	0x85(,%rdx,8), %eax
	cmpl	$4, %r12d
	je	31f
	orl	$0x40, %eax
31:	movb	%al, 3(%r11)
	movl	IM(%rbx), %eax
	movl	%eax, 4(%r11)
	addq	$8, jp(%rip)
	jmp	.Loe_put
.Loe_same:
	movl	%r14d, %edi
	movl	A(%rbx), %eax
	call	oload
	jmp	.Loe_put
.Loe_bit:
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	cmpb	$2, CC(%rbx)
	jbe	.Loe_two
	cmpb	$6, CC(%rbx)
	je	.Loe_mod
	leaq	oV(%rip), %r9
	movq	IM(%r9,%r13), %r15
	cmpb	$O_CONST, (%r9,%r13)
	jne	1f
	testb	$F_TRAP, FL(%rbx)
	jne	1f
	movl	%r14d, %edi
	movl	%r12d, %eax
	call	oload
	movl	%r15d, %edx
	jmp	2f
1:	movl	$RCX, %edi			/* how far in cl. The answer may go where it was: it is out of there now */
	movl	%r13d, %eax
	call	oload
	testb	$F_TRAP, FL(%rbx)
	je	11f
	EM	0x48,0x83,0xf9,63
	movl	$7, %edi
	movl	$11, %esi
	call	otrap
11:	movl	%r14d, %edi
	movl	%r12d, %eax
	call	oload
	movl	$-1, %edx
2:	movl	$4, %edi			/* shl sar shr */
	cmpb	$4, CC(%rbx)
	jb	3f
	movl	$7, %edi
	je	3f
	movl	$5, %edi
3:	movl	%r14d, %esi
	testl	%edx, %edx
	js	4f
	call	oshift
	jmp	.Loe_put
4:	movl	%esi, %edx
	movl	%edi, %esi
	movl	$0xd3|W, %edi
	call	oenc
	jmp	.Loe_put
.Loe_mod:					/* rdx, that is nobody's */
	movl	$RCX, %edi
	movl	%r13d, %eax
	call	oload
	xorl	%edi, %edi
	movl	%r12d, %eax
	call	oload
	testb	$F_TRAP, FL(%rbx)
	je	1f
	EM	0x48,0x85,0xc9
	movl	$4, %edi
	movl	$1, %esi
	call	otrap
	EM	0x31,0xd2			/* of x/-1 nothing is left: xor edx,edx; cmp rcx,-1; je */
	EM	0x48,0x83,0xf9,0xff,0x74,21
1:	EM	0x48,0x89,0xc2,0x48,0x09,0xca,0x48,0xc1,0xea,32,0x75,4,0xf7,0xf1,0xeb,5,0x48,0x99,0x48,0xf7,0xf9
	movl	%r14d, %edi
	movl	$RDX, %esi
	call	omov
	jmp	.Loe_put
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
	EM	0x31,0xd2			/* what is left of x/-1 */
	EM	0x48,0x83,0xf9,0xff,0x75,11,0x48,0xf7,0xd8
	xorl	%edi, %edi
	xorl	%esi, %esi
	call	otrap
	EM	0xeb,21
1:	cmpb	$2, CC(%rbx)
	jae	2f
	cmpb	$1, CC(%rbx)			/* both are of 32 bits: sooner */
	jne	11f
	EM	0x31,0xd2,0xf7,0xf1
	jmp	12f
11:	EM	0x48,0x89,0xc2,0x48,0x09,0xca,0x48,0xc1,0xea,32,0x75,4,0xf7,0xf1,0xeb,5,0x48,0x99,0x48,0xf7,0xf9
12:	movl	%r14d, %edi
	xorl	%esi, %esi
	cmpb	$O_REM, (%rbx)
	jne	13f
	movl	$RDX, %esi
13:
	call	omov
	jmp	.Loe_put
2:	xorl	%r15d, %r15d			/* by 2^n (otwos): rcx it, rax x */
	cmpb	$O_REM, (%rbx)
	sete	%r15b
	EM	0x48,0xff,0xc9			/* dec rcx */
	cmpb	$2, CC(%rbx)
	jne	21f
	EM	0x48,0x99,0x48,0x21,0xca,0x48,0x01,0xd0	/* below 0: cqo; and rdx,rcx; add rax,rdx */
21:	testl	%r15d, %r15d
	jne	22f
	EM	0x48,0xff,0xc1,0x48,0x0f,0xbc,0xc9,0x48,0xd3,0xf8	/* inc rcx; bsf rcx,rcx; sar rax,cl */
	jmp	23f
22:	EM	0x48,0x21,0xc8			/* and rax,rcx */
	cmpb	$2, CC(%rbx)
	jne	23f
	EM	0x48,0x29,0xd0			/* sub rax,rdx */
23:	movl	%r14d, %edi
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
/* a VEX instruction, as oenc: edi the byte (of the third table, 66, W1), esi where, r8d the second one: registers; edx the last one, any place */
ovex3: movq	jp(%rip), %r11
	movb	$0xc4, (%r11)
	movl	$0xe2, %eax
	btl	$3, %esi
	jnc	1f
	andl	$~0x80, %eax
1:	cmpl	$32, %edx
	jae	2f
	btl	$3, %edx
	jnc	2f
	andl	$~0x20, %eax
2:	movb	%al, 1(%r11)
	movl	%r8d, %eax
	notl	%eax
	andl	$15, %eax
	leal	0x81(,%rax,8), %eax
	movb	%al, 2(%r11)
	addq	$3, %r11
	jmp	oenct
.Loe_fma3:					/* one that was asked for */
	cmpl	$1, opt_fma(%rip)
	jne	5f
	movl	A(%rbx), %eax			/* where it goes is one of the three? Then nothing is moved */
	call	oread
	movl	%eax, %r12d
	movl	B(%rbx), %eax
	call	oread
	movl	%eax, %r13d
	movl	IM(%rbx), %eax
	call	oread
	movl	%eax, %r15d
	cmpl	$32, %r12d			/* r12 a register, or none of both is */
	jb	31f
	xchgl	%r12d, %r13d
	cmpl	$32, %r12d
	jae	4f
31:	cmpl	%r14d, %r15d
	je	33f
	cmpl	%r14d, %r12d
	je	34f
	cmpl	%r14d, %r13d
	jne	32f
	xchgl	%r12d, %r13d
	jmp	34f
32:	movl	%r14d, %edi			/* d = c; d = a*b + d */
	movl	%r15d, %esi
	call	omov
33:	movl	$0xb9, %edi
	movl	%r14d, %esi
	movl	%r12d, %r8d
	movl	%r13d, %edx
	call	ovex3
	jmp	.Loe_put
34:	cmpl	$32, %r13d			/* d is a: d = b*d + c, or d = d*b + c when b is in memory */
	jae	35f
	movl	$0xa9, %edi
	movl	%r14d, %esi
	movl	%r13d, %r8d
	movl	%r15d, %edx
	call	ovex3
	jmp	.Loe_put
35:	cmpl	$32, %r15d
	jae	4f
	movl	$0x99, %edi
	movl	%r14d, %esi
	movl	%r15d, %r8d
	movl	%r13d, %edx
	call	ovex3
	jmp	.Loe_put
4:	movl	$X0, %edi			/* xmm0 = c, xmm1 = a: xmm0 = a*b + c */
	movl	IM(%rbx), %eax
	call	oload
	movl	A(%rbx), %eax
	call	oread
	movl	%eax, %r12d
	movl	B(%rbx), %eax
	call	oread
	cmpl	$32, %r12d
	jb	1f
	xchgl	%eax, %r12d
1:	cmpl	$32, %r12d
	jb	2f
	movl	%eax, %r13d
	movl	$X1, %edi
	movl	%r12d, %esi
	call	omov
	movl	$X1, %r12d
	movl	%r13d, %eax
2:	movl	$0xb9, %edi			/* vfmadd231sd */
	movl	$X0, %esi
	movl	%r12d, %r8d
	movl	%eax, %edx
	call	ovex3
	movl	%r14d, %edi
	movl	$X0, %esi
	call	omov
	jmp	.Loe_put
5:	movl	$0, opn(%rip)
	movl	$X0, %edi
	movl	A(%rbx), %eax
	call	opair
	movl	$X1, %edi
	movl	B(%rbx), %eax
	call	opair
	movl	$X1+1, %edi
	movl	IM(%rbx), %eax
	call	opair
	call	omoves
	leaq	ma_fmas(%rip), %rdi
	call	jcallq
	movl	%r14d, %edi
	movl	$X0, %esi
	call	omov
	jmp	.Loe_put
.Loe_fma:
	cmpb	$0, CC(%rbx)
	jne	.Loe_fma3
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
.Loe_bits:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	subl	$16, %eax
	cmpl	$16, %eax
	jb	1f
	movl	%r14d, %edi			/* from memory */
	movl	%r12d, %esi
	call	omov
	jmp	.Loe_put
1:	ENC	0x7e|OF|W|P66, %r12d, %r14d
	jmp	.Loe_put
.Loe_ftoi:
	movl	A(%rbx), %eax
	call	oread
	movl	%eax, %r12d
	ENC	0x2c|OF|W|F2, %r14d, %r12d
	/* NaN and what is out of the I range come back as -2^63, as -2^63 itself does: then the bits tell them apart. The
	 * register already has -2^63 in it, so it may hold them, and gets it back */
	ENC	0x83|W, $7, %r14d		/* cmp r,1: it overflows only for -2^63 */
	EM	1
	call	jnewl
	movl	%eax, %r13d
	movl	%eax, %esi
	movl	$1, %eax			/* jno */
	call	jjump
	movl	%r12d, %eax
	subl	$16, %eax
	cmpl	$16, %eax
	jb	1f
	movl	%r14d, %edi
	movl	%r12d, %esi
	call	omov
	jmp	2f
1:	ENC	0x7e|OF|W|P66, %r12d, %r14d	/* movq r,xmm */
2:	ENC	0xc1|W, $0, %r14d		/* rol r,12: -2^63 as an F is c3e and nothing more */
	EM	12
	ENC	0x81|W, $7, %r14d
	EM	0x3e,0x0c,0,0
	movl	$5, %edi			/* jne: E513 */
	movl	$9, %esi
	call	otrap
	ENC	0x31|W, %r14d, %r14d		/* xor r,r; bts r,63 */
	ENC	0xba|OF|W, $5, %r14d
	EM	63
	movl	%r13d, %edi
	call	jhere
	jmp	.Loe_put
.Loe_itof:
	ENC	0x57|OF, %r14d, %r14d
	movl	A(%rbx), %eax
	call	oimm				/* a number: when rounds are copied (ocopy) one may come here */
	jnc	1f
	xorl	%edi, %edi
	call	onum
	xorl	%eax, %eax
	jmp	2f
1:	movl	A(%rbx), %eax
	call	oread
2:	ENC	0x2a|OF|W|F2, %r14d, %eax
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
	btrq	$0, %rdi			/* 4 bytes each (nat_range) */
	jnc	.Lsu_wide
	btrq	$1, %rdi
	jc	.Lsu_two
	movq	%rdx, %rax
	cmpl	$0, avx2(%rip)
	jne	1f
	call	.Lsu_cpu
1:	cmpl	$1, avx2(%rip)
	jne	3f
	cmpq	$16, %rsi
	jb	3f
	movq	%rax, %rcx			/* fewer than 2^31 of 32 bits: with less than 2^62 they fit */
	sarq	$62, %rcx
	incq	%rcx
	cmpq	$1, %rcx
	ja	3f
	/* x = 65536 h + l: h is x>>16, and the l are all of the sum of the x, once those of the h are taken away. Both are kept in 32 bits */
11:	movl	$1<<18, %ecx			/* so many at most: then they fit */
	cmpq	%rcx, %rsi
	cmovbq	%rsi, %rcx
	andq	$-16, %rcx
	subq	%rcx, %rsi
	leaq	(%rdi,%rcx,4), %rcx
	vpxor	%xmm0, %xmm0, %xmm0
	vpxor	%xmm1, %xmm1, %xmm1
	vpxor	%xmm2, %xmm2, %xmm2
	vpxor	%xmm3, %xmm3, %xmm3
2:	prefetcht0 1024(%rdi)			/* what goes after them too: in a list of lists it is the next one */
	vmovdqu	(%rdi), %ymm4
	vmovdqu	32(%rdi), %ymm5
	vpaddd	%ymm4, %ymm0, %ymm0
	vpsrad	$16, %ymm4, %ymm4
	vpaddd	%ymm5, %ymm1, %ymm1
	vpsrad	$16, %ymm5, %ymm5
	vpaddd	%ymm4, %ymm2, %ymm2
	vpaddd	%ymm5, %ymm3, %ymm3
	addq	$64, %rdi
	cmpq	%rcx, %rdi
	jne	2b
	cmpq	$16, %rsi
	jae	22f
	movl	%esi, %ecx			/* the last ones: eight, and those of the end that are not done */
	testb	$8, %cl
	je	21f
	vmovdqu	(%rdi), %ymm4
	vpaddd	%ymm4, %ymm0, %ymm0
	vpsrad	$16, %ymm4, %ymm4
	vpaddd	%ymm4, %ymm2, %ymm2
21:	leaq	(%rdi,%rsi,4), %rdi
	andl	$7, %ecx
	leaq	.Lsu_some(%rip), %rsi
	vmovdqu	(%rsi,%rcx,4), %ymm4
	vpand	-32(%rdi), %ymm4, %ymm4
	vpaddd	%ymm4, %ymm1, %ymm1
	vpsrad	$16, %ymm4, %ymm4
	vpaddd	%ymm4, %ymm3, %ymm3
	xorl	%esi, %esi
22:	vpaddd	%ymm3, %ymm2, %ymm2
	vpaddd	%ymm1, %ymm0, %ymm0
	vpslld	$16, %ymm2, %ymm3
	vpsubd	%ymm3, %ymm0, %ymm0		/* the l, from 0 on */
	vpaddd	.Lsu_31(%rip), %ymm2, %ymm2	/* the h, and 2^31 more each */
	vpsrlq	$32, %ymm0, %ymm1
	vpsrlq	$32, %ymm2, %ymm3
	vpand	.Lsu_low(%rip), %ymm0, %ymm0
	vpand	.Lsu_low(%rip), %ymm2, %ymm2
	vpaddq	%ymm1, %ymm0, %ymm0
	vpaddq	%ymm3, %ymm2, %ymm2
	vpsllq	$16, %ymm2, %ymm2
	vpaddq	%ymm2, %ymm0, %ymm0
	vextracti128 $1, %ymm0, %xmm1
	vpaddq	%xmm1, %xmm0, %xmm0
	vpunpckhqdq %xmm0, %xmm0, %xmm1
	vpaddq	%xmm1, %xmm0, %xmm0
	vmovq	%xmm0, %rcx
	addq	%rcx, %rax
	movabsq	$-(8<<47), %rcx
	addq	%rcx, %rax
	testq	%rsi, %rsi
	jne	11b
	vzeroupper
	clc
	ret
	.section	.rodata
	.balign	32
.Lsu_31: .rept	8
	.long	0x80000000
	.endr
.Lsu_low: .rept	4
	.quad	0xffffffff
	.endr
.Lsu_some: .long 0, 0, 0, 0, 0, 0, 0, 0, -1, -1, -1, -1, -1, -1, -1, -1
	.text
3:	testq	%rsi, %rsi
	je	4f
	movslq	(%rdi), %rcx
	addq	%rcx, %rax
	jo	5f
	addq	$4, %rdi
	decq	%rsi
	jmp	3b
4:	clc
	ret
5:	stc
	ret
.Lsu_two:					/* 2 bytes each, 16 or more of them */
	movq	%rdx, %rax
	cmpl	$0, avx2(%rip)
	jne	1f
	call	.Lsu_cpu
1:	cmpl	$1, avx2(%rip)
	jne	5f
	movq	%rax, %rcx
	sarq	$62, %rcx
	incq	%rcx
	cmpq	$1, %rcx
	ja	5f
	vmovdqu	.Lsu_ones(%rip), %ymm3
11:	movl	$1<<15, %ecx			/* so many have a sum of 32 bits */
	cmpq	%rcx, %rsi
	cmovbq	%rsi, %rcx
	vpxor	%xmm0, %xmm0, %xmm0
	vpxor	%xmm1, %xmm1, %xmm1
	subq	%rcx, %rsi
	movl	%ecx, %edx
	shrl	$5, %ecx
	je	3f
2:	prefetcht0 1024(%rdi)
	vpmaddwd (%rdi), %ymm3, %ymm4
	vpaddd	%ymm4, %ymm0, %ymm0
	vpmaddwd 32(%rdi), %ymm3, %ymm5
	vpaddd	%ymm5, %ymm1, %ymm1
	addq	$64, %rdi
	decl	%ecx
	jne	2b
3:	testb	$16, %dl
	je	4f
	vpmaddwd (%rdi), %ymm3, %ymm4
	vpaddd	%ymm4, %ymm0, %ymm0
	addq	$32, %rdi
4:	andl	$15, %edx			/* the last ones, with those before them as nothing */
	je	42f
	leaq	(%rdi,%rdx,2), %rdi
	leaq	.Lsu_few(%rip), %rcx
	vmovdqu	(%rcx,%rdx,2), %ymm4
	vpmaddwd -32(%rdi), %ymm4, %ymm4
	vpaddd	%ymm4, %ymm1, %ymm1
42:	vpaddd	%ymm1, %ymm0, %ymm0
	vextracti128 $1, %ymm0, %xmm1
	vpaddd	%xmm1, %xmm0, %xmm0
	vpunpckhqdq %xmm0, %xmm0, %xmm1
	vpaddd	%xmm1, %xmm0, %xmm0
	vmovq	%xmm0, %rcx
	movslq	%ecx, %rdx
	addq	%rdx, %rax
	sarq	$32, %rcx
	addq	%rcx, %rax
	testq	%rsi, %rsi
	je	43f
	movq	%rax, %rcx			/* it is still far from too big? */
	sarq	$62, %rcx
	incq	%rcx
	cmpq	$1, %rcx
	jbe	11b
	vzeroupper
	jmp	5f
43:	vzeroupper
	clc
	ret
5:	testq	%rsi, %rsi
	je	6f
	movswq	(%rdi), %rcx
	addq	%rcx, %rax
	jo	7f
	addq	$2, %rdi
	decq	%rsi
	jmp	5b
6:	clc
	ret
7:	stc
	ret
	.section	.rodata
	.balign	32
.Lsu_few: .rept	8
	.long	0
	.endr
.Lsu_ones: .rept 8
	.long	0x10001
	.endr
	.text
.Lsu_wide:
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
	.globl	nat_cpu, avx2
nat_cpu:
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
	.pushsection .bss
	.balign	4
avx2:	.skip	4
	.popsection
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
	jae	31f
	movl	%r12d, %eax			/* lea rax,[a-n]; cmp rax,1 */
	call	owhere
	cmpl	$16, %eax
	jb	32f
	movl	%eax, %esi
	xorl	%edi, %edi
	call	omov
	xorl	%eax, %eax
32:	movl	%eax, %ecx
	leaq	oV(%rip), %r9
	movl	IM(%r9,%r13), %r8d
	negl	%r8d
	movl	$-1, %edx
	xorl	%esi, %esi
	movl	$0x8d|W, %edi
	call	omem
	EM	0x48,0x83,0xf8,1
	movl	$2, %edi			/* adc 0, or sbb -1 */
	xorl	%ecx, %ecx
	cmpl	$4, 8(%rsp)
	je	8f
	movl	$3, %edi
	movq	$-1, %rcx
	jmp	8f
31:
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
	EM	0xc0
	movq	jp(%rip), %r11			/* movzbl r,al */
	cmpl	$8, %r14d
	jb	1f
	movb	$0x44, (%r11)
	incq	%r11
1:	movw	$0xb60f, (%r11)
	movl	%r14d, %eax
	andl	$7, %eax
	shll	$3, %eax
	orl	$0xc0, %eax
	movb	%al, 2(%r11)
	addq	$3, %r11
	movq	%r11, jp(%rip)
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
	cmpb	$1, CC(%rbx)			/* nothing to ask */
	cmove	oself2(%rip), %rdi
	cmpb	$2, CC(%rbx)
	cmove	osmat2(%rip), %rdi
	cmpb	$3, CC(%rbx)
	cmove	osmat(%rip), %rdi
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
	call	ofold
	pushq	jp(%rip)
	pushq	jp(%rip)
	call	ofdots
	popq	%rcx
	popq	%rcx
	cmpq	%rcx, jp(%rip)
	jne	1f
	call	ovect
	call	ofilt
	call	odivs
	call	odots
	call	osearch
	call	okern
	xorl	%edi, %edi
	call	oskip
1:	pushq	%rsi
	call	onop32
	popq	%rsi
	jmp	2f
/* what is made next begins at a multiple of 32: a loop is read faster there */
onop32:
1:	movq	jp(%rip), %rcx
	negl	%ecx
	andl	$31, %ecx
	je	12f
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
12:	ret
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
	cmpb	$1, CC(%rbx)
	jne	.Loe_n
	movl	$1, %edi
	call	oskip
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
	call	oseldom
	testl	%eax, %eax
	jne	.Loe_next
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

/* Does the loop of the label rbx only add numbers that go with its index, or ones when it is below something? Then all of its rounds but the last are done
 * before it, at once (nat_fold, fsum.S). And when it adds what some lists have there, times a number each, many at a time (nat_lin) */
	.set	NFA, 9*8			/* as fsum.S has them */
	.set	NFS, 10*8
	.set	NFSUMS, 3
	.bss
	.balign	8
oFv:	.skip	72*24				/* what each step is: 0 which  4 the sum that it goes on from, 0 none; and 8 + 16 j + 24 j j, and 32 40 48 56
						   times what the lists have at j */
oFl:	.skip	8*4				/* those lists: 0 where  4 how many it has */
oFln:	.skip	4
oFneg:	.skip	4				/* 1 the numbers of some sum have both signs */
oFm:	.skip	8*7				/* the biggest number of each kind in a value */
oFn:	.skip	8
	.text
ofold:
	IN	120				/* 0 the index  4 the end of a round  8 how many sums  12 a label  16 the sums  28 what each is by now  40 how many ones each
						   52 those  76 the new index  80 the biggest numbers */
	leaq	(%rsp), %rdi
	xorl	%eax, %eax
	movl	$15, %ecx
	rep stosq
	movq	$0, oFn(%rip)
	movq	$0, oFln(%rip)
	leaq	oFm(%rip), %rdi
	movl	$7, %ecx
	rep stosq
	leaq	oV(%rip), %r12
	movq	%rbx, %r13
	subq	%r12, %r13			/* the label */
	movl	$64, %eax			/* one comes to it from above */
1:	movl	%eax, %ecx
	movl	NX(%r12,%rcx), %eax
	testl	%eax, %eax
	je	.Lfo_no
	cmpl	%r13d, %eax
	jne	1b
	cmpb	$O_JMP, (%r12,%rcx)
	jne	.Lfo_no
	cmpl	%r13d, IM(%r12,%rcx)
	jne	.Lfo_no
	movl	%r13d, %ebx			/* its question, and by it the index */
2:	movl	NX(%r12,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lfo_no
	cmpb	$O_BR, (%r12,%rbx)
	jne	2b
	cmpl	%r13d, IM(%r12,%rbx)
	jne	.Lfo_no
	testb	$F_FLO, FL(%r12,%rbx)
	jne	.Lfo_no
	movzbl	CC(%r12,%rbx), %eax
	cmpl	$12, %eax
	je	21f
	cmpl	$14, %eax
	jne	.Lfo_no
21:	movl	%ebx, 4(%rsp)
	movl	B(%r12,%rbx), %eax
	call	.Lfo_before
	jne	.Lfo_no
	movl	A(%r12,%rbx), %eax
22:	cmpb	$O_PHI, (%r12,%rax)
	je	23f
	cmpb	$O_ADD, (%r12,%rax)
	jne	.Lfo_no
	movl	A(%r12,%rax), %eax
	jmp	22b
23:	cmpb	$0, TY(%r12,%rax)
	jne	.Lfo_no
	movl	%eax, (%rsp)
	movl	%r13d, %ebx
.Lfo_next:
	movl	NX(%r12,%rbx), %ebx
	movzbl	(%r12,%rbx), %ecx
	cmpl	$O_JMP, %ecx			/* to the next one, that is a label */
	jne	3f
	movl	NX(%r12,%rbx), %eax
	cmpl	%eax, IM(%r12,%rbx)
	jne	.Lfo_no
	cmpl	$0, MV(%r12,%rbx)
	jne	.Lfo_no
	cmpb	$O_LABEL, (%r12,%rax)
	jne	.Lfo_no
	cmpb	$0, CC(%r12,%rax)
	jne	.Lfo_no
	movl	%eax, %ebx
	jmp	.Lfo_next
3:	cmpl	$O_BR, %ecx
	je	.Lfo_br
	testb	$F_LIVE, FL(%r12,%rbx)
	je	.Lfo_next
	cmpb	$0, TY(%r12,%rbx)
	jne	.Lfo_no
	cmpl	$O_PHI, %ecx
	jne	4f
	movl	%ebx, %eax
	call	.Lfo_new
	cmpl	(%rsp), %ebx
	jne	31f
	movq	$1, 16(%r9)
	jmp	.Lfo_next
31:	movl	8(%rsp), %ecx
	cmpl	$NFSUMS, %ecx
	jae	.Lfo_no
	incl	8(%rsp)
	movl	%ebx, 16(%rsp,%rcx,4)
	movl	%ebx, 28(%rsp,%rcx,4)
	incl	%ecx
	movl	%ecx, 4(%r9)
	jmp	.Lfo_next
4:	cmpl	$O_ADD, %ecx
	je	5f
	cmpl	$O_SUB, %ecx
	je	5f
	cmpl	$O_MUL, %ecx
	je	6f
	cmpl	$O_LEA, %ecx
	je	7f
	cmpl	$O_MORE, %ecx
	je	8f
	cmpl	$O_BOUND, %ecx
	je	.Lfo_bound
	cmpl	$O_ELEM, %ecx
	jne	.Lfo_no
	movl	(%rsp), %eax
	cmpl	%eax, B(%r12,%rbx)
	jne	.Lfo_no
	movl	A(%r12,%rbx), %eax
	call	.Lfo_before
	jne	.Lfo_no
	movl	oFln(%rip), %r14d
	leaq	oFl(%rip), %rcx
	xorl	%edx, %edx
41:	cmpl	%r14d, %edx
	jae	42f
	cmpl	%eax, (%rcx,%rdx,8)
	je	43f
	incl	%edx
	jmp	41b
42:	cmpl	$4, %edx
	jae	.Lfo_no
	incl	oFln(%rip)
	movl	%eax, (%rcx,%rdx,8)
	movl	$0, 4(%rcx,%rdx,8)
43:	movl	%edx, %r14d
	movl	%ebx, %eax
	call	.Lfo_new
	movq	$1, 32(%r9,%r14,8)
	call	.Lfo_big
	jmp	.Lfo_next
.Lfo_bound:					/* j is below something: it is asked once, for the last one */
	movl	(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	.Lfo_no
	movl	B(%r12,%rbx), %eax
	call	.Lfo_before
	jne	.Lfo_no
	movl	104(%rsp), %ecx
	xorl	%edx, %edx
44:	cmpl	%ecx, %edx
	jae	45f
	cmpl	%eax, 80(%rsp,%rdx,4)
	je	.Lfo_next
	incl	%edx
	jmp	44b
45:	cmpl	$4, %edx
	jae	.Lfo_no
	movl	%eax, 80(%rsp,%rdx,4)
	incl	104(%rsp)
	jmp	.Lfo_next
5:	movl	B(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r15
	movl	A(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r14
	cmpb	$O_ADD, (%r12,%rbx)
	jne	51f
	cmpl	$0, 4(%r15)
	je	51f
	xchgq	%r14, %r15
51:	cmpl	$0, 4(%r15)			/* only one sum */
	jne	.Lfo_no
	call	.Lfo_last
	movl	4(%r14), %ecx
	testl	%ecx, %ecx
	je	511f
	movl	$8, %esi			/* what is added now goes the same way as what was added before */
510:	movq	(%r14,%rsi), %rax
	movq	%rax, %rdx
	negq	%rdx
	cmpb	$O_SUB, (%r12,%rbx)
	cmovneq	%rax, %rdx
	testq	%rdx, %rdx
	jns	5101f
	movl	$1, oFneg(%rip)
5101:	addl	$8, %esi
	cmpl	$32, %esi
	jb	510b
	cmpb	$O_SUB, (%r12,%rbx)
	jne	511f
	cmpl	$0, 36(%rsp,%rcx,4)		/* the ones have + */
	jne	.Lfo_no
511:	movl	%ebx, %eax
	call	.Lfo_new
	movl	4(%r14), %ecx
	movl	%ecx, 4(%r9)
	movl	$8, %esi
	xorl	%edi, %edi			/* the signs that there are */
52:	movq	(%r15,%rsi), %rax
	cmpb	$O_SUB, (%r12,%rbx)
	jne	53f
	negq	%rax
53:	addq	(%r14,%rsi), %rax
	movq	%rax, (%r9,%rsi)
	movslq	%eax, %rdx
	cmpq	%rdx, %rax
	jne	.Lfo_no
	testq	%rax, %rax
	je	55f
	js	54f
	orl	$1, %edi
	jmp	55f
54:	orl	$2, %edi
55:	addl	$8, %esi
	cmpl	$64, %esi
	jb	52b
	testl	$2, %edi			/* one with a sign and one without, or one of its own that is below 0: not for nat_fold */
	je	550f
	cmpl	$3, %edi
	je	551f
	cmpl	$0, 4(%r9)
	jne	550f
551:	movl	$1, oFneg(%rip)
550:	call	.Lfo_big
	cmpl	$0, 4(%r9)
	je	.Lfo_next
56:	movl	%ebx, 24(%rsp,%rcx,4)
	jmp	.Lfo_next
6:	movl	B(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r15
	movl	A(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r14
	movl	4(%r14), %eax
	orl	4(%r15), %eax
	jne	.Lfo_no
	cmpl	$0, oFln(%rip)
	jne	.Lfo_scale
	movq	16(%r14), %rax			/* no more than j j */
	imulq	24(%r15), %rax
	movq	24(%r14), %rcx
	imulq	16(%r15), %rcx
	orq	%rcx, %rax
	movq	24(%r14), %rcx
	imulq	24(%r15), %rcx
	orq	%rcx, %rax
	jne	.Lfo_no
	movl	%ebx, %eax
	call	.Lfo_new
	movq	8(%r14), %rax
	imulq	8(%r15), %rax
	movq	%rax, 8(%r9)
	movq	8(%r14), %rax
	imulq	16(%r15), %rax
	movq	16(%r14), %rcx
	imulq	8(%r15), %rcx
	addq	%rcx, %rax
	movq	%rax, 16(%r9)
	movq	8(%r14), %rax
	imulq	24(%r15), %rax
	movq	24(%r14), %rcx
	imulq	8(%r15), %rcx
	addq	%rcx, %rax
	movq	16(%r14), %rcx
	imulq	16(%r15), %rcx
	addq	%rcx, %rax
	movq	%rax, 24(%r9)
	call	.Lfo_big
	jmp	.Lfo_next
.Lfo_scale:					/* with lists: one of them is only a number */
	movl	$2, %edx
61:	movl	$16, %esi
	xorl	%eax, %eax
62:	orq	(%r15,%rsi), %rax
	addl	$8, %esi
	cmpl	$64, %esi
	jb	62b
	testq	%rax, %rax
	je	63f
	xchgq	%r14, %r15
	decl	%edx
	jne	61b
	jmp	.Lfo_no
63:	movl	%ebx, %eax
	call	.Lfo_new
	movl	$8, %esi
64:	movq	(%r14,%rsi), %rax
	imulq	8(%r15), %rax
	jo	.Lfo_no
	movq	%rax, (%r9,%rsi)
	addl	$8, %esi
	cmpl	$64, %esi
	jb	64b
	call	.Lfo_big
	jmp	.Lfo_next
7:	movl	A(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r14
	cmpl	$0, 4(%r14)
	jne	.Lfo_no
	movl	%ebx, %eax
	call	.Lfo_new
	movzbl	CC(%r12,%rbx), %edx
	movl	$8, %esi
71:	movq	(%r14,%rsi), %rax
	imulq	%rdx, %rax
	movq	%rax, (%r9,%rsi)
	addl	$8, %esi
	cmpl	$64, %esi
	jb	71b
	movq	IM(%r12,%rbx), %rax
	addq	%rax, 8(%r9)
	jns	72f
	movl	$1, oFneg(%rip)
72:
	call	.Lfo_big
	jmp	.Lfo_next
8:	movl	A(%r12,%rbx), %eax
	call	.Lfo_get
	movq	%r9, %r14
	movl	4(%r14), %ecx
	testl	%ecx, %ecx
	je	.Lfo_no
	call	.Lfo_last
	movq	8(%r14), %rax
	orq	16(%r14), %rax
	orq	24(%r14), %rax
	js	.Lfo_no
	movl	$1, 108(%rsp)
	movl	36(%rsp,%rcx,4), %edx
	cmpl	$2, %edx
	jae	.Lfo_no
	incl	36(%rsp,%rcx,4)
	leal	-2(%rdx,%rcx,2), %eax
	movl	IM(%r12,%rbx), %r15d
	movl	%r15d, 52(%rsp,%rax,4)
	movl	A(%r12,%r15), %eax		/* j and more, and something that is from before */
	call	.Lfo_side
	movl	%eax, %r8d
	movl	B(%r12,%r15), %eax
	call	.Lfo_side
	orl	%r8d, %eax
	cmpl	$3, %eax
	jne	.Lfo_no
	movzbl	CC(%r12,%r15), %eax
	cmpl	$4, %eax
	je	81f
	subl	$12, %eax
	cmpl	$3, %eax
	ja	.Lfo_no
81:	testb	$F_FLO, FL(%r12,%r15)
	jne	.Lfo_no
	movl	%ebx, %eax
	call	.Lfo_new
	movl	4(%r14), %ecx
	movl	%ecx, 4(%r9)
	movups	8(%r14), %xmm0
	movups	%xmm0, 8(%r9)
	movups	24(%r14), %xmm0
	movups	%xmm0, 24(%r9)
	movups	40(%r14), %xmm0
	movups	%xmm0, 40(%r9)
	movq	56(%r14), %rax
	movq	%rax, 56(%r9)
	movl	%ebx, 24(%rsp,%rcx,4)
	jmp	.Lfo_next
.Lfo_br:
	cmpl	4(%rsp), %ebx
	jne	.Lfo_no
	cmpl	$0, 8(%rsp)
	je	.Lfo_no
	movl	MV(%r12,%rbx), %r14d		/* each gets its new one */
	xorl	%r15d, %r15d
1:	testl	%r14d, %r14d
	je	3f
	leaq	oM(%rip), %rcx
	movl	(%rcx,%r14), %edx
	movl	4(%rcx,%r14), %eax
	movl	8(%rcx,%r14), %r14d
	incl	%r15d
	cmpl	(%rsp), %edx
	jne	2f
	movl	%eax, 76(%rsp)
	call	.Lfo_get
	cmpl	$0, 4(%r9)
	jne	.Lfo_no
	cmpq	$1, 16(%r9)
	jne	.Lfo_no
	cmpq	$0, 24(%r9)
	jne	.Lfo_no
	cmpq	$1, 8(%r9)
	jl	.Lfo_no
	jmp	1b
2:	xorl	%ecx, %ecx
21:	cmpl	8(%rsp), %ecx
	jae	.Lfo_no
	cmpl	%edx, 16(%rsp,%rcx,4)
	je	22f
	incl	%ecx
	jmp	21b
22:	cmpl	%eax, 28(%rsp,%rcx,4)
	jne	.Lfo_no
	jmp	1b
3:	movl	8(%rsp), %eax
	incl	%eax
	cmpl	%eax, %r15d
	jne	.Lfo_no
	cmpl	$0, 76(%rsp)
	je	.Lfo_no
	movl	A(%r12,%rbx), %eax
	call	.Lfo_get
	cmpl	$0, 4(%r9)
	jne	.Lfo_no
	cmpq	$1, 16(%r9)
	jne	.Lfo_no
	cmpq	$0, 24(%r9)
	jne	.Lfo_no
	movq	%r9, %r15
	cmpl	$0, oFln(%rip)
	jne	.Lfo_lin
	cmpl	$0, 104(%rsp)
	jne	.Lfo_no
	cmpl	$0, oFneg(%rip)
	jne	.Lfo_no
	call	.Lfo_far
	jmp	9f
.Lfo_far:					/* more than 64 to go? */
	subq	$8, %rsp
	xorl	%edi, %edi
	movl	B(%r12,%rbx), %eax
	call	oload
	movl	16(%rsp), %eax
	call	owhere
	ENC	0x2b|W, $0, %eax
	movl	$7, %edi
	xorl	%edx, %edx
	movl	$64, %ecx
	call	oimmop
	call	jnewl
	movl	%eax, 16+12(%rsp)
	movl	%eax, %esi
	movl	$12, %eax
	call	jjump
	addq	$8, %rsp
	movl	8(%rsp), %eax
	xorl	%edi, %edi
	jmp	.Lfo_put
9:
	movl	B(%r12,%rbx), %eax
	movl	$8, %edi
	call	.Lfo_put
	movl	76(%rsp), %eax
	call	.Lfo_get
	movq	8(%r9), %rcx
	movl	$16, %edi
	call	.Lfo_imm
	movq	8(%r15), %rcx
	movl	$24, %edi
	call	.Lfo_imm
	movslq	8(%rsp), %rcx
	movl	$32, %edi
	call	.Lfo_imm
	xorl	%ecx, %ecx
	cmpb	$14, CC(%r12,%rbx)
	sete	%cl
	movl	$40, %edi
	call	.Lfo_imm
	movq	oFm+0(%rip), %rcx
	movl	$48, %edi
	call	.Lfo_imm
	movq	oFm+8(%rip), %rcx
	movl	$56, %edi
	call	.Lfo_imm
	movq	oFm+16(%rip), %rcx
	movl	$64, %edi
	call	.Lfo_imm
	xorl	%ebx, %ebx
4:	cmpl	8(%rsp), %ebx
	jae	7f
	imull	$NFS, %ebx, %r15d
	addl	$NFA, %r15d
	movl	16(%rsp,%rbx,4), %eax
	movl	%r15d, %edi
	call	.Lfo_put
	movl	28(%rsp,%rbx,4), %eax
	call	.Lfo_get
	movq	%r9, %r14
	movq	8(%r14), %rcx
	leal	8(%r15), %edi
	call	.Lfo_imm
	movq	16(%r14), %rcx
	leal	16(%r15), %edi
	call	.Lfo_imm
	movq	24(%r14), %rcx
	leal	24(%r15), %edi
	call	.Lfo_imm
	addl	$32, %r15d
	xorl	%ebp, %ebp
5:	cmpl	40(%rsp,%rbx,4), %ebp
	jae	6f
	leal	(%rbp,%rbx,2), %eax
	movl	52(%rsp,%rax,4), %r14d		/* the question */
	movzbl	CC(%r12,%r14), %ecx
	movl	A(%r12,%r14), %eax
	call	.Lfo_side
	cmpl	$1, %eax
	je	51f
	/* the index is the second one: the other way round */
	movl	B(%r12,%r14), %eax
	call	.Lfo_get
	cmpl	$4, %ecx
	je	50f
	xorl	$3, %ecx			/* < and >, >= and <= */
50:	movl	A(%r12,%r14), %r14d
	jmp	52f
51:	movl	A(%r12,%r14), %eax
	call	.Lfo_get
	movl	B(%r12,%r14), %r14d
52:	movq	8(%r9), %r9
	pushq	%r9
	pushq	%r9
	movl	%r15d, %edi
	call	.Lfo_imm
	popq	%rcx
	popq	%rcx
	leal	8(%r15), %edi
	call	.Lfo_imm
	movl	%r14d, %eax
	leal	16(%r15), %edi
	call	.Lfo_put
	addl	$24, %r15d
	incl	%ebp
	jmp	5b
6:	cmpl	$2, %ebp
	jae	61f
	xorl	%ecx, %ecx
	movl	%r15d, %edi
	call	.Lfo_imm
61:	incl	%ebx
	jmp	4b
7:	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	leaq	nat_fold(%rip), %rdi
	call	jcallq
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_take
	xorl	%ebx, %ebx
8:	cmpl	8(%rsp), %ebx
	jae	81f
	imull	$NFS, %ebx, %edi
	addl	$NFA, %edi
	movl	16(%rsp,%rbx,4), %eax
	call	.Lfo_take
	incl	%ebx
	jmp	8b
81:	movl	12(%rsp), %edi
	call	jhere
.Lfo_no:
	OUT	120
/* the same, with lists */
.Lfo_lin:
	cmpl	$0, 108(%rsp)			/* no ones there, no j; one more each time */
	jne	.Lfo_no
	movl	oFm+8(%rip), %eax
	orl	oFm+16(%rip), %eax
	cmpl	$1, %eax
	ja	.Lfo_no
	cmpb	$12, CC(%r12,%rbx)
	jne	.Lfo_no
	cmpq	$1, 8(%r15)
	jne	.Lfo_no
	movl	76(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	.Lfo_no
	movl	oFm+24(%rip), %eax		/* the numbers together: up to 1024 */
	addl	oFm+32(%rip), %eax
	addl	oFm+40(%rip), %eax
	addl	oFm+48(%rip), %eax
	cmpl	$1024, %eax
	ja	.Lfo_no
	xorl	%ebp, %ebp			/* the sums: of what there is in lists */
1:	movl	28(%rsp,%rbp,4), %eax
	call	.Lfo_get
	cmpq	$0, 16(%r9)
	jne	.Lfo_no
	incl	%ebp
	cmpl	8(%rsp), %ebp
	jb	1b
	cmpl	$1, %ebp			/* one list as it is: odots does it */
	jne	2f
	cmpl	$1, oFln(%rip)
	jne	2f
	cmpq	$0, 8(%r9)
	jne	2f
	cmpq	$1, 32(%r9)
	je	.Lfo_no
2:	call	.Lfo_far
	movl	B(%r12,%rbx), %eax
	movl	$8, %edi
	call	.Lfo_put
	movslq	8(%rsp), %rcx
	movl	$16, %edi
	call	.Lfo_imm
	movslq	oFln(%rip), %rcx
	movl	$24, %edi
	call	.Lfo_imm
	xorl	%ebp, %ebp
3:	leaq	oFl(%rip), %rcx
	movl	(%rcx,%rbp,8), %eax
	leal	32(,%rbp,8), %edi
	call	.Lfo_put
	incl	%ebp
	cmpl	oFln(%rip), %ebp
	jb	3b
	xorl	%ebp, %ebp			/* who j has to be below of */
4:	cmpl	104(%rsp), %ebp
	jae	5f
	movl	80(%rsp,%rbp,4), %eax
	leal	64(,%rbp,8), %edi
	call	.Lfo_put
	incl	%ebp
	jmp	4b
5:	cmpl	$4, %ebp
	jae	6f
	movl	B(%r12,%rbx), %eax
	leal	64(,%rbp,8), %edi
	call	.Lfo_put
	incl	%ebp
	jmp	5b
6:	xorl	%ebp, %ebp
7:	imull	$56, %ebp, %r15d
	addl	$96, %r15d
	movl	16(%rsp,%rbp,4), %eax
	movl	%r15d, %edi
	call	.Lfo_put
	movl	28(%rsp,%rbp,4), %eax
	call	.Lfo_get
	movq	%r9, %r14
	movq	8(%r14), %rcx
	leal	8(%r15), %edi
	call	.Lfo_imm
	movl	$32, %r13d
8:	movq	(%r14,%r13), %rcx
	leal	-16(%r15,%r13), %edi
	call	.Lfo_imm
	addl	$8, %r13d
	cmpl	$64, %r13d
	jb	8b
	incl	%ebp
	cmpl	8(%rsp), %ebp
	jb	7b
	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	leaq	nat_lin(%rip), %rdi
	call	jcallq
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_take
	xorl	%ebp, %ebp
81:	imull	$56, %ebp, %edi
	addl	$96, %edi
	movl	16(%rsp,%rbp,4), %eax
	call	.Lfo_take
	incl	%ebp
	cmpl	8(%rsp), %ebp
	jb	81b
	movl	12(%rsp), %edi
	call	jhere
	jmp	.Lfo_no
/* the value eax to edi of nat_fa, and from there to its place */
.Lfo_put:
	pushq	%rdi
	xorl	%edi, %edi
	call	oload
	EM	0x48,0x89,0x04,0x25
	popq	%rax
	addl	$nat_fa, %eax
	jmp	je4
.Lfo_take:
	pushq	%rax
	pushq	%rdi
	EM	0x48,0x8b,0x04,0x25
	popq	%rax
	addl	$nat_fa, %eax
	call	je4
	popq	%rax
	movl	RG(%r12,%rax), %edi
	xorl	%esi, %esi
	jmp	omov
/* the number rcx to edi of nat_fa: it has no more than 32 bits */
.Lfo_imm:
	pushq	%rcx
	pushq	%rdi
	EM	0x48,0xc7,0x04,0x25
	popq	%rax
	addl	$nat_fa, %eax
	call	je4
	popq	%rax
	jmp	je4
/* is the value eax from before the loop? > ZF */
.Lfo_before:
	cmpb	$O_CONST, (%r12,%rax)
	je	1f
	movl	PS(%r12,%rax), %ecx
	cmpl	PS(%r12,%r13), %ecx
	jae	2f
	cmpl	%ecx, %ecx
	ret
2:	testl	%esp, %esp
1:	ret
/* the value eax in a question > eax 1 it is j and more  2 it is from before  0 something else. rcx r8 are kept */
.Lfo_side:
	pushq	%rcx
	call	.Lfo_before
	popq	%rcx
	jne	1f
	movl	$2, %eax
	ret
1:	leaq	oFv(%rip), %r9
	movl	oFn(%rip), %edx
2:	decl	%edx
	js	3f
	cmpl	(%r9), %eax
	je	4f
	addq	$72, %r9
	jmp	2b
4:	cmpl	$0, 4(%r9)
	jne	3f
	cmpq	$1, 16(%r9)
	jne	3f
	cmpq	$0, 24(%r9)
	jne	3f
	movl	$1, %eax
	ret
3:	xorl	%eax, %eax
	ret
/* a new one for the step eax > r9 */
.Lfo_new:
	movslq	oFn(%rip), %r9
	cmpl	$24, %r9d
	jae	.Lfo_bad
	incl	oFn(%rip)
	leaq	(%r9,%r9,8), %r9
	leaq	oFv(%rip), %rdx
	leaq	(%rdx,%r9,8), %r9
	movl	%eax, (%r9)
	movl	$0, 4(%r9)
	pxor	%xmm0, %xmm0
	movups	%xmm0, 8(%r9)
	movups	%xmm0, 24(%r9)
	movups	%xmm0, 40(%r9)
	movups	%xmm0, 56(%r9)
	ret
/* what the step eax is > r9. When nobody knows, the loop stays as it is. rcx is kept */
.Lfo_get:
	leaq	oFv(%rip), %r9
	movl	oFn(%rip), %edx
1:	decl	%edx
	js	2f
	cmpl	(%r9), %eax
	je	3f
	addq	$72, %r9
	jmp	1b
2:	cmpb	$O_CONST, (%r12,%rax)
	jne	.Lfo_bad
	movq	IM(%r12,%rax), %rdx
	shrq	$31, %rdx
	jne	.Lfo_bad
	cmpl	$24, oFn(%rip)
	jae	.Lfo_bad
	pushq	IM(%r12,%rax)
	call	.Lfo_new
	popq	8(%r9)
3:	ret
/* the sum r14 has to be what it is by now */
.Lfo_last:
	movl	4(%r14), %ecx
	testl	%ecx, %ecx
	je	1f
	movl	(%r14), %eax
	cmpl	%eax, 8+24(%rsp,%rcx,4)
	jne	.Lfo_bad
1:	ret
/* what r9 is, among the biggest, without signs. ecx is kept */
.Lfo_big:
	movl	$8, %esi
1:	movq	(%r9,%rsi), %rax
	movq	%rax, %rdx
	negq	%rdx
	cmovns	%rdx, %rax
	movq	%rax, %rdx
	shrq	$31, %rdx
	jne	.Lfo_bad
	leaq	oFm-8(%rip), %rdx
	cmpq	%rax, (%rdx,%rsi)
	jae	2f
	movq	%rax, (%rdx,%rsi)
2:	addl	$8, %esi
	cmpl	$64, %esi
	jb	1b
	ret
.Lfo_bad:					/* called from the function itself */
	addq	$8, %rsp
	jmp	.Lfo_no

/* ---- loops done four numbers at a time ------------------------------------------------------------------------------------------------
 *
 * A loop of whole numbers without jumps in it, where the only things that go from one round to the next are: indexes (j+s), sums, how many times
 * something is so, the biggest or the smallest, and random numbers (x*a+c, its last bits). Its rounds are done 16 at a time in registers of four
 * (AVX2), before it; the last rounds are of the loop, as it is.
 *
 * Nothing may go over: what comes from a list or from before the loop is supposed to be below 2^k, and from there it is known between what each
 * step is. That is asked of all those of a block of rounds, at its end; when some number was bigger the block did not happen. It is made twice:
 * supposing also that none is below 0, that is asked sooner, and without that. Then the loop does what is left, and it says when something goes over.
 */
	.set	OVN, 160			/* steps at most, and jumps */
	.set	OVE, 24
	.set	OVFM, 1024
	.set	OVQM, 4096
	.set	OVAHEAD, 512
	.set	OVST, 64			/* the longest step */
						/* steps of its own: each of the four is all ones, or zeros */
	.set	O_VCMP, 50			/* the comparison CC (4 = 12 < 15 >) */
	.set	O_VAND, 51			/* both  52 not A, and B  53 one of them */
	.set	O_VANDN, 52
	.set	O_VOR, 53
	.set	O_VSEL, 54			/* A when IM is so, B otherwise */
	.set	O_VPICK, 55			/* B when A is so, 0 otherwise  56 when it is not */
	.set	O_VPICKN, 56
	.set	O_VMAX, 57			/* the biggest of two */
	.set	O_VMIN, 58
	.set	O_VORS, 60			/* -1 when A is so, B otherwise */
	.set	O_VOUT, 59			/* A is not among the IM numbers from the constant B on */
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
ovT:	.skip	32*OMAX				/* of each value: 0 no less than  8 no more than  16 of which loop it is  20 who reads it  24 as a row of four  28 where  29 1 it is part of a sum 2 nobody asks for it, but it may not go over  30 what it is instead */
	.popsection
	.bss
	.balign	32
ovK0:	.skip	32*24				/* four times each number from before the loop */
ovY:	.skip	32*4				/* where random numbers begin */
ovS:	.skip	8*16				/* the registers of who has the loop */
ovR:	.skip	8				/* rounds that are left, and in this block */
ovm:	.skip	8
ovC:	.skip	16*40				/* constants: the first one of the four, and how much more each next one is */
ovP:	.skip	64*8				/* phis: 0 it  4 what it gets  8 what it is: 1 an index 2 a sum 3 how many 4 the biggest or smallest 5 random  12 what is added,
						   or when  16 a number more in each round  20 1 how many times it is not so  24 the step, or a  32 c  40 the bits  48 its register  52 op */
ovL:	.skip	4*OVN
ovE:	.skip	16*OVE				/* jumps: 0 to where  4 which  8 when  12 0 nobody was there  1 it is a place  3 (asked for a phi) */
oven:	.skip	4
ovph:	.skip	4
	.set	OVQ, 4
ovQ:	.skip	32*OVQ				/* what lists get: 0 the step  4 the number  8 when  12 how many the list has  16 the register that says where  20 0 always */
ovqn:	.skip	4
ovfn:	.skip	4				/* sums of Floats */
ovmm:	.skip	4				/* 1 it asks for the biggest of two */
ovt32:	.skip	4				/* a register for the bits of who goes to a list, and 1 */
	.balign	32
ovfb:	.skip	8*OVFM*2			/* what is added to them in a block */
ovG:	.skip	8*16				/* registers that this took from who had them */
ovgp:	.skip	4				/* those that it may take */
ovR0:	.skip	8				/* how many rounds there were, and what each list had */
ovL0:	.skip	8*OVQ
ovV:	.skip	4*24				/* the numbers from before the loop */
ovB:	.skip	8*8				/* lists whose place needs a register: which, where */
ovjs:	.skip	8*40				/* jumps to where the loop is, and to where registers go back to who had them */
ovje:	.skip	8*40
ovpool:	.skip	8
ovhi:	.skip	8
ovcadj:	.skip	8
ovstamp: .skip	4
ovlab:	.skip	4
ovbr:	.skip	4
ovn:	.skip	4
ovpn:	.skip	4
ovmain:	.skip	4				/* 64 times which of ovP is the index of the loop */
ovix:	.skip	4				/* and that of the lists, -1 none */
ovst:	.skip	4				/* how much more it is in each round */
ovk:	.skip	4				/* 2^k */
ovsg:	.skip	4				/* 1 some may be below 0 */
ovM:	.skip	4				/* rounds in a block */
ovhas:	.skip	4				/* it reads lists */
ovcn:	.skip	4
ovvn:	.skip	4
ovbn:	.skip	4
ovjsn:	.skip	4
ovjen:	.skip	4
ovna:	.skip	4				/* so many registers for each sum */
ovfree:	.skip	4
ovbad:	.skip	4
ovu:	.skip	4				/* which four of the 16 */
ovor:	.skip	4
ovtop:	.skip	4
ovrun:	.skip	4				/* phis of which somebody asks what they have in each round: a bit each */
ovrn:	.skip	4				/* so many steps go before what they have is known. -1 there are none */
ovL2:	.skip	4*OVN
	.set	OVH, 32
ovH:	.skip	12*OVH				/* what is asked for in each round, from memory: where, how many times, and its register or -1 */
ovhn:	.skip	4
ovhow:	.skip	4				/* 1 they are being counted  2 some have a register. 0 not in the loop */
ovpass:	.skip	4				/* which of both it will be */
ovpk:	.skip	4				/* the highest register that was needed for a while, and the first of those that stay */
ovlo:	.skip	4
	.text
	.set	V66, 1<<8
	.set	VF3, 2<<8
	.set	VF2, 3<<8
	.set	V0F, 1<<10
	.set	V38, 2<<10
	.set	V3A, 3<<10
	.set	VW, 1<<13
	.set	VL, 1<<14
	.set	VADDQ, 0xd4|V66|V0F|VL
	.set	VSUBQ, 0xfb|V66|V0F|VL
	.set	VAND, 0xdb|V66|V0F|VL
	.set	VOR, 0xeb|V66|V0F|VL
	.set	VANDN, 0xdf|V66|V0F|VL
	.set	VXOR, 0xef|V66|V0F|VL
	.set	VMULDQ, 0x28|V66|V38|VL
	.set	VMULUDQ, 0xf4|V66|V0F|VL
	.set	VGTQ, 0x37|V66|V38|VL
	.set	VEQQ, 0x29|V66|V38|VL
	.set	VMAXSD, 0x3d|V66|V38|VL
	.set	VMINSD, 0x39|V66|V38|VL
	.set	VBLEND, 0x4b|V66|V3A|VL
	.set	VSHQ, 0x73|V66|V0F|VL
	.set	VTEST, 0x17|V66|V38|VL
	.set	VBCQ, 0x59|V66|V38|VL
	.set	VLDU, 0x6f|VF3|V0F|VL
	.set	VADDPD, 0x58|V66|V0F|VL
	.set	VMULPD, 0x59|V66|V0F|VL
	.set	VSUBPD, 0x5c|V66|V0F|VL
	.set	VDIVPD, 0x5e|V66|V0F|VL
	.set	VCMPPD, 0xc2|V66|V0F|VL
	.set	VMSK, 0x50|V66|V0F|VL
	.set	VPERMD, 0x36|V66|V38|VL
	.set	VSTU, 0x7f|VF3|V0F|VL
	.set	VPBLD, 0x02|V66|V3A|VL
	.set	VMOVQX, 0x6e|V66|V0F|VW
	.set	VMOVQR, 0x7e|V66|V0F|VW
	.set	VEXT, 0x39|V66|V3A|VL
	.set	VUNPH, 0x6d|V66|V0F
	.set	VPERQ, 0x00|V66|V3A|VW|VL
	.set	VPER2, 0x46|V66|V3A|VL
	.set	VFMPD, 0xb8|V66|V38|VW|VL
	.set	VSDST, 0x11|VF2|V0F
	.set	VSDLD, 0x10|VF2|V0F
	.macro	VX op, d, v, m
	movl	\m, %ecx
	movl	\v, %edx
	movl	\d, %esi
	movl	$(\op), %edi
	call	vx
	.endm
	.macro	TOLOOP cc				/* to the loop as it is */
	movl	$\cc, %eax
	leaq	ovjs(%rip), %rsi
	leaq	ovjsn(%rip), %rdi
	call	ovjmp
	.endm
	.macro	TOEND cc				/* and registers back before */
	movl	$\cc, %eax
	leaq	ovje(%rip), %rsi
	leaq	ovjen(%rip), %rdi
	call	ovjmp
	.endm

/* an instruction of AVX: edi which, esi edx registers, ecx the last one, or an address */
vx:
	pushq	%rbx
	movq	jp(%rip), %r11
	movl	%esi, %eax
	shrl	$3, %eax
	xorl	$1, %eax
	shll	$7, %eax
	orl	$0x40, %eax
	movl	%edi, %ebx
	shrl	$10, %ebx
	andl	$3, %ebx
	orl	%ebx, %eax
	cmpl	$8, %ecx
	jb	1f
	cmpl	$16, %ecx
	jb	2f
1:	orl	$0x20, %eax
2:	movb	$0xc4, (%r11)
	movb	%al, 1(%r11)
	call	9f
	movb	%dil, 3(%r11)
	andl	$7, %esi
	shll	$3, %esi
	cmpl	$16, %ecx
	jae	3f
	andl	$7, %ecx
	leal	0xc0(%rsi,%rcx), %eax
	movb	%al, 4(%r11)
	addq	$5, jp(%rip)
	popq	%rbx
	ret
3:	orl	$4, %esi
	movb	%sil, 4(%r11)
	movb	$0x25, 5(%r11)
	movl	%ecx, 6(%r11)
	addq	$10, jp(%rip)
	popq	%rbx
	ret
9:	movl	%edx, %eax
	notl	%eax
	andl	$15, %eax
	shll	$3, %eax
	movl	%edi, %ebx
	shrl	$8, %ebx
	andl	$3, %ebx
	orl	%ebx, %eax
	movl	%edi, %ebx
	shrl	$14, %ebx
	andl	$1, %ebx
	leal	(%rax,%rbx,4), %eax
	movl	%edi, %ebx
	shrl	$13, %ebx
	andl	$1, %ebx
	shll	$7, %ebx
	orl	%ebx, %eax
	movb	%al, 2(%r11)
	ret
/* vmovdqu (edi VLDU or VSTU) of the register esi, and the place ecx + 8 rdx + r8d */
vxlist:
	pushq	%rbx
	movl	%esi, %eax
	shrl	$3, %eax
	xorl	$1, %eax
	shll	$7, %eax
	orl	$0x40, %eax
	movl	%edi, %ebx
	shrl	$10, %ebx
	andl	$3, %ebx
	orl	%ebx, %eax
	call	8f
	xorl	%edx, %edx
	call	9b
	movb	%dil, 3(%r11)
	andl	$7, %esi
	andl	$7, %ecx
	leal	0x84(,%rsi,8), %eax
	movb	%al, 4(%r11)
	leal	0xd0(%rcx), %eax
	movb	%al, 5(%r11)
	movl	%r8d, 6(%r11)
	addq	$10, jp(%rip)
	popq	%rbx
	ret
8:	movq	jp(%rip), %r11
	cmpl	$8, %ecx
	jae	1f
	orl	$0x20, %eax
1:	movb	$0xc4, (%r11)
	movb	%al, 1(%r11)
	ret
/* prefetchw of that place */
vxsoon:
	movq	jp(%rip), %r11
	cmpl	$8, %ecx
	jb	1f
	movb	$0x41, (%r11)
	incq	%r11
1:	movl	$0x8c0d0f, (%r11)
	andl	$7, %ecx
	leal	0xd0(%rcx), %eax
	movb	%al, 3(%r11)
	movl	%r8d, 4(%r11)
	addq	$8, %r11
	movq	%r11, jp(%rip)
	ret
/* the same, and the place is ecx + r8d */
vxbase:
	pushq	%rbx
	movl	%esi, %eax
	shrl	$3, %eax
	xorl	$1, %eax
	shll	$7, %eax
	orl	$0x41, %eax
	call	8b
	xorl	%edx, %edx
	call	9b
	movb	%dil, 3(%r11)
	andl	$7, %esi
	andl	$7, %ecx
	leal	0x80(%rcx,%rsi,8), %eax
	movb	%al, 4(%r11)
	movl	%r8d, 5(%r11)
	addq	$9, jp(%rip)
	popq	%rbx
	ret
/* a shift: edi 2 right 6 left, esi the register, edx where it goes, ecx how much */
vxsh:	pushq	%rcx
	movl	%esi, %ecx
	movl	%edi, %esi
	movl	$VSHQ, %edi
	call	vx
	popq	%rcx
	jmp	ovb1
/* the byte ecx */
ovb1x:	pushq	%rax
	call	ovb1
	popq	%rax
	ret
ovb1:	movq	jp(%rip), %r11
	movb	%cl, (%r11)
	incq	jp(%rip)
	ret
/* a jump on eax to one of the places at rsi, that the numbers at rdi count */
ovjmp:	movq	jp(%rip), %r11
	movb	$0x0f, (%r11)
	orl	$0x80, %eax
	movb	%al, 1(%r11)
	addq	$6, jp(%rip)
	leaq	2(%r11), %rax
	movslq	(%rdi), %rcx
	cmpl	$39, %ecx
	jae	1f
	movq	%rax, (%rsi,%rcx,8)
	incl	(%rdi)
	ret
1:	movl	$1, ovbad(%rip)
	ret
/* those at rsi, edi of them, come here */
ovhere:	movq	jp(%rip), %rcx
1:	decl	%edi
	js	2f
	movq	(%rsi,%rdi,8), %rax
	movq	%rcx, %rdx
	subq	%rax, %rdx
	subq	$4, %rdx
	movl	%edx, (%rax)
	jmp	1b
2:	ret

/* what is known of the value eax > rax */
ovt:	pushq	%rcx
	shrl	$1, %eax
	leaq	ovT(%rip), %rcx
	addq	%rcx, %rax
	popq	%rcx
	ret
/* ZF: is eax of the loop? */
ovin:	pushq	%rcx
	pushq	%rax
	call	ovt
	movl	ovstamp(%rip), %ecx
	cmpl	%ecx, 16(%rax)
	popq	%rax
	popq	%rcx
	ret
/* is eax a constant? CF, and rcx it */
ovconst: pushq	%rax
	leaq	oV(%rip), %rcx
	addq	%rcx, %rax
	cmpb	$O_CONST, (%rax)
	jne	1f
	movq	IM(%rax), %rcx
	popq	%rax
	stc
	ret
1:	popq	%rax
	clc
	ret
/* eax is an index and rdx more: > rax which of ovP, or 0 */
ovindex:
	xorl	%edx, %edx
	call	ovin
	jne	8f
	leaq	oV(%rip), %rcx
	addq	%rax, %rcx
	cmpb	$O_PHI, (%rcx)
	je	3f
	movl	A(%rcx), %eax
	movl	B(%rcx), %esi
	cmpb	$O_ADD, (%rcx)
	je	1f
	cmpb	$O_SUB, (%rcx)
	jne	8f
	leaq	oV(%rip), %rcx
	cmpb	$O_CONST, (%rcx,%rsi)
	jne	8f
	subq	IM(%rcx,%rsi), %rdx
	jmp	2f
1:	leaq	oV(%rip), %rcx
	cmpb	$O_CONST, (%rcx,%rsi)
	jne	8f
	movq	IM(%rcx,%rsi), %rdx
2:	cmpb	$O_PHI, (%rcx,%rax)
	jne	8f
	call	ovin
	jne	8f
	leaq	1<<20(%rdx), %rcx
	cmpq	$1<<21, %rcx
	ja	8f
3:	movl	ovpn(%rip), %ecx
	movl	%eax, %esi
	leaq	ovP(%rip), %rax
4:	decl	%ecx
	js	8f
	cmpl	%esi, (%rax)
	je	5f
	addq	$64, %rax
	jmp	4b
5:	cmpl	$1, 8(%rax)
	jne	8f
	ret
8:	xorl	%eax, %eax
	ret
ovneed:	call	ovmap
	call	ovin
	jne	1f
	call	ovt
	incl	24(%rax)
1:	ret
/* eax, or what it is in a line without jumps */
ovmap:	pushq	%rcx
	pushq	%rax
	call	ovin
	jne	1f
	call	ovt
	movzwl	30(%rax), %ecx
	testl	%ecx, %ecx
	je	1f
	shll	$6, %ecx
	movl	%ecx, (%rsp)
1:	popq	%rax
	popq	%rcx
	ret
/* the step eax goes to the list */
ovadd:	pushq	%rcx
	pushq	%rdx
	pushq	%rax
	call	ovt
	movl	ovstamp(%rip), %ecx
	movl	%ecx, 16(%rax)
	movq	$0, 20(%rax)
	movl	$0, 28(%rax)
	movl	ovn(%rip), %ecx
	cmpl	$OVN-1, %ecx
	jb	1f
	movl	$1, ovbad(%rip)
	jmp	2f
1:	incl	ovn(%rip)
	leaq	ovL(%rip), %rdx
	movl	(%rsp), %eax
	movl	%eax, (%rdx,%rcx,4)
2:	popq	%rax
	popq	%rdx
	popq	%rcx
	ret
/* a new one: edi what, esi edx of which > eax */
ovnew:	pushq	%rcx
	pushq	%r8
	pushq	%r9
	call	onew
	call	ovadd
	popq	%r9
	popq	%r8
	popq	%rcx
	ret
/* the comparison edi > eax, when it is so; bit 0 of it: when that is not so. (As all that follows: 0 is always) */
ovpcmp:
	pushq	%rbx
	leaq	oV(%rip), %rbx
	addq	%rdi, %rbx
	movzbl	CC(%rbx), %ecx
	xorl	%eax, %eax
	testb	$F_FLO, FL(%rbx)
	je	10f
	leal	-2(%rcx), %edx			/* 2 3 6 7: < >= <= > */
	andl	$-5, %edx
	cmpl	$1, %edx
	jbe	3f
	movl	$1, ovbad(%rip)
	jmp	3f
10:	cmpl	$5, %ecx
	jne	1f
	movl	$4, %ecx
	incl	%eax
1:	cmpl	$13, %ecx
	jne	2f
	movl	$12, %ecx
	incl	%eax
2:	cmpl	$14, %ecx
	jne	3f
	movl	$15, %ecx
	incl	%eax
3:	pushq	%rax
	movl	%ecx, %edi
	shll	$24, %edi
	orl	$O_VCMP, %edi
	movzbl	FL(%rbx), %esi
	andl	$F_FLO, %esi
	shll	$16, %esi
	orl	%esi, %edi
	movl	A(%rbx), %esi
	movl	B(%rbx), %edx
	call	ovnew
	leaq	oV(%rip), %rcx
	movl	$1, US(%rcx,%rax)		/* how much it takes */
	popq	%rcx
	orl	%ecx, %eax
	popq	%rbx
	ret
/* esi and edx are so > eax */
ovpand:
	movl	%esi, %eax
	testl	%edx, %edx
	je	9f
	movl	%edx, %eax
	testl	%esi, %esi
	je	9f
	cmpl	%esi, %edx
	je	9f
	call	ovpin
	testl	%eax, %eax
	jne	9f
	pushq	%rbx
	movl	%esi, %eax			/* what they take */
	andl	$-2, %eax
	leaq	oV(%rip), %rcx
	movl	US(%rcx,%rax), %ebx
	movl	%edx, %eax
	andl	$-2, %eax
	addl	US(%rcx,%rax), %ebx
	incl	%ebx
	xorl	%ecx, %ecx
	testl	$1, %esi
	je	1f
	testl	$1, %edx
	je	2f
	movl	$O_VOR, %edi			/* not a, not b: not (a or b) */
	incl	%ecx
	jmp	4f
1:	testl	$1, %edx
	je	3f
	xchgl	%esi, %edx
2:	movl	$O_VANDN, %edi			/* esi is the one that is not so */
	jmp	4f
3:	movl	$O_VAND, %edi
4:	andl	$-2, %esi
	andl	$-2, %edx
	pushq	%rcx
	call	ovnew
	leaq	oV(%rip), %rcx
	movl	%ebx, US(%rcx,%rax)
	popq	%rcx
	orl	%ecx, %eax
	popq	%rbx
9:	ret
/* x > a and x < b, both constants: one question, as x - a - 1 without a sign > eax 0 it is not that. The others are kept */
ovpin:
	pushq	%rbx
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	pushq	%r8
	leaq	oV(%rip), %rbx
	movl	%esi, %eax
	orl	%edx, %eax
	testl	$1, %eax
	jne	8f
	cmpb	$O_VCMP, (%rbx,%rsi)
	jne	8f
	cmpb	$O_VCMP, (%rbx,%rdx)
	jne	8f
	movzbl	FL(%rbx,%rsi), %eax
	orb	FL(%rbx,%rdx), %al
	testb	$F_FLO, %al
	jne	8f
	cmpb	$15, CC(%rbx,%rsi)		/* esi x > a, edx x < b */
	je	1f
	xchgl	%esi, %edx
1:	cmpb	$15, CC(%rbx,%rsi)
	jne	8f
	cmpb	$12, CC(%rbx,%rdx)
	jne	8f
	movl	A(%rbx,%rsi), %eax
	cmpl	%eax, A(%rbx,%rdx)
	jne	8f
	pushq	%rax
	movl	B(%rbx,%rsi), %eax
	call	ovconst
	popq	%rax
	jnc	8f
	movq	%rcx, %r8
	movl	B(%rbx,%rdx), %eax
	call	ovconst
	jnc	8f
	leaq	1(%r8), %rdx
	subq	%rdx, %rcx			/* so many are between them */
	jo	8f
	cmpq	$1, %rcx
	jl	8f
	movq	%rdx, %rax			/* both far from the ends */
	sarq	$61, %rax
	incq	%rax
	cmpq	$1, %rax
	ja	8f
	movq	%rcx, %rax
	shrq	$61, %rax
	jne	8f
	pushq	%rcx
	pushq	A(%rbx,%rsi)
	movq	%rdx, %rsi
	call	ovcon
	movl	%eax, %edx
	popq	%rsi
	movl	%esi, %esi
	movl	$O_VOUT, %edi
	call	ovnew
	popq	%rcx
	movq	%rcx, IM(%rbx,%rax)
	movl	$1, US(%rbx,%rax)
	orl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%r8
	popq	%rsi
	popq	%rdx
	popq	%rcx
	popq	%rbx
	ret
/* when esi is so A = edx, and otherwise ecx > eax */
ovpsel:
	movl	%edx, %eax
	testl	%esi, %esi
	je	9f
	cmpl	%ecx, %edx
	je	9f
	testl	$1, %esi
	je	1f
	xchgl	%edx, %ecx
1:	andl	$-2, %esi
	call	ovpmax
	testl	%eax, %eax
	jne	9f
	pushq	%rsi
	movl	%edx, %esi
	movl	%ecx, %edx
	movl	$O_VSEL, %edi
	call	ovnew
	popq	%rsi
	leaq	oV(%rip), %rcx
	movq	%rsi, IM(%rcx,%rax)
9:	ret
/* is that the biggest or the smallest of two? > eax it, or 0 */
ovpmax:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%rsi
	pushq	%rcx
	pushq	%rdx
	movl	%edx, %r12d
	movl	%ecx, %r13d
	leaq	oV(%rip), %rbx
	addq	%rsi, %rbx
	cmpb	$O_VCMP, (%rbx)
	jne	8f
	testb	$F_FLO, FL(%rbx)
	jne	8f
	cmpb	$4, CC(%rbx)
	je	8f
	movl	A(%rbx), %eax
	call	ovmap
	movl	%eax, %esi			/* esi, edx compared */
	movl	B(%rbx), %eax
	call	ovmap
	movl	%eax, %edx
	movl	$O_VMAX, %edi
	cmpb	$15, CC(%rbx)
	je	1f
	movl	$O_VMIN, %edi
1:	cmpl	%esi, %r12d
	jne	2f
	cmpl	%edx, %r13d
	je	7f
2:	xorl	$O_VMAX^O_VMIN, %edi
	cmpl	%edx, %r12d
	jne	3f
	cmpl	%esi, %r13d
	je	7f
3:	movl	%edx, %eax			/* x below 0 and -x? */
	call	ovconst
	jnc	8f
	testq	%rcx, %rcx
	jne	8f
	cmpl	$O_VMAX, %edi
	je	4f
	xchgl	%r12d, %r13d			/* x > 0: it goes first */
4:	cmpl	%esi, %r13d
	jne	8f
	movl	%r12d, %eax
	call	ovin
	jne	8f
	leaq	oV(%rip), %rbx
	cmpb	$O_SUB, (%rbx,%rax)
	jne	8f
	cmpl	%esi, B(%rbx,%rax)
	jne	8f
	movl	A(%rbx,%rax), %eax
	call	ovconst
	jnc	8f
	testq	%rcx, %rcx
	jne	8f
	movl	$O_VMAX, %edi
7:	movl	%r12d, %esi
	movl	%r13d, %edx
	movl	$1, ovmm(%rip)
	call	ovnew
	jmp	9f
8:	xorl	%eax, %eax
9:	popq	%rdx
	popq	%rcx
	popq	%rsi
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the constant rsi > eax */
ovcon:	movl	$O_CONST, %edi
ovcon1:	pushq	%rsi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	popq	%rsi
	leaq	oV(%rip), %rcx
	movq	%rsi, IM(%rcx,%rax)
	ret
/* esi when edi is so, and 0 when not > eax */
ovpick:	movl	%edi, %eax
	movl	%esi, %edx
	movl	$O_VPICK, %edi
	testl	$1, %eax
	je	1f
	movl	$O_VPICKN, %edi
1:	andl	$-2, %eax
	movl	%eax, %esi
	jmp	ovnew
/* eax is the phi ovph and what is added to it: how much > eax, 0 nothing, -1 it is something else */
ovdelta:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	call	ovmap
	cmpl	ovph(%rip), %eax
	je	8f
	leaq	oV(%rip), %rbx
	addq	%rax, %rbx
	call	ovin
	jne	7f
	call	ovt
	movb	$1, 29(%rax)
	movzbl	(%rbx), %ecx
	cmpl	$O_ADD, %ecx
	je	1f
	cmpl	$O_SUB, %ecx
	je	3f
	cmpl	$O_VSEL, %ecx
	je	6f
7:	leaq	oV(%rip), %rax
	subq	%rax, %rbx
	movl	%ebx, %eax
	call	ovin
	jne	71f
	call	ovt
	movb	$0, 29(%rax)
71:	movl	$-1, %eax
	jmp	9f
8:	xorl	%eax, %eax
	jmp	9f
1:	movl	A(%rbx), %eax
	movl	B(%rbx), %r13d
	call	ovdelta
	cmpl	$-1, %eax
	jne	2f
	movl	B(%rbx), %eax
	movl	A(%rbx), %r13d
	call	ovdelta
	cmpl	$-1, %eax
	je	7b
2:	movl	%eax, %r12d			/* r12d and r13d more */
	movl	%r13d, %eax
	call	ovmap
	movl	%eax, %r13d
	testl	%r12d, %r12d
	je	9f
	movl	$O_ADD, %edi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	ovnew
	jmp	9f
3:	movl	A(%rbx), %eax
	call	ovdelta
	cmpl	$-1, %eax
	je	7b
	testl	%eax, %eax
	jne	31f
	xorl	%esi, %esi
	call	ovcon
31:	movl	%eax, %esi
	movl	$O_SUB, %edi
	movl	B(%rbx), %edx
	call	ovnew
	jmp	9f
6:	movl	IM(%rbx), %r12d
	movl	A(%rbx), %eax
	call	ovdelta
	cmpl	$-1, %eax
	je	7b
	movl	%eax, %r13d
	movl	B(%rbx), %eax
	call	ovdelta
	cmpl	$-1, %eax
	je	7b
	movl	%eax, %ecx
	cmpl	%ecx, %r13d
	je	9f
	testl	%ecx, %ecx
	jne	62f
	movl	%r12d, %edi			/* one of them is nothing */
	movl	%r13d, %esi
	call	ovpick
	jmp	9f
62:	testl	%r13d, %r13d
	jne	63f
	movl	%r12d, %edi
	xorl	$1, %edi
	movl	%ecx, %esi
	call	ovpick
	jmp	9f
63:	movl	%ecx, %ebx			/* (x or c) = c + (x-c, or 0) */
	movl	%ebx, %eax
	call	ovconst
	jc	64f
	xorl	$1, %r12d			/* the other one? */
	xchgl	%ebx, %r13d
	movl	%ebx, %eax
	call	ovconst
	jc	64f
	xorl	$1, %r12d
	xchgl	%ebx, %r13d
	movl	%r12d, %esi
	movl	%r13d, %edx
	movl	%ebx, %ecx
	call	ovpsel
	jmp	9f
64:	cmpq	$-1, %rcx			/* or -1: that is what a question has in it */
	jne	65f
	testl	$1, %r12d
	je	65f
	movl	%r12d, %esi
	andl	$-2, %esi
	movl	%r13d, %edx
	movl	$O_VORS, %edi
	call	ovnew
	jmp	9f
65:	movl	$O_SUB, %edi
	movl	%r13d, %esi
	movl	%ebx, %edx
	call	ovnew
	movl	%eax, %esi
	movl	%r12d, %edi
	call	ovpick
	movl	$O_ADD, %edi
	movl	%eax, %esi
	movl	%ebx, %edx
	call	ovnew
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the same for a sum of Floats, where only one thing is added each time: -0.0 is nothing */
ovfdel:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	call	ovmap
	cmpl	ovph(%rip), %eax
	je	8f
	call	ovin
	jne	7f
	leaq	oV(%rip), %rbx
	addq	%rax, %rbx
	movzbl	(%rbx), %ecx
	cmpl	$O_FADD, %ecx
	je	1f
	cmpl	$O_FSUB, %ecx
	je	3f
	cmpl	$O_VSEL, %ecx
	je	6f
7:	movl	$-1, %eax
	jmp	9f
8:	movl	$O_FCONST, %edi
	movabsq	$1<<63, %rsi
	call	ovcon1
	jmp	9f
1:	movl	A(%rbx), %eax
	movl	B(%rbx), %edx
	cmpl	ovph(%rip), %eax
	je	2f
	xchgl	%eax, %edx
	cmpl	ovph(%rip), %eax
	jne	7b
2:	movl	%edx, %eax
	cmpl	ovph(%rip), %eax
	je	7b
	call	ovmap
	jmp	9f
3:	movl	A(%rbx), %eax
	cmpl	ovph(%rip), %eax
	jne	7b
	movl	$O_FCONST, %edi			/* -0.0 - x is -x */
	movabsq	$1<<63, %rsi
	call	ovcon1
	movl	%eax, %esi
	movl	B(%rbx), %edx
	movl	$O_FSUB|1<<8, %edi
	call	ovnew
	jmp	9f
6:	movl	A(%rbx), %eax
	call	ovfdel
	cmpl	$-1, %eax
	je	9f
	movl	%eax, %r12d
	movl	B(%rbx), %eax
	call	ovfdel
	cmpl	$-1, %eax
	je	9f
	movl	IM(%rbx), %esi
	movl	%r12d, %edx
	movl	%eax, %ecx
	call	ovpsel
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* is the loop of the label edi one of those? > eax */
ovform:
	pushq	%rdi
	movl	on(%rip), %eax
	pushq	%rax
	subq	$8, %rsp
	movl	$0, ovrun(%rip)
1:	movl	16(%rsp), %edi
	movl	8(%rsp), %eax
	movl	%eax, on(%rip)
	call	ovline
	cmpl	$2, %eax			/* once more: of some sums each step is asked for */
	je	1b
	addq	$24, %rsp
	ret
/* What it does is written as one line: the `?` in it are choices between two values */
ovline:
	IN	40				/* 0 who comes from above  8 when is this place so */
	leaq	oV(%rip), %rbp
	movl	%edi, ovlab(%rip)
	incl	ovstamp(%rip)
	movl	$0, ovn(%rip)
	movl	$0, ovpn(%rip)
	movl	$0, ovqn(%rip)
	movl	$0, ovfn(%rip)
	movl	$0, ovmm(%rip)
	movl	$0, oven(%rip)
	movl	$0, ovbad(%rip)
	movl	$-1, ovix(%rip)
	movl	$1, ovst(%rip)
	movl	$-1, ovrn(%rip)
	movl	$0, 8(%rsp)
	cmpl	$64*(OMAX-400), on(%rip)
	jae	.Lov_no
	movl	$64, %eax			/* one comes to it from above */
1:	movl	%eax, %ecx
	movl	NX(%rbp,%rcx), %eax
	testl	%eax, %eax
	je	.Lov_no
	cmpl	%edi, %eax
	jne	1b
	cmpb	$O_JMP, (%rbp,%rcx)
	jne	.Lov_no
	cmpl	%edi, IM(%rbp,%rcx)
	jne	.Lov_no
	movl	%ecx, (%rsp)
	movl	%edi, %ebx
	movl	$0, 12(%rsp)			/* 1 after a jump: only a label may come */
.Lov_step:
2:	cmpl	$0, ovbad(%rip)
	jne	.Lov_no
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lov_no
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_LABEL, %ecx
	je	.Lov_label
	cmpl	$0, 12(%rsp)
	jne	.Lov_no
	cmpl	$O_BR, %ecx
	je	.Lov_br
	cmpl	$O_JMP, %ecx
	jne	3f
	movl	$1, 12(%rsp)
	movl	8(%rsp), %edx
	call	.Lov_edge
	jmp	2b
3:	cmpl	$63, %ecx
	ja	.Lov_no
	movabsq	$1<<O_PHI|1<<O_ADD|1<<O_SUB|1<<O_MUL|1<<O_DIVC|1<<O_AND|1<<O_SEL|1<<O_SET|1<<O_ELEM|1<<O_BOUND|1<<O_MORE|1<<O_LEA|1<<O_REM|1<<O_PUSH, %rax
	cmpb	$0, TY(%rbp,%rbx)
	je	31f
	movabsq	$1<<O_PHI|1<<O_ELEM|1<<O_SEL|1<<O_FADD|1<<O_FSUB|1<<O_FMUL|1<<O_FDIV|1<<O_ITOF|1<<O_FMA, %rax
31:	btq	%rcx, %rax
	jnc	.Lov_no
	cmpl	$O_PUSH, %ecx
	je	.Lov_push
	cmpl	$O_PHI, %ecx
	jne	4f
	movl	%ebx, %eax
	call	ovadd
	movslq	ovpn(%rip), %rdx
	cmpl	$8, %edx
	jae	.Lov_no
	shlq	$6, %rdx
	leaq	ovP(%rip), %rax
	addq	%rdx, %rax
	xorps	%xmm0, %xmm0
	movups	%xmm0, (%rax)
	movups	%xmm0, 16(%rax)
	movups	%xmm0, 32(%rax)
	movups	%xmm0, 48(%rax)
	movl	%ebx, (%rax)
	incl	ovpn(%rip)
	jmp	2b
4:	cmpl	$O_SEL, %ecx			/* a choice: when, and which two */
	je	42f
	cmpl	$O_MORE, %ecx
	je	42f
	cmpl	$O_SET, %ecx
	je	41f
	cmpl	$O_FMA, %ecx
	je	40f
	movl	%ebx, %eax
	call	ovadd
	jmp	2b
40:	cmpb	$0, CC(%rbp,%rbx)
	je	401f
	cmpl	$1, opt_fma(%rip)		/* `fma` of the program: rounded once, here too */
	jne	.Lov_no
	movl	%ebx, %eax
	call	ovadd
	jmp	2b
401:
	movl	$O_FMUL|1<<8, %edi		/* made of two: the product has all its digits, there is only one way to add it (ofuse) */
	movl	A(%rbp,%rbx), %esi
	movl	B(%rbp,%rbx), %edx
	call	ovnew
	movl	%eax, %esi
	movl	IM(%rbp,%rbx), %edx
	movl	$O_FADD|1<<8, %edi
	call	ovnew
	jmp	45f
41:	movl	%ebx, %edi
	jmp	43f
42:	movl	IM(%rbp,%rbx), %edi
43:	call	ovpcmp
	movl	%eax, %r12d
	cmpb	$O_SEL, (%rbp,%rbx)
	jne	44f
	movl	A(%rbp,%rbx), %eax
	call	ovmap
	movl	%eax, %r13d
	movl	B(%rbp,%rbx), %eax
	call	ovmap
	movl	%eax, %ecx
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	ovpsel
	jmp	45f
44:	movl	$1, %esi			/* 1 or 0 */
	call	ovcon
	movl	%eax, %esi
	movl	%r12d, %edi
	call	ovpick
	cmpb	$O_SET, (%rbp,%rbx)
	je	45f
	movl	%eax, %edx
	movl	A(%rbp,%rbx), %esi
	movl	$O_ADD, %edi
	call	ovnew
45:	movl	%eax, %ecx
	movl	%ebx, %eax
	call	.Lov_is
	jmp	2b
/* the step eax is ecx here */
.Lov_is:
	call	ovt
	movl	ovstamp(%rip), %edx
	movl	%edx, 16(%rax)
	movq	$0, 20(%rax)
	movl	$0, 28(%rax)
	shrl	$6, %ecx
	movw	%cx, 30(%rax)
	ret
.Lov_push:
	movslq	ovqn(%rip), %rcx
	cmpl	$OVQ, %ecx
	jae	.Lov_no
	leaq	ovQ(%rip), %r12
	movl	IM(%rbp,%rbx), %edx		/* one time each list */
	testl	%edx, %edx
	je	.Lov_no
1:	decl	%ecx
	js	2f
	cmpl	%edx, 12(%r12)
	je	.Lov_no
	addq	$32, %r12
	jmp	1b
2:	movl	%ebx, (%r12)
	movl	%edx, 12(%r12)
	movl	B(%rbp,%rbx), %eax
	call	ovmap
	movl	%eax, 4(%r12)
	movl	A(%rbp,%rbx), %eax
	call	ovin
	je	.Lov_no
	movl	8(%rsp), %eax
	movl	%eax, 8(%r12)
	movl	%eax, 20(%r12)
	incl	ovqn(%rip)
	jmp	.Lov_step
/* the jump rbx, when edx is so */
.Lov_edge:
	movslq	oven(%rip), %rcx
	cmpl	$OVE, %ecx
	jae	1f
	leaq	ovE(%rip), %rax
	shlq	$4, %rcx
	addq	%rcx, %rax
	movl	IM(%rbp,%rbx), %ecx
	movl	%ecx, (%rax)
	movl	%ebx, 4(%rax)
	movl	%edx, 8(%rax)
	movl	$0, 12(%rax)			/* nobody was there yet: this place has what another loop left */
	incl	oven(%rip)
	ret
1:	movl	$1, ovbad(%rip)
	ret
.Lov_br:
	movl	ovlab(%rip), %edi
	cmpl	%edi, IM(%rbp,%rbx)
	je	5f
	movl	%ebx, %edi
	call	ovpcmp
	movl	%eax, %r12d
	movl	8(%rsp), %esi
	movl	%eax, %edx
	call	ovpand
	movl	%eax, %edx
	call	.Lov_edge
	movl	8(%rsp), %esi
	movl	%r12d, %edx
	xorl	$1, %edx
	call	ovpand
	movl	%eax, 8(%rsp)
	jmp	.Lov_step
.Lov_label:					/* who comes here? All of them came before */
	cmpb	$0, CC(%rbp,%rbx)
	jne	.Lov_no
	movl	$0, 12(%rsp)
	xorl	%r12d, %r12d
	movl	$-1, %r13d			/* when none of them is so */
	leaq	ovE(%rip), %r14
	xorl	%r15d, %r15d
6:	cmpl	oven(%rip), %r12d
	jge	63f
	cmpl	%ebx, (%r14)
	jne	62f
	movl	$1, 12(%r14)			/* it goes somewhere */
	incl	%r15d
	movl	8(%r14), %edx
	testl	%edx, %edx
	jne	60f
	movl	$-2, %r13d			/* always */
	jmp	62f
60:	xorl	$1, %edx
	cmpl	$-2, %r13d
	je	62f
	cmpl	$-1, %r13d
	jne	61f
	movl	%edx, %r13d
	jmp	62f
61:	movl	%edx, %eax			/* when a is so, and when it is not: always */
	xorl	%r13d, %eax
	cmpl	$1, %eax
	jne	610f
	movl	$-2, %r13d
	jmp	62f
610:	movl	%r13d, %esi
	call	ovpand
	movl	%eax, %r13d
62:	addq	$16, %r14
	incl	%r12d
	jmp	6b
63:	testl	%r15d, %r15d
	je	.Lov_no
	xorl	%eax, %eax
	cmpl	$-2, %r13d
	je	64f
	movl	%r13d, %eax
	xorl	$1, %eax
64:	movl	%eax, 8(%rsp)
	movl	%ebx, %r15d
65:	movl	NX(%rbp,%rbx), %ecx		/* what the ways bring */
	cmpb	$O_PHI, (%rbp,%rcx)
	jne	.Lov_step
	movl	%ecx, %r13d			/* the phi */
	movl	$0, 20(%rsp)			/* what it is up to now */
66:						/* the one that takes most is the first: nobody asks for it. Then the others */
	xorl	%r12d, %r12d
	leaq	ovE(%rip), %r14
	movl	oven(%rip), %ecx
	movl	$-1, %esi
67:	decl	%ecx
	js	69f
	cmpl	$1, 12(%r14)
	jne	68f
	cmpl	%r15d, (%r14)
	jne	68f
	movl	8(%r14), %eax
	andl	$-2, %eax
	movl	US(%rbp,%rax), %eax
	testl	%eax, %eax
	jne	671f
	movl	$1000, %eax
671:	cmpl	%esi, %eax
	jle	68f
	movl	%eax, %esi
	movq	%r14, %r12
68:	addq	$16, %r14
	jmp	67b
69:	testq	%r12, %r12
	je	7f
	movl	$3, 12(%r12)
	movl	4(%r12), %edi
	movl	%r13d, %esi
	call	ogets
	testl	%eax, %eax
	je	.Lov_no
	call	ovmap
	movl	20(%rsp), %ecx
	movl	%eax, 20(%rsp)
	testl	%ecx, %ecx
	je	66b
	movl	8(%r12), %esi
	movl	%eax, %edx
	call	ovpsel
	movl	%eax, 20(%rsp)
	jmp	66b
7:	leaq	ovE(%rip), %r14			/* for the next phi */
	movl	oven(%rip), %ecx
71:	decl	%ecx
	js	72f
	cmpl	$3, 12(%r14)
	jne	711f
	movl	$1, 12(%r14)
711:	addq	$16, %r14
	jmp	71b
72:	movl	%r13d, %eax
	movl	20(%rsp), %ecx			/* a constant, or from before: as it is */
	call	.Lov_is
	movl	%r13d, %ebx
	cmpl	$0, ovbad(%rip)
	jne	.Lov_no
	movl	NX(%rbp,%rbx), %ecx
	cmpb	$O_PHI, (%rbp,%rcx)
	je	65b
	jmp	.Lov_step
5:	leaq	ovE(%rip), %r14			/* the end. Does some way go out? */
	movl	oven(%rip), %ecx
51:	decl	%ecx
	js	52f
	cmpl	$0, 12(%r14)
	je	.Lov_no
	addq	$16, %r14
	jmp	51b
52:	movl	%ebx, ovbr(%rip)
	testb	$F_FLO, FL(%rbp,%rbx)
	jne	.Lov_no
	movl	MV(%rbp,%rbx), %ecx		/* what each phi gets */
	leaq	oM(%rip), %rdx
	xorl	%esi, %esi
6:	testl	%ecx, %ecx
	je	8f
	movl	(%rdx,%rcx), %eax
	movl	4(%rdx,%rcx), %edi
	movl	8(%rdx,%rcx), %ecx
	leaq	ovP(%rip), %r8
	movl	ovpn(%rip), %r10d
7:	decl	%r10d
	js	.Lov_no
	cmpl	%eax, (%r8)
	je	71f
	addq	$64, %r8
	jmp	7b
71:	movl	%edi, %eax
	call	ovmap
	movl	%eax, 4(%r8)
	incl	%esi
	jmp	6b
8:	cmpl	ovpn(%rip), %esi
	jne	.Lov_no
	testl	%esi, %esi
	je	.Lov_no
	xorl	%r12d, %r12d			/* what each phi is */
11:	cmpl	ovpn(%rip), %r12d
	jge	30f
	movq	%r12, %r13
	shlq	$6, %r13
	leaq	ovP(%rip), %rax
	addq	%rax, %r13
	movl	(%r13), %r14d			/* it */
	movl	4(%r13), %r15d			/* what it gets */
	movl	%r15d, %eax
	call	ovin
	jne	.Lov_no
	cmpb	$0, TY(%rbp,%r14)
	je	110f
	movl	%r14d, ovph(%rip)		/* Floats */
	movl	%r15d, %eax
	call	ovfdel
	cmpl	$-1, %eax
	je	.Lov_no
	cmpl	$2, ovfn(%rip)
	jae	.Lov_no
	incl	ovfn(%rip)
	movl	$6, 8(%r13)
	movl	%eax, 12(%r13)
	jmp	19f
110:	movzbl	(%rbp,%r15), %ecx
	movl	A(%rbp,%r15), %esi
	movl	B(%rbp,%r15), %edi
	cmpl	$O_ADD, %ecx
	jne	16f
	cmpl	%r14d, %edi
	jne	12f
	xchgl	%esi, %edi
12:	cmpl	%r14d, %esi
	jne	13f
	movl	%edi, %eax
	call	ovconst
	jnc	13f
	movl	$1, 8(%r13)			/* an index */
	movq	%rcx, 24(%r13)
	decq	%rcx
	cmpq	$1<<20, %rcx
	jae	13f
	jmp	19f
13:	movl	%r14d, ovph(%rip)		/* what is added to it? */
	movl	%r15d, %eax
	call	ovdelta
	leal	1(%rax), %ecx
	cmpl	$1, %ecx
	jbe	.Lov_no
	cmpl	$0, ovbad(%rip)
	jne	.Lov_no
	movl	$2, 8(%r13)
	movl	%eax, 12(%r13)
	btl	%r12d, ovrun(%rip)
	jnc	132f
	movl	$7, 8(%r13)
	jmp	19f
132:	call	ovin
	jne	19f
	cmpb	$O_ADD, (%rbp,%rax)		/* x + a number: the number is added at the end, once */
	jne	131f
	movl	%eax, %ecx
	movl	A(%rbp,%rax), %eax
	call	ovmap
	movl	%eax, %esi
	movl	B(%rbp,%rcx), %eax
	call	ovconst
	movl	%esi, %eax
	jnc	130f
	movslq	%ecx, %rdx
	cmpq	%rdx, %rcx
	jne	130f
	movl	%ecx, 16(%r13)
	movl	%eax, 12(%r13)
	call	ovin
	jne	19f
	jmp	131f
130:	movl	12(%r13), %eax
131:	xorl	%edx, %edx
	cmpb	$O_VPICK, (%rbp,%rax)		/* ones, when something is so */
	je	14f
	cmpb	$O_VPICKN, (%rbp,%rax)
	jne	19f
	incl	%edx
14:	movl	A(%rbp,%rax), %esi
	movl	B(%rbp,%rax), %eax
	call	ovconst
	jnc	19f
	cmpq	$1, %rcx
	jne	19f
	movl	$3, 8(%r13)
	movl	%esi, 12(%r13)
	movl	%edx, 20(%r13)
	jmp	19f
16:	movl	$VMAXSD, %edx
	cmpl	$O_VMAX, %ecx
	je	17f
	movl	$VMINSD, %edx
	cmpl	$O_VMIN, %ecx
	jne	18f
17:	call	161f
	movl	%eax, %esi
	movl	%edi, %eax
	call	ovmap
	movl	%eax, %edi
	cmpl	%r14d, %edi
	je	162f
	xchgl	%esi, %edi
	cmpl	%r14d, %edi
	jne	.Lov_no
162:	cmpl	%r14d, %esi
	je	.Lov_no
	movl	%esi, 12(%r13)
	movl	%edx, 52(%r13)
	movl	$4, 8(%r13)
	jmp	19f
161:	movl	%esi, %eax
	jmp	ovmap
18:	cmpl	$O_AND, %ecx			/* (x*a+c) & 2^k-1 */
	jne	13b
	movl	%edi, %eax
	call	ovconst
	jnc	.Lov_no
	movq	%rcx, 40(%r13)
	leaq	1(%rcx), %rax
	testq	%rax, %rcx
	jne	.Lov_no
	shrq	$32, %rcx
	jne	.Lov_no
	movl	%esi, %eax
	call	ovin
	jne	.Lov_no
	cmpb	$O_ADD, (%rbp,%rsi)
	jne	181f
	movl	B(%rbp,%rsi), %eax
	call	ovconst
	jnc	.Lov_no
	movslq	%ecx, %rax
	cmpq	%rcx, %rax
	jne	.Lov_no
	movq	%rcx, 32(%r13)
	movl	A(%rbp,%rsi), %esi
	movl	%esi, %eax
	call	ovin
	jne	.Lov_no
181:	cmpb	$O_MUL, (%rbp,%rsi)
	jne	.Lov_no
	cmpl	%r14d, A(%rbp,%rsi)
	jne	.Lov_no
	movl	B(%rbp,%rsi), %eax
	call	ovconst
	jnc	.Lov_no
	testl	$1, %ecx
	je	.Lov_no
	movq	%rcx, 24(%r13)
	movq	%rcx, %rax
	negq	%rax
	cmovsq	%rcx, %rax
	mulq	40(%r13)
	testq	%rdx, %rdx
	jne	.Lov_no
	shrq	$62, %rax
	jne	.Lov_no
	movl	%esi, %eax
	call	ovt
	movb	$1, 29(%rax)
	movl	A(%rbp,%r15), %eax
	call	ovt
	movb	$1, 29(%rax)
	movl	$5, 8(%r13)
19:	incl	%r12d
	jmp	11b
30:	movl	ovbr(%rip), %ebx		/* until when */
	movzbl	CC(%rbp,%rbx), %ecx
	cmpl	$12, %ecx
	je	31f
	cmpl	$14, %ecx
	jne	.Lov_no
31:	movl	B(%rbp,%rbx), %eax
	call	ovin
	je	.Lov_no
	movl	A(%rbp,%rbx), %eax
	call	ovindex
	testq	%rax, %rax
	je	.Lov_no
	leaq	ovP(%rip), %rcx
	subq	%rcx, %rax
	movl	%eax, ovmain(%rip)
	movq	%rdx, ovcadj(%rip)
	movl	B(%rbp,%rbx), %eax		/* so few that it is not worth it? */
	call	ovconst
	jnc	33f
	movq	%rcx, %r14
	movl	ovmain(%rip), %eax
	leaq	ovP(%rip), %rdx
	addq	%rax, %rdx
	movl	(%rsp), %ecx
	movl	MV(%rbp,%rcx), %ecx
	leaq	oM(%rip), %rsi
32:	testl	%ecx, %ecx
	je	33f
	movl	(%rsi,%rcx), %eax
	movl	4(%rsi,%rcx), %edi
	movl	8(%rsi,%rcx), %ecx
	cmpl	(%rdx), %eax
	jne	32b
	movl	%edi, %eax
	call	ovconst
	jnc	33f
	subq	%rcx, %r14
	movq	24(%rdx), %rcx
	imulq	$64, %rcx, %rcx
	cmpq	%rcx, %r14
	jl	.Lov_no
33:	xorl	%r12d, %r12d			/* what has to be there in rows of four: from the end */
34:	cmpl	ovpn(%rip), %r12d
	jge	37f
	movq	%r12, %r13
	shlq	$6, %r13
	leaq	ovP(%rip), %rax
	addq	%rax, %r13
	movl	12(%r13), %eax
	movl	8(%r13), %ecx
	cmpl	$6, %ecx
	jae	36f
	subl	$2, %ecx
	cmpl	$2, %ecx
	ja	361f
36:	call	ovneed
361:	incl	%r12d
	jmp	34b
37:	xorl	%r12d, %r12d
371:	cmpl	ovqn(%rip), %r12d
	jge	372f
	movq	%r12, %r13
	shlq	$5, %r13
	leaq	ovQ(%rip), %rax
	addq	%rax, %r13
	movl	4(%r13), %eax
	call	ovneed
	movl	8(%r13), %eax
	andl	$-2, %eax
	je	373f
	call	ovneed
373:	incl	%r12d
	jmp	371b
372:	movl	ovn(%rip), %r12d
38:	decl	%r12d
	js	50f
	leaq	ovL(%rip), %rax
	movl	(%rax,%r12,4), %ebx
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_BOUND, %ecx
	je	45f
	movl	%ebx, %eax
	call	ovt
	cmpl	$0, 24(%rax)
	jne	381f
	testb	$F_TRAP, FL(%rbp,%rbx)
	je	38b
	cmpb	$0, 29(%rax)
	jne	38b
	incl	24(%rax)
	movb	$2, 29(%rax)
381:	cmpl	$O_ELEM, %ecx
	je	45f
	leaq	ovP(%rip), %rax			/* the random one, and a sum of which each step is asked for */
	movl	ovpn(%rip), %edx
39:	cmpl	$5, 8(%rax)
	je	390f
	cmpl	$7, 8(%rax)
	jne	391f
390:	cmpl	%ebx, 4(%rax)
	je	38b
391:	addq	$64, %rax
	decl	%edx
	jne	39b
40:	cmpl	$O_VCMP, %ecx
	jae	41f
	movl	%ebx, %edi
	leaq	ovneed(%rip), %rsi
	call	oeach
	jmp	38b
41:	movl	A(%rbp,%rbx), %eax
	call	ovneed
	movl	B(%rbp,%rbx), %eax
	call	ovneed
	cmpb	$O_VSEL, (%rbp,%rbx)
	jne	38b
	movl	IM(%rbp,%rbx), %eax
	call	ovneed
	jmp	38b
45:	movl	A(%rbp,%rbx), %r14d
	movl	B(%rbp,%rbx), %r15d
	cmpl	$O_BOUND, %ecx
	je	46f
	xchgl	%r14d, %r15d
46:	movl	%r15d, %eax			/* the list, or how many it has: from before */
	call	ovin
	je	.Lov_no
	movl	%r14d, %eax
	call	ovindex
	testq	%rax, %rax
	je	.Lov_no
	movq	24(%rax), %rdi			/* one after another, or each second, third.. */
	leaq	-1(%rdi), %rcx
	cmpq	$OVST, %rcx
	jae	.Lov_no
	leaq	ovP(%rip), %rcx
	subq	%rcx, %rax
	cmpb	$O_ELEM, (%rbp,%rbx)
	jne	38b
	cmpb	$0, CC(%rbp,%rbx)		/* only those of 8 bytes */
	jne	.Lov_no
	cmpl	$-1, ovix(%rip)
	je	47f
	cmpl	%eax, ovix(%rip)
	jne	.Lov_no
47:	movl	%eax, ovix(%rip)
	movl	%edi, ovst(%rip)
	jmp	38b
50:	leaq	ovP(%rip), %r13			/* something to do besides an index? And nobody else asks for what goes from round to round */
	movl	ovpn(%rip), %r12d
	movl	ovqn(%rip), %ebx
51:	cmpl	$1, 8(%r13)
	je	52f
	incl	%ebx
	movl	8(%r13), %ecx
	cmpl	$6, %ecx
	jne	510f
	cmpl	$1, ovst(%rip)			/* what is added is kept by the index of the lists */
	jne	.Lov_no
510:	cmpl	$7, %ecx
	jne	511f
	movl	$1, ovrn(%rip)
	jmp	52f
511:	movl	(%r13), %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	52f
	subl	$2, %ecx
	cmpl	$1, %ecx
	ja	.Lov_no
	movq	%r13, %rax
	leaq	ovP(%rip), %rcx
	subq	%rcx, %rax
	shrl	$6, %eax
	btsl	%eax, ovrun(%rip)
	movl	$1, ovbad(%rip)
52:	addq	$64, %r13
	decl	%r12d
	jne	51b
	movl	$2, %eax
	cmpl	$0, ovbad(%rip)
	jne	1f
	cmpl	$0, ovrn(%rip)
	jl	53f
	call	ovearly
	jc	.Lov_no
53:	testl	%ebx, %ebx
	jne	.Lov_yes
.Lov_no:
	xorl	%eax, %eax
	jmp	1f
.Lov_yes:
	movl	$1, %eax
1:	OUT	40

/* what is added to sums of which each step is asked for goes first. CF: it asks for one of them */
ovearly:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	ovL(%rip), %r13
	xorl	%r12d, %r12d
1:	cmpl	ovn(%rip), %r12d
	jge	2f
	movl	(%r13,%r12,4), %eax
	call	ovt
	movl	$0, 20(%rax)
	incl	%r12d
	jmp	1b
2:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r12d
3:	cmpl	$7, 8(%rbx)
	jne	31f
	movl	12(%rbx), %eax
	call	ovsoon
31:	addq	$64, %rbx
	decl	%r12d
	jne	3b
	movl	ovn(%rip), %r12d
4:	decl	%r12d
	js	6f
	movl	(%r13,%r12,4), %ebx
	movl	%ebx, %eax
	call	ovt
	cmpl	$0, 20(%rax)
	je	4b
	leaq	oV(%rip), %rcx
	cmpb	$O_VCMP, (%rcx,%rbx)
	jae	5f
	movl	%ebx, %edi
	leaq	ovsoon(%rip), %rsi
	call	oeach
	jmp	4b
5:	movl	A(%rcx,%rbx), %eax
	call	ovsoon
	movl	B(%rcx,%rbx), %eax
	call	ovsoon
	cmpb	$O_VSEL, (%rcx,%rbx)
	jne	4b
	movl	IM(%rcx,%rbx), %eax
	call	ovsoon
	jmp	4b
6:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r12d
61:	cmpl	$7, 8(%rbx)
	jne	62f
	movl	(%rbx), %eax
	call	ovt
	movb	$3, 29(%rax)
	cmpl	$0, 20(%rax)
	jne	8f
	movl	4(%rbx), %eax
	call	ovt
	movb	$3, 29(%rax)
	cmpl	$0, 20(%rax)
	jne	8f
62:	addq	$64, %rbx
	decl	%r12d
	jne	61b
	leaq	ovL2(%rip), %rdi		/* first those, then the other ones */
	movl	$1, %edx
7:	xorl	%r12d, %r12d
71:	cmpl	ovn(%rip), %r12d
	jge	73f
	movl	(%r13,%r12,4), %ebx
	movl	%ebx, %eax
	call	ovt
	cmpl	%edx, 20(%rax)
	jne	72f
	movl	%ebx, (%rdi)
	addq	$4, %rdi
72:	incl	%r12d
	jmp	71b
73:	testl	%edx, %edx
	je	74f
	movq	%rdi, %rax
	leaq	ovL2(%rip), %rcx
	subq	%rcx, %rax
	shrl	$2, %eax
	movl	%eax, ovrn(%rip)
	xorl	%edx, %edx
	jmp	7b
74:	leaq	ovL2(%rip), %rsi
	movq	%r13, %rdi
	movl	ovn(%rip), %ecx
	rep	movsl
	clc
	jmp	9f
8:	stc
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
ovsoon:	call	ovmap
	call	ovin
	jne	1f
	call	ovt
	movl	$1, 20(%rax)
1:	ret
/* and what those sums have in these four rounds */
ovruns:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r12d
1:	cmpl	$7, 8(%rbx)
	jne	6f
	movl	12(%rbx), %eax			/* a b c d */
	call	ovreg
	movl	%eax, %r13d
	pushq	%rdx
	pushq	%rdx
	call	ovget
	movl	%eax, %r14d
	movl	$7, %edi			/* 0 a 0 c, and that: a ab c cd */
	movl	%r13d, %esi
	movl	%r14d, %edx
	movl	$8, %ecx
	call	vxsh
	VX	VADDQ, %r14d, %r14d, %r13d
	call	ovget
	movl	%eax, %r15d
	VX	VPER2, %r15d, %r14d, %r14d	/* 0 0 ab ab, and that */
	movl	$8, %ecx
	call	ovb1
	VX	VUNPH|VL, %r15d, %r15d, %r15d
	VX	VADDQ, %r14d, %r14d, %r15d
	VX	VPERQ, %r15d, $0, %r14d		/* all of them, for the next ones */
	movl	$0xff, %ecx
	call	ovb1
	VX	VADDQ, %r14d, %r14d, 48(%rbx)
	VX	VADDQ, 48(%rbx), 48(%rbx), %r15d
	btsl	%r15d, ovfree(%rip)
	movl	(%rbx), %eax			/* what they had */
	call	ovt
	cmpl	$0, 24(%rax)
	je	3f
	pushq	%rax
	pushq	%rax
	call	ovget
	movl	%eax, %r15d
	VX	VSUBQ, %r15d, %r14d, %r13d
	popq	%rax
	popq	%rax
	movb	%r15b, 28(%rax)
3:	movl	4(%rbx), %eax
	call	ovt
	movb	%r14b, 28(%rax)
	cmpl	$0, 24(%rax)
	jne	4f
	btsl	%r14d, ovfree(%rip)
4:	popq	%rdx
	popq	%rdx
	testl	%edx, %edx
	je	5f
	btsl	%r13d, ovfree(%rip)
5:	movl	12(%rbx), %eax
	call	ovdone
6:	addq	$64, %rbx
	decl	%r12d
	jne	1b
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* between what is the value eax? > rax rdx. rsi rdi r8.. are kept */
ovrange:
	pushq	%rcx
	call	ovmap
	call	ovconst
	jnc	1f
	movq	%rcx, %rax
	movq	%rcx, %rdx
	popq	%rcx
	ret
1:	call	ovin
	jne	2f
	call	ovt
	movq	8(%rax), %rdx
	movq	(%rax), %rax
	popq	%rcx
	ret
2:	movl	ovk(%rip), %ecx
	movl	$1, %edx
	shlq	%cl, %rdx
	xorl	%eax, %eax
	cmpl	$0, ovsg(%rip)
	je	3f
	subq	%rdx, %rax
3:	decq	%rdx
	popq	%rcx
	ret
/* rax rdx: have they 32 bits with sign? CF no */
ov32:	pushq	%rcx
	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	jne	1f
	movslq	%edx, %rcx
	cmpq	%rcx, %rdx
	jne	1f
	popq	%rcx
	clc
	ret
1:	popq	%rcx
	stc
	ret
/* and without? */
ovu32:	pushq	%rcx
	movq	%rax, %rcx
	orq	%rdx, %rcx
	shrq	$32, %rcx
	popq	%rcx
	jne	1f
	clc
	ret
1:	stc
	ret

/* does it all fit, when numbers are below 2^edi, and (esi) when some may be below 0? > eax how many rounds in a block, 0 no */
ovfit:
	IN	40
	leaq	oV(%rip), %rbp
	movl	%edi, ovk(%rip)
	movl	%esi, ovsg(%rip)
	movl	$0, ovhas(%rip)
	xorl	%r12d, %r12d
1:	cmpl	ovn(%rip), %r12d
	jge	.Lof_end
	leaq	ovL(%rip), %rax
	movl	(%rax,%r12,4), %ebx
	incl	%r12d
	movl	%ebx, %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	1b
	movq	%rax, %r13
	movabsq	$1<<60, %rdx
	movq	%rdx, %rax
	negq	%rax
	cmpb	$3, 29(%r13)
	je	.Lof_put
	movzbl	(%rbp,%rbx), %r14d
	cmpb	$0, TY(%rbp,%rbx)
	je	11f
	cmpl	$O_ITOF, %r14d
	jne	12f
	movl	A(%rbp,%rbx), %eax
	call	ovrange
	movabsq	$1<<51, %rcx
	cmpq	%rcx, %rdx
	jge	.Lof_no
	negq	%rcx
	cmpq	%rcx, %rax
	jle	.Lof_no
12:	xorl	%eax, %eax
	xorl	%edx, %edx
	jmp	.Lof_put
11:
	cmpl	$O_ELEM, %r14d
	jne	2f
	movl	$1, ovhas(%rip)
	movl	A(%rbp,%rbx), %eax
	call	ovrange
	jmp	.Lof_put
2:	cmpl	$O_PHI, %r14d
	jne	3f
	movl	%ebx, %eax
	call	ovindex
	testq	%rax, %rax
	je	.Lof_no
	xorl	%eax, %eax
	movl	$0x7fffffff, %edx
	jmp	.Lof_put
3:	cmpl	$O_VCMP, %r14d
	jb	32f
	cmpl	$O_VOUT, %r14d
	je	30f
	ja	33f
	cmpl	$O_VOR, %r14d
	ja	31f
30:	movq	$-1, %rax
	xorl	%edx, %edx
	jmp	.Lof_put
33:	movl	B(%rbp,%rbx), %eax
	call	ovrange
	movq	$-1, %rcx
	cmpq	%rcx, %rax
	cmovgq	%rcx, %rax
	cmpq	%rcx, %rdx
	cmovlq	%rcx, %rdx
	jmp	.Lof_put
31:	movl	B(%rbp,%rbx), %eax
	call	ovrange
	movq	%rax, %rsi
	movq	%rdx, %rdi
	cmpl	$O_VMAX, %r14d
	jb	311f
	movl	A(%rbp,%rbx), %eax
	call	ovrange
311:	cmpl	$O_VMAX, %r14d
	jb	313f
	je	312f
	cmpq	%rsi, %rax
	cmovgq	%rsi, %rax
	cmpq	%rdi, %rdx
	cmovgq	%rdi, %rdx
	jmp	.Lof_put
312:	cmpq	%rsi, %rax
	cmovlq	%rsi, %rax
	cmpq	%rdi, %rdx
	cmovlq	%rdi, %rdx
	jmp	.Lof_put
313:
	xorl	%eax, %eax			/* or 0 */
	xorl	%edx, %edx
	cmpl	$O_VSEL, %r14d
	jne	7f
	movl	A(%rbp,%rbx), %eax
	call	ovrange
	jmp	7f
32:	cmpl	$O_SET, %r14d
	jne	4f
	xorl	%eax, %eax
	movl	$1, %edx
	jmp	.Lof_put
4:	movl	A(%rbp,%rbx), %eax
	call	ovrange
	movq	%rax, %rsi			/* rsi rdi the first one */
	movq	%rdx, %rdi
	cmpl	$O_LEA, %r14d
	je	12f
	movl	B(%rbp,%rbx), %eax
	call	ovrange				/* rax rdx the second one */
	cmpl	$O_ADD, %r14d
	jne	5f
	addq	%rsi, %rax
	addq	%rdi, %rdx
	jmp	.Lof_put
5:	cmpl	$O_SUB, %r14d
	jne	6f
	subq	%rdx, %rsi
	subq	%rax, %rdi
	movq	%rsi, %rax
	movq	%rdi, %rdx
	jmp	.Lof_put
6:	cmpl	$O_AND, %r14d
	jne	71f
	cmpq	%rax, %rdx
	jne	.Lof_no
	leaq	ovP(%rip), %r8			/* the random one is what it is */
	movl	ovpn(%rip), %ecx
60:	cmpl	$5, 8(%r8)
	jne	601f
	cmpl	%ebx, 4(%r8)
	je	61f
601:	addq	$64, %r8
	decl	%ecx
	jne	60b
	testq	%rax, %rax
	js	.Lof_no
	testq	%rsi, %rsi
	js	61f
	cmpq	%rdi, %rdx
	cmovgq	%rdi, %rdx
61:	xorl	%eax, %eax
	jmp	.Lof_put
71:	cmpl	$O_SEL, %r14d
	jne	8f
7:	cmpq	%rsi, %rax
	cmovgq	%rsi, %rax
	cmpq	%rdi, %rdx
	cmovlq	%rdi, %rdx
	jmp	.Lof_put
8:	cmpl	$O_MUL, %r14d
	jne	10f
81:	call	ov32				/* both have 32 bits, or one is 2^n */
	jc	82f
	xchgq	%rsi, %rax
	xchgq	%rdi, %rdx
	call	ov32
	jnc	84f
	xchgq	%rsi, %rax
	xchgq	%rdi, %rdx
82:	call	ovu32
	jc	83f
	xchgq	%rsi, %rax
	xchgq	%rdi, %rdx
	call	ovu32
	jnc	84f
83:	movl	A(%rbp,%rbx), %eax
	call	ovpow
	jnc	831f
	movl	B(%rbp,%rbx), %eax
	call	ovpow
	jc	.Lof_no
831:	movl	A(%rbp,%rbx), %eax
	call	ovrange
	movq	%rax, %rsi
	movq	%rdx, %rdi
	movl	B(%rbp,%rbx), %eax
	call	ovrange
84:	movq	%rax, %r8			/* the four corners */
	movq	%rdx, %r10
	MX	%rax
	MN	%rdx
	.irp	a, rsi, rdi
	.irp	b, r8, r10
	movq	%\a, %rcx
	imulq	%\b, %rcx
	jo	.Lof_no
	cmpq	%rcx, %rax
	cmovgq	%rcx, %rax
	cmpq	%rcx, %rdx
	cmovlq	%rcx, %rdx
	.endr
	.endr
	jmp	.Lof_put
10:	cmpl	$O_DIVC, %r14d
	je	101f
	cmpl	$O_REM, %r14d
	jne	.Lof_no
101:	movl	B(%rbp,%rbx), %eax
	call	ovconst
	jnc	.Lof_no
	cmpq	$2, %rcx
	jl	.Lof_no
	cmpq	$1<<30, %rcx
	jg	.Lof_no
	movq	%rsi, %rax
	movq	%rdi, %rdx
	call	ov32
	jc	.Lof_no
	cmpl	$O_REM, %r14d
	je	11f
	movq	%rdi, %rax
	cqto
	idivq	%rcx
	movq	%rax, %rdi
	movq	%rsi, %rax
	cqto
	idivq	%rcx
	movq	%rdi, %rdx
	jmp	.Lof_put
11:	leaq	-1(%rcx), %rdx
	xorl	%eax, %eax
	testq	%rsi, %rsi
	jns	.Lof_put
	movq	%rdx, %rax
	negq	%rax
	jmp	.Lof_put
12:	movzbl	CC(%rbp,%rbx), %ecx		/* x*n + number */
	movq	%rsi, %rax
	movq	%rdi, %rdx
	call	ov32
	jc	.Lof_no
	imulq	%rcx, %rax
	imulq	%rcx, %rdx
	movq	IM(%rbp,%rbx), %rcx
	movslq	%ecx, %rsi
	cmpq	%rsi, %rcx
	jne	.Lof_no
	addq	%rcx, %rax
	addq	%rcx, %rdx
.Lof_put:					/* rax rdx, below 2^62 */
	movabsq	$1<<62, %rcx
	cmpq	%rcx, %rdx
	jg	.Lof_no
	negq	%rcx
	cmpq	%rcx, %rax
	jl	.Lof_no
	movq	%rax, (%r13)
	movq	%rdx, 8(%r13)
	jmp	1b
.Lof_end:
	movl	$1<<16, %r12d			/* how many rounds: what is added in all of them has to be below 2^61 */
	movl	$4096, %eax
	cmpl	$0, ovhas(%rip)
	cmovnel	%eax, %r12d
	cmpl	$0, ovqn(%rip)			/* those that push: the list gets room for so many at once */
	movl	$OVQM, %eax
	cmovnel	%eax, %r12d
	cmpl	$0, ovfn(%rip)
	je	13f
	movl	$OVFM, %r12d
13:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r15d
2:	movl	8(%rbx), %ecx
	cmpl	$1, %ecx
	je	5f
	cmpl	$3, %ecx
	je	5f
	cmpl	$7, %ecx
	je	21f
	cmpl	$5, %ecx
	jae	5f
21:	movl	12(%rbx), %eax
	call	ovrange
	cmpl	$4, %ecx
	jne	3f
	call	ov32
	jc	.Lof_no
	jmp	5f
3:	negq	%rax
	cmpq	%rax, %rdx
	cmovlq	%rax, %rdx
	movslq	16(%rbx), %rcx
	movq	%rcx, %rax
	negq	%rax
	cmovsq	%rcx, %rax
	addq	%rax, %rdx
	orq	$1, %rdx
	movq	%rdx, %rcx
	xorl	%edx, %edx
	movabsq	$1<<61, %rax
	cmpl	$7, 8(%rbx)
	jne	31f
	shrq	$2, %rax
31:	divq	%rcx
4:	cmpq	%rax, %r12
	jbe	5f
	shrl	$1, %r12d
	jmp	4b
5:	addq	$64, %rbx
	decl	%r15d
	jne	2b
	cmpl	$256, %r12d
	jb	.Lof_no
	movl	%r12d, ovM(%rip)
	movl	%r12d, %eax
	jmp	1f
.Lof_no:
	xorl	%eax, %eax
1:	OUT	40
/* is eax a constant that is 2^n, n > 0? CF no, ecx n */
ovpow:	call	ovconst
	jnc	1f
	cmpq	$2, %rcx
	jl	1f
	pushq	%rdx
	leaq	-1(%rcx), %rdx
	testq	%rdx, %rcx
	popq	%rdx
	jne	1f
	bsfq	%rcx, %rcx
	clc
	ret
1:	stc
	ret
/* the biggest 2^k with which the loop fits, when (edi) some may be below 0 > eax k, or 0 */
ovbest:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %ebx
	andl	$1, %ebx
	leaq	ovks(%rip), %r12
	cmpl	$0, ovmm(%rip)			/* the biggest of two is sooner with 32 bits: the first two times */
	je	1f
	cmpl	$2, %edi
	jae	1f
	addq	$2, %r12			/* from 31 on */
1:	movzbl	(%r12), %edi
	testl	%edi, %edi
	je	2f
	movl	%ebx, %esi
	call	ovfit
	testl	%eax, %eax
	movzbl	(%r12), %edi
	jne	2f
	incq	%r12
	jmp	1b
2:	movl	%edi, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	.section .rodata
ovks:	.byte	52, 40, 31, 30, 28, 27, 26, 25, 24, 23, 22, 20, 18, 16, 0
	.text
/* will the loop edi be done like that? > eax. For who would do two of its rounds at a time */
ovok:	subq	$8, %rsp
	cmpl	$2, avx2(%rip)			/* not here, and nowhere else */
	jne	1f
	cmpl	$0, opt_both(%rip)
	je	2f
1:	pushq	on(%rip)
	pushq	on(%rip)
	call	ovform
	testl	%eax, %eax
	je	11f
	xorl	%edi, %edi
	call	ovbest
11:	popq	%rcx
	popq	%rcx
	movl	%ecx, on(%rip)
	jmp	9f
2:	xorl	%eax, %eax
9:	addq	$8, %rsp
	ret

/* ---- its code ---- */
/* the constant rax, and each of the four rdx more than the one before > eax its address */
ovkon2:
	pushq	%rcx
	pushq	%rsi
	leaq	ovC(%rip), %rcx
	xorl	%esi, %esi
1:	cmpl	ovcn(%rip), %esi
	jge	2f
	cmpq	%rax, (%rcx)
	jne	11f
	cmpq	%rdx, 8(%rcx)
	je	3f
11:	addq	$16, %rcx
	incl	%esi
	jmp	1b
2:	cmpl	$39, %esi
	jae	4f
	movq	%rax, (%rcx)
	movq	%rdx, 8(%rcx)
	incl	ovcn(%rip)
3:	movl	%esi, %eax
	shll	$5, %eax
	addl	ovpool(%rip), %eax
	popq	%rsi
	popq	%rcx
	ret
4:	movl	$1, ovbad(%rip)
	xorl	%esi, %esi
	jmp	3b
ovkon:	pushq	%rdx
	xorl	%edx, %edx
	call	ovkon2
	popq	%rdx
/* the address eax, that is asked for in each round: it may be in a register */
ovhot:	cmpl	$1, ovhow(%rip)
	jb	9f
	pushq	%rcx
	pushq	%rdx
	leaq	ovH(%rip), %rdx
	movl	ovhn(%rip), %ecx
1:	decl	%ecx
	js	2f
	cmpl	%eax, (%rdx)
	je	3f
	addq	$12, %rdx
	jmp	1b
2:	cmpl	$2, ovhow(%rip)			/* the first time: how many times each one is */
	je	8f
	cmpl	$OVH, ovhn(%rip)
	jae	8f
	incl	ovhn(%rip)
	movl	%eax, (%rdx)
	movl	$0, 4(%rdx)
	movl	$-1, 8(%rdx)
3:	incl	4(%rdx)
	cmpl	$2, ovhow(%rip)
	jne	8f
	cmpl	$0, 8(%rdx)
	js	8f
	movl	8(%rdx), %eax
8:	popq	%rdx
	popq	%rcx
9:	ret
/* registers for those that are asked for most: those above ovpk that are nobody's */
ovheat:
	pushq	%rbx
	movl	ovpk(%rip), %ebx
	movl	$1, %eax			/* (0 and 1 are used in between) */
	cmpl	%eax, %ebx
	cmovll	%eax, %ebx
1:	incl	%ebx
	cmpl	ovlo(%rip), %ebx
	jge	9f
	leaq	ovH(%rip), %rdx
	xorl	%esi, %esi
	xorl	%edi, %edi
	movl	ovhn(%rip), %ecx
2:	decl	%ecx
	js	4f
	cmpl	$0, 8(%rdx)
	jns	3f
	cmpl	%esi, 4(%rdx)
	jbe	3f
	movl	4(%rdx), %esi
	movq	%rdx, %rdi
3:	addq	$12, %rdx
	jmp	2b
4:	testq	%rdi, %rdi
	je	9f
	movl	%ebx, 8(%rdi)
	jmp	1b
9:	popq	%rbx
	ret
/* a register for something > eax */
ovget:	bsfl	ovfree(%rip), %eax
	jne	1f
	movl	$1, ovbad(%rip)
	xorl	%eax, %eax
1:	btrl	%eax, ovfree(%rip)
	cmpl	%eax, ovpk(%rip)
	jge	2f
	movl	%eax, ovpk(%rip)
2:	ret
/* where the value eax is: a register or an address > eax */
ovwhere:
	pushq	%rcx
	pushq	%rdx
	call	ovmap
	call	ovconst
	jnc	1f
	movq	%rcx, %rax
	call	ovkon
	jmp	9f
1:	leaq	oV(%rip), %rcx
	cmpb	$O_FCONST, (%rcx,%rax)
	jne	11f
	movq	IM(%rcx,%rax), %rax
	call	ovkon
	jmp	9f
11:	call	ovin
	jne	2f
	call	ovt
	movzbl	28(%rax), %eax
	andl	$15, %eax
	jmp	9f
2:	leaq	ovV(%rip), %rcx
	xorl	%edx, %edx
3:	cmpl	ovvn(%rip), %edx
	jge	4f
	cmpl	%eax, (%rcx,%rdx,4)
	je	5f
	incl	%edx
	jmp	3b
4:	cmpl	$23, %edx
	jae	6f
	movl	%eax, (%rcx,%rdx,4)
	incl	ovvn(%rip)
5:	movl	%edx, %eax
	shll	$5, %eax
	leaq	ovK0(%rip), %rcx
	addl	%ecx, %eax
	call	ovhot
	jmp	9f
6:	movl	$1, ovbad(%rip)
	xorl	%eax, %eax
9:	popq	%rdx
	popq	%rcx
	ret
/* the value eax was read once more: the last time its register is free */
ovdone:
	call	ovmap
	call	ovin
	jne	1f
	call	ovt
	decl	20(%rax)
	jne	1f
	movzbl	28(%rax), %eax
	testl	$0x80, %eax
	jne	1f
	btsl	%eax, ovfree(%rip)
1:	ret
/* the value eax in a register, for who can read only those > eax it, and edx 1 it is of nobody */
ovreg:	call	ovwhere
	xorl	%edx, %edx
	cmpl	$16, %eax
	jb	1f
	pushq	%rcx
	pushq	%rax
	call	ovget
	popq	%rcx
	pushq	%rax
	xorl	%edx, %edx
	movl	%eax, %esi
	movl	$VLDU, %edi
	call	vx
	popq	%rax
	popq	%rcx
	movl	$1, %edx
1:	ret
/* the step rbx is op edi (r8d 1: the two may change places) of r12d and r13d > its register */
ovtwo:
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movl	%edi, (%rsp)
	testl	%r8d, %r8d
	je	1f
	movl	%r12d, %eax
	call	ovwhere
	cmpl	$16, %eax
	jb	1f
	xchgl	%r12d, %r13d
1:	movl	%r12d, %eax
	call	ovreg
	movl	%eax, %r14d
	movl	%edx, 4(%rsp)
	movl	%r13d, %eax
	call	ovwhere
	movl	%eax, %r15d
	movl	%r12d, %eax
	call	ovdone
	movl	%r13d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	2f
	btsl	%r14d, ovfree(%rip)
2:	call	ovget
	movl	%eax, 8(%rsp)
	movl	%r15d, %ecx
	movl	%r14d, %edx
	movl	%eax, %esi
	movl	(%rsp), %edi
	call	vx
	movl	8(%rsp), %eax
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	ret
/* the comparison edi, four ones or zeros > eax its register, edx 1 when it is the other way round */
ovcmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	oV(%rip), %rbx
	addq	%rdi, %rbx
	movl	A(%rbx), %r12d
	movl	B(%rbx), %r13d
	movzbl	CC(%rbx), %ecx
	testb	$F_FLO, FL(%rbx)
	je	1f
	movl	$VCMPPD, %edi
	xorl	%r8d, %r8d
	call	ovtwo
	movzbl	CC(%rbx), %ecx			/* 2 < or not a number  3 >=  6 <= or not a number  7 > */
	andl	$3, %ecx
	movl	$0x1d19, %edx
	cmpb	$4, CC(%rbx)
	jb	11f
	movl	$0x1e1a, %edx
11:	andl	$1, %ecx
	shll	$3, %ecx
	shrl	%cl, %edx
	movl	%edx, %ecx
	call	ovb1x
	xorl	%edx, %edx
	jmp	3f
1:	movl	$VEQQ, %edi
	movl	$1, %r8d
	cmpl	$12, %ecx
	jb	2f
	movl	$VGTQ, %edi
	xorl	%r8d, %r8d
	cmpl	$14, %ecx
	jae	2f
	xchgl	%r12d, %r13d			/* a < b is b > a */
2:	call	ovtwo
	movzbl	CC(%rbx), %ecx
	xorl	%edx, %edx
	cmpl	$15, %ecx
	je	3f
	movl	%ecx, %edx
	andl	$1, %edx
	cmpl	$14, %ecx
	jne	3f
	movl	$1, %edx
3:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the register esi divided by rcx, when what it has is from 0 to 2^31 (it may be one more) > in the register esi */
ovdiv:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%esi, %r12d
	movq	%rcx, %r13
	leaq	-1(%rcx), %rax
	testq	%rcx, %rax
	jne	1f
	bsfq	%rcx, %rcx
	jmp	2f
1:	bsrq	%rcx, %rbx			/* l = rbx+1. (2^(31+l) / d + 1) x / 2^(31+l) */
	incl	%ebx
	leal	31(%rbx), %ecx
	movl	$1, %eax
	shlq	%cl, %rax
	xorl	%edx, %edx
	divq	%r13
	incq	%rax
	call	ovkon
	VX	VMULUDQ, %r12d, %r12d, %eax
	leal	31(%rbx), %ecx
2:	movl	$2, %edi
	movl	%r12d, %esi
	movl	%r12d, %edx
	call	vxsh
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the steps of four rounds, those that are at 4 ovu */
ovbody:
	IN	56
	leaq	oV(%rip), %rbp
	xorl	%r14d, %r14d
1:	cmpl	ovn(%rip), %r14d		/* who reads each one, again */
	jge	2f
	leaq	ovL(%rip), %rax
	movl	(%rax,%r14,4), %eax
	call	ovt
	movl	24(%rax), %ecx
	movl	%ecx, 20(%rax)
	incl	%r14d
	jmp	1b
2:	leaq	ovP(%rip), %r12			/* random numbers: these are the ones 16 later */
	movl	ovpn(%rip), %r13d
3:	cmpl	$5, 8(%r12)
	jne	4f
	movl	48(%r12), %r15d
	addl	ovu(%rip), %r15d
	movl	4(%r12), %eax
	call	ovt
	movl	%r15d, %ecx
	orl	$0x80, %ecx
	movb	%cl, 28(%rax)
	movl	$1, %eax			/* a^16, and c (1 + a + a^2 + ... a^15) */
	xorl	%edx, %edx
	movl	$16, %ecx
31:	addq	%rax, %rdx
	imulq	24(%r12), %rax
	decl	%ecx
	jne	31b
	imulq	32(%r12), %rdx
	andq	40(%r12), %rax
	andq	40(%r12), %rdx
	pushq	%rdx
	pushq	%rdx
	call	ovkon
	VX	VMULUDQ, %r15d, %r15d, %eax
	popq	%rax
	popq	%rax
	call	ovkon
	VX	VADDQ, %r15d, %r15d, %eax
	movq	40(%r12), %rax
	call	ovkon
	VX	VAND, %r15d, %r15d, %eax
4:	addq	$64, %r12
	decl	%r13d
	jne	3b
	xorl	%r14d, %r14d
.Lob_next:
	cmpl	ovrn(%rip), %r14d
	jne	41f
	call	ovruns
41:	cmpl	ovn(%rip), %r14d
	jge	.Lob_end
	leaq	ovL(%rip), %rax
	movl	(%rax,%r14,4), %ebx
	incl	%r14d
	movl	%ebx, %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	.Lob_next
5:	cmpb	$3, 29(%rax)			/* it is there already */
	je	.Lob_next
	testb	$0x80, 28(%rax)
	jne	.Lob_next
	movzbl	(%rbp,%rbx), %ecx
	movl	A(%rbp,%rbx), %r12d
	movl	B(%rbp,%rbx), %r13d
	movl	$1, %r8d
	movl	$VADDQ, %edi
	cmpl	$O_ADD, %ecx
	je	6f
	movl	$VAND, %edi
	cmpl	$O_AND, %ecx
	je	6f
	cmpl	$O_VAND, %ecx
	je	6f
	cmpl	$O_VPICK, %ecx
	je	6f
	movl	$VOR, %edi
	cmpl	$O_VOR, %ecx
	je	6f
	cmpl	$O_VORS, %ecx
	je	6f
	xorl	%r8d, %r8d
	movl	$VANDN, %edi
	cmpl	$O_VANDN, %ecx
	je	6f
	cmpl	$O_VPICKN, %ecx
	je	6f
	cmpl	$O_VCMP, %ecx
	jne	61f
	movl	%ebx, %edi
	call	ovcmp
	jmp	.Lob_put
61:	movl	$VSUBQ, %edi
	cmpl	$O_SUB, %ecx
	je	6f
	movl	$VADDPD, %edi
	cmpl	$O_FADD, %ecx
	je	6f
	movl	$VSUBPD, %edi
	cmpl	$O_FSUB, %ecx
	je	6f
	movl	$VMULPD, %edi
	cmpl	$O_FMUL, %ecx
	je	6f
	movl	$VDIVPD, %edi
	cmpl	$O_FDIV, %ecx
	je	6f
	cmpl	$O_ITOF, %ecx			/* below 2^51: x + 1.5 2^52, as bits, and less that */
	jne	62f
	movabsq	$0x4338000000000000, %rax
	call	ovkon
	movl	%eax, 16(%rsp)
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r12d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	611f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
611:	call	ovget
	movl	%eax, %r12d
	VX	VADDQ, %r12d, (%rsp), 16(%rsp)
	VX	VSUBPD, %r12d, %r12d, 16(%rsp)
	movl	%r12d, %eax
	jmp	.Lob_put
62:	cmpl	$O_FMA, %ecx			/* d = c; d = a*b + d */
	jne	621f
	movl	IM(%rbp,%rbx), %eax
	call	ovwhere
	movl	%eax, (%rsp)
	call	ovget
	movl	%eax, 16(%rsp)
	VX	VLDU, 16(%rsp), $0, (%rsp)
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r13d, %eax
	call	ovwhere
	movl	%eax, 8(%rsp)
	VX	VFMPD, 16(%rsp), (%rsp), 8(%rsp)
	movl	%r12d, %eax
	call	ovdone
	movl	%r13d, %eax
	call	ovdone
	movl	IM(%rbp,%rbx), %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	622f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
622:	movl	16(%rsp), %eax
	jmp	.Lob_put
621:	cmpl	$O_VMAX, %ecx
	jb	7f
	cmpl	$O_VMIN, %ecx
	ja	7f
	movl	%r12d, %eax
	call	ovrange
	call	ov32
	jc	63f
	movl	%r13d, %eax
	call	ovrange
	call	ov32
	jc	63f
	movl	$1, %r8d
	movl	$VMAXSD, %edi
	cmpb	$O_VMAX, (%rbp,%rbx)
	je	6f
	movl	$VMINSD, %edi
	jmp	6f
63:	movl	%r12d, %eax			/* more than 32 bits: is one more than the other? */
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r13d, %eax
	call	ovreg
	movl	%eax, 8(%rsp)
	movl	%edx, 12(%rsp)
	call	ovget
	movl	%eax, 16(%rsp)
	VX	VGTQ, 16(%rsp), (%rsp), 8(%rsp)
	movl	(%rsp), %ecx
	movl	8(%rsp), %edx
	cmpb	$O_VMAX, (%rbp,%rbx)
	je	64f
	xchgl	%ecx, %edx
64:	movl	16(%rsp), %esi
	movl	$VBLEND, %edi
	call	vx
	movl	16(%rsp), %ecx
	shll	$4, %ecx
	call	ovb1
	movl	%r12d, %eax
	call	ovdone
	movl	%r13d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	65f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
65:	cmpl	$0, 12(%rsp)
	je	66f
	movl	8(%rsp), %eax
	btsl	%eax, ovfree(%rip)
66:	movl	16(%rsp), %eax
	jmp	.Lob_put
6:	addq	%rbp, %rbx
	call	ovtwo
	subq	%rbp, %rbx
.Lob_put:					/* it is in the register eax */
	movl	%eax, %ecx
	movl	%ebx, %eax
	call	ovt
	movb	%cl, 28(%rax)
	cmpb	$2, 29(%rax)
	jne	.Lob_next
	movl	%ebx, %eax
	call	ovdone
	jmp	.Lob_next
7:	cmpl	$O_MUL, %ecx
	jne	9f
	movl	%r12d, %eax
	call	ovrange
	movq	%rax, %rsi
	movq	%rdx, %rdi
	movl	%r13d, %eax
	call	ovrange
	call	ov32
	jc	71f
	movq	%rsi, %rax
	movq	%rdi, %rdx
	call	ov32
	jc	71f
	movl	$VMULDQ, %edi
	movl	$1, %r8d
	jmp	6b
71:	movl	%r13d, %eax
	call	ovpow
	jnc	72f
	movl	%r12d, %eax
	call	ovpow
	jc	73f
	xchgl	%r12d, %r13d
72:	movl	$6, %edi
	jmp	81f
73:	movl	$VMULUDQ, %edi
	movl	$1, %r8d
	jmp	6b
81:	movl	%ecx, 8(%rsp)			/* r12d shifted by ecx, how: edi */
	movl	%edi, 12(%rsp)
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r12d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	82f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
82:	call	ovget
	movl	%eax, 4(%rsp)
	movl	%eax, %edx
	movl	(%rsp), %esi
	movl	8(%rsp), %ecx
	movl	12(%rsp), %edi
	call	vxsh
	movl	4(%rsp), %eax
	jmp	.Lob_put
9:	cmpl	$O_ELEM, %ecx
	jne	10f
	movl	%r13d, %eax
	call	ovindex
	movq	%rdx, %r15
	movl	%r12d, %eax
	call	ovbase
	movl	%eax, %ecx
	pushq	%rcx
	pushq	%rcx
	call	ovget
	popq	%rcx
	popq	%rcx
	movl	%eax, (%rsp)
	movl	%eax, %esi
	movl	ovu(%rip), %r8d
	imull	ovst(%rip), %r8d
	leal	(%r15,%r8,4), %r8d
	shll	$3, %r8d
	cmpl	$1, ovst(%rip)
	jne	93f
	movl	$VLDU, %edi
	call	vxlist
	jmp	99f
93:	movl	%ecx, 4(%rsp)			/* each second one: 0 _ 2 _ and _ 4 _ 6, that is 0 4 2 6 */
	movl	%r8d, 8(%rsp)
	call	ovget
	movl	%eax, 12(%rsp)
	cmpl	$3, ovst(%rip)
	ja	96f
	movl	$VLDU, %edi
	call	95f
	je	94f				/* each third one: 0 _ _ 3, _ _ 6 _ and _ 9 _ _ */
	movl	$48, %r8d
	movl	$0x30, %ecx
	movl	$VBCQ, %edi
	call	97f
	movl	$72, %r8d
	movl	$0x0c, %ecx
	movl	$VBCQ, %edi
	call	97f
	VX	VPERQ, (%rsp), $0, (%rsp)
	movl	$0x6c, %ecx
	call	ovb1
	jmp	98f
94:	movl	$24, %r8d
	movl	$0xcc, %ecx
	movl	$VLDU, %edi
	call	97f
	VX	VPERQ, (%rsp), $0, (%rsp)
	movl	$0xd8, %ecx
	call	ovb1
	jmp	98f
95:	movl	8(%rsp), %esi			/* the first one > ZF: the step is 2 */
	movl	12(%rsp), %ecx
	movl	16(%rsp), %r8d
	call	vxlist
	cmpl	$2, ovst(%rip)
	ret
96:	movl	$VBCQ, %edi			/* further than that: each one by itself, four times, and its place of each */
	call	95b
	.irp	k, 1, 2, 3
	imull	$8*\k, ovst(%rip), %r8d
	movl	$3<<(2*\k), %ecx
	movl	$VBCQ, %edi
	call	97f
	.endr
	jmp	98f
97:	pushq	%rcx				/* the one r8d after the first, by edi, for the places ecx */
	addl	16+8(%rsp), %r8d
	movl	16+4(%rsp), %ecx
	movl	16+12(%rsp), %esi
	call	vxlist
	VX	VPBLD, 16(%rsp), 16(%rsp), 16+12(%rsp)
	popq	%rcx
	jmp	ovb1
98:	movl	12(%rsp), %eax
	btsl	%eax, ovfree(%rip)
99:
	movl	(%rsp), %r15d
	cmpb	$0, TY(%rbp,%rbx)
	jne	92f
	xorl	$1, ovor(%rip)			/* is it as big as that? Two registers, one time each */
	movl	ovtop(%rip), %r12d
	addl	ovor(%rip), %r12d
	cmpl	$0, ovsg(%rip)
	jne	91f
	VX	VOR, %r12d, %r12d, %r15d
	jmp	92f
91:	call	ovget
	movl	%eax, %r13d
	movl	ovk(%rip), %ecx
	movl	$1, %eax
	shlq	%cl, %rax
	call	ovkon
	VX	VADDQ, %r13d, %r15d, %eax
	VX	VOR, %r12d, %r12d, %r13d
	btsl	%r13d, ovfree(%rip)
92:	movl	%r15d, %eax
	jmp	.Lob_put
10:	cmpl	$O_VSEL, %ecx
	jne	12f
	movl	IM(%rbp,%rbx), %eax
	call	ovwhere
	movl	%eax, %r15d
101:	movl	%r13d, %eax			/* who goes when it is not so: a register */
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r12d, %eax
	call	ovwhere
	movl	%eax, 8(%rsp)
	movl	%r12d, %eax
	call	ovdone
	movl	%r13d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	102f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
102:	movl	IM(%rbp,%rbx), %eax
	call	ovdone
	call	ovget
	movl	%eax, %r12d
	VX	VBLEND, %r12d, (%rsp), 8(%rsp)
	movl	%r15d, %ecx
	shll	$4, %ecx
	call	ovb1
	movl	%r12d, %eax
	jmp	.Lob_put
12:	cmpl	$O_LEA, %ecx
	jne	14f
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r12d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	121f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
121:	call	ovget
	movl	%eax, %r12d
	movzbl	CC(%rbp,%rbx), %eax
	call	ovkon
	VX	VMULDQ, %r12d, (%rsp), %eax
	movq	IM(%rbp,%rbx), %rax
	testq	%rax, %rax
	je	122f
	call	ovkon
	VX	VADDQ, %r12d, %r12d, %eax
122:	movl	%r12d, %eax
	jmp	.Lob_put
14:						/* x/d, or what is left of it. r13 d */
	cmpl	$O_VOUT, %ecx
	je	.Lob_out
	movl	%ecx, 16(%rsp)
	movl	%r13d, %eax
	call	ovconst
	movq	%rcx, 24(%rsp)
	movl	%r12d, %eax
	call	ovrange
	movq	%rax, 32(%rsp)
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	call	ovget
	movl	%eax, %r15d			/* the answer */
	movl	(%rsp), %ecx
	movl	%ecx, 8(%rsp)
	cmpq	$0, 32(%rsp)
	jns	141f
	call	ovget				/* below 0: that of -x, and the other way round */
	movl	%eax, %r13d
	VX	VXOR, %r13d, %r13d, %r13d
	VX	VGTQ, %r13d, %r13d, (%rsp)
	VX	VXOR, %r15d, %r13d, (%rsp)
	VX	VSUBQ, %r15d, %r15d, %r13d
	jmp	142f
141:	VX	(0x6f|V66|V0F|VL), %r15d, $0, (%rsp)
142:	movq	24(%rsp), %rcx
	movl	%r15d, %esi
	call	ovdiv
	cmpq	$0, 32(%rsp)
	jns	143f
	VX	VXOR, %r15d, %r15d, %r13d
	VX	VSUBQ, %r15d, %r15d, %r13d
	btsl	%r13d, ovfree(%rip)
143:	cmpl	$O_REM, 16(%rsp)
	jne	144f
	movq	24(%rsp), %rax
	call	ovkon
	VX	VMULDQ, %r15d, %r15d, %eax
	VX	VSUBQ, %r15d, (%rsp), %r15d
144:	movl	%r12d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	145f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
145:	movl	%r15d, %eax
	jmp	.Lob_put
.Lob_out:					/* x - a + 2^63 > how many - 1 - 2^63 */
	movl	%r12d, %eax
	call	ovreg
	movl	%eax, (%rsp)
	movl	%edx, 4(%rsp)
	movl	%r12d, %eax
	call	ovdone
	cmpl	$0, 4(%rsp)
	je	1f
	movl	(%rsp), %eax
	btsl	%eax, ovfree(%rip)
1:	call	ovget
	movl	%eax, %r12d
	MN	%rax
	subq	IM(%rbp,%r13), %rax
	call	ovkon
	VX	VADDQ, %r12d, (%rsp), %eax
	MN	%rax
	addq	IM(%rbp,%rbx), %rax
	decq	%rax
	call	ovkon
	VX	VGTQ, %r12d, %r12d, %eax
	movl	%r13d, %eax
	call	ovdone
	movl	%r12d, %eax
	jmp	.Lob_put
.Lob_end:
	call	ovputs
	leaq	ovP(%rip), %r12			/* what goes to the sums */
	movl	ovpn(%rip), %r13d
1:	call	ovred
	addq	$64, %r12
	decl	%r13d
	jne	1b
	leaq	ovP(%rip), %r12			/* each index 4 rounds more */
	movl	ovpn(%rip), %r13d
1:	cmpl	$1, 8(%r12)
	jne	2f
	movl	(%r12), %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	2f
	movq	24(%r12), %rax
	shlq	$2, %rax
	call	ovkon
	VX	VADDQ, 48(%r12), 48(%r12), %eax
2:	addq	$64, %r12
	decl	%r13d
	jne	1b
	OUT	56
/* what goes to the lists, and is kept for the sums of Floats */
ovputs:
	IN	24
	leaq	ovQ(%rip), %r12
	movl	ovqn(%rip), %r13d
1:	decl	%r13d
	js	5f
	movl	4(%r12), %eax
	call	ovreg
	movl	%eax, %r14d
	movl	%edx, %r15d
	cmpl	$0, 20(%r12)
	jne	2f
	movl	%r14d, %esi
	movl	16(%r12), %ecx
	movl	ovu(%rip), %r8d
	shll	$5, %r8d
	movl	$VSTU, %edi
	cmpl	$1, ovst(%rip)
	jne	11f
	call	vxlist
	testl	$1, ovu(%rip)			/* each 64 bytes: those that it will write in a while, asked for to be written */
	jne	3f
	addl	$OVAHEAD, %r8d
	call	vxsoon
	jmp	3f
11:	call	vxbase
	testl	$1, ovu(%rip)
	jne	3f
	addl	$OVAHEAD, %r8d
	movq	jp(%rip), %r11			/* prefetchw [ecx + r8d] */
	cmpl	$8, %ecx
	jb	12f
	movb	$0x41, (%r11)
	incq	%r11
12:	movw	$0x0d0f, (%r11)
	andl	$7, %ecx
	leal	0x88(%rcx), %eax
	movb	%al, 2(%r11)
	movl	%r8d, 3(%r11)
	addq	$7, %r11
	movq	%r11, jp(%rip)
	jmp	3f
2:	movl	8(%r12), %eax			/* only those: they go first, and as many are written over the next time */
	andl	$-2, %eax
	movl	%eax, (%rsp)
	call	ovwhere
	VX	VMSK, ovt32(%rip), $0, %eax
	testb	$1, 8(%r12)
	je	21f
	movl	$6, %edi
	movl	ovt32(%rip), %edx
	movl	$15, %ecx
	call	oimmop
21:	ENC	0xc1, $4, ovt32(%rip)		/* shl t,5 */
	movl	$5, %ecx
	call	ovb1
	call	ovget
	movl	%eax, 4(%rsp)
	movl	%eax, %esi
	movl	ovt32(%rip), %ecx
	leaq	ft_perm(%rip), %r8
	movl	$VLDU, %edi
	call	vxbase
	VX	VPERMD, 4(%rsp), 4(%rsp), %r14d
	movl	4(%rsp), %esi
	movl	16(%r12), %ecx
	xorl	%r8d, %r8d
	movl	$VSTU, %edi
	call	vxbase
	movl	4(%rsp), %eax
	btsl	%eax, ovfree(%rip)
	ENC	0xb8|OF|0xf3000000, ovt32(%rip), ovt32(%rip)	/* popcnt t,t */
	movl	16(%r12), %ecx			/* lea p,[p+8t] */
	movl	%ecx, %esi
	movl	ovt32(%rip), %edx
	xorl	%r8d, %r8d
	movl	$0x8d|W, %edi
	call	omem
	movq	jp(%rip), %r11
	call	ovscale
	movl	(%rsp), %eax
	call	ovdone
3:	testl	%r15d, %r15d
	je	4f
	btsl	%r14d, ovfree(%rip)
4:	movl	4(%r12), %eax
	call	ovdone
	addq	$32, %r12
	jmp	1b
5:	leaq	ovP(%rip), %r12
	movl	ovpn(%rip), %r13d
6:	cmpl	$6, 8(%r12)
	jne	8f
	movl	12(%r12), %eax
	call	ovreg
	movl	%eax, %r14d
	movl	%edx, %r15d
	movl	%eax, %esi
	movl	48(%r12), %ecx
	movl	ovu(%rip), %r8d
	shll	$5, %r8d
	movl	$VSTU, %edi
	call	vxlist
	testl	%r15d, %r15d
	je	7f
	btsl	%r14d, ovfree(%rip)
7:	movl	12(%r12), %eax
	call	ovdone
8:	addq	$64, %r12
	decl	%r13d
	jne	6b
	OUT	24
/* the address that omem just made, with nothing added: its index by 8 */
ovscale:
	movzbl	-1(%r11), %eax
	cmpb	$0, %al				/* a number of one byte after it? */
	jne	1f
	orb	$0xc0, -2(%r11)
	ret
1:	orb	$0xc0, -1(%r11)
	ret
/* what is there for the phi r12 */
ovred:
	pushq	%r14
	movl	ovna(%rip), %r14d
	decl	%r14d
	andl	ovu(%rip), %r14d
	addl	48(%r12), %r14d			/* which of its registers */
	movl	8(%r12), %ecx
	movl	12(%r12), %eax
	cmpl	$3, %ecx
	je	5f
	cmpl	$2, %ecx
	je	3f
	cmpl	$4, %ecx
	jne	9f
	call	ovwhere
	movl	%eax, %ecx
	movl	52(%r12), %edi
	jmp	4f
3:	call	ovwhere
	movl	%eax, %ecx
	movl	$VADDQ, %edi
4:	movl	%r14d, %edx
	movl	%r14d, %esi
	call	vx
	movl	12(%r12), %eax
	call	ovdone
	jmp	9f
5:	call	ovwhere
	movl	%eax, %ecx
	movl	$VSUBQ, %edi
	cmpl	$0, 20(%r12)
	je	4b
	movl	$VADDQ, %edi
	jmp	4b
9:	popq	%r14
	ret
/* the register where the list eax is > eax. ovgpr: one for the thing eax, that is below 0 */
ovgpr:	pushq	%rcx
	pushq	%rdx
	jmp	0f
ovbase:
	pushq	%rcx
	pushq	%rdx
	leaq	oV(%rip), %rcx
	movl	RG(%rcx,%rax), %edx
	cmpl	$16, %edx
	jb	8f
0:	leaq	ovB(%rip), %rcx
	xorl	%edx, %edx
	pushq	%rsi
	movl	ovgp(%rip), %esi		/* those that nobody asks for in between: they are kept, when somebody has them */
1:	cmpl	ovbn(%rip), %edx
	jge	2f
	cmpl	%eax, (%rcx,%rdx,8)
	je	4f
	movl	4(%rcx,%rdx,8), %edi
	btrl	%edi, %esi
	incl	%edx
	jmp	1b
2:	movl	ousd(%rip), %edi		/* one of nobody, if there is */
	notl	%edi
	andl	$OCALLER, %edi
	andl	%esi, %edi
	cmovel	%esi, %edi
	bsfl	%edi, %edi
	je	5f
	cmpl	$7, %edx
	jae	5f
	movl	%eax, (%rcx,%rdx,8)
	movl	%edi, 4(%rcx,%rdx,8)
	incl	ovbn(%rip)
4:	movl	4(%rcx,%rdx,8), %edx
	popq	%rsi
	jmp	8f
5:	popq	%rsi
	movl	$1, ovbad(%rip)
	xorl	%edx, %edx
8:	movl	%edx, %eax
	popq	%rdx
	popq	%rcx
	ret
/* rax with the number rcx, as edi says (0 add, 7 compare..) */
ovimm:	xorl	%edx, %edx
	jmp	oimmop
/* [the address ecx], rax (edi 0x89) or the other way round (0x8b) */
ovmem:	pushq	%rcx
	movl	%edi, %ecx
	EM	0x48
	call	ovb1
	EM	0x04,0x25
	popq	%rax
	jmp	je4

/* registers of the caller, there (edi VSDST) or back */
ovkeep:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %r12d
	xorl	%ebx, %ebx
3:	cmpl	ovbn(%rip), %ebx
	jge	5f
	leaq	ovB(%rip), %rcx
	movl	4(%rcx,%rbx,8), %esi
	movl	ousd(%rip), %eax
	orl	$OCALLEE, %eax
	btl	%esi, %eax
	jnc	4f
	leaq	ovG(%rip), %rdx
	leal	OADDR(%rdx,%rsi,8), %edx
	movl	$0x89|W, %edi
	cmpl	$VSDST, %r12d
	je	31f
	movl	$0x8b|W, %edi
31:	call	oenc
4:	incl	%ebx
	jmp	3b
5:
	movl	$18, %ebx
1:	btl	%ebx, ousd(%rip)
	jnc	2f
	leal	-16(%rbx), %esi
	leaq	ovS(%rip), %rcx
	leaq	(%rcx,%rsi,8), %rcx
	xorl	%edx, %edx
	movl	%r12d, %edi
	call	vx
2:	incl	%ebx
	cmpl	$32, %ebx
	jb	1b
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* all of it. Its constants are at ovpool > ovbad 1 there are not registers enough */
ovgen:
	IN	40
	leaq	oV(%rip), %rbp
	movl	$0, ovbad(%rip)
	movl	$0, ovjsn(%rip)
	movl	$0, ovjen(%rip)
	movl	$0, ovor(%rip)
	movl	$OCALLER|OCALLEE&~(1<<12), %r14d	/* who may be asked for in between: phis, lists */
	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
11:	movl	(%rbx), %eax
	call	19f
	addq	$64, %rbx
	decl	%r13d
	jne	11b
	xorl	%r13d, %r13d
12:	cmpl	ovn(%rip), %r13d
	jge	14f
	leaq	ovL(%rip), %rax
	movl	(%rax,%r13,4), %ecx
	incl	%r13d
	cmpb	$O_ELEM, (%rbp,%rcx)
	jne	12b
	movl	A(%rbp,%rcx), %eax
	call	19f
	jmp	12b
14:	leaq	ovQ(%rip), %rbx
	movl	ovqn(%rip), %r13d
15:	decl	%r13d
	js	18f
	movl	12(%rbx), %eax
	call	19f
	movl	(%rbx), %eax
	movl	A(%rbp,%rax), %eax
	call	19f
	addq	$32, %rbx
	jmp	15b
19:	movl	RG(%rbp,%rax), %eax
	cmpl	$16, %eax
	jae	191f
	btrl	%eax, %r14d
191:	ret
18:	movl	%r14d, ovgp(%rip)
	/* registers that stay */
	movl	$16, %r12d
	cmpl	$0, ovhas(%rip)
	je	1f
	movl	$14, %r12d
	movl	%r12d, ovtop(%rip)
1:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
2:	movl	8(%rbx), %ecx
	cmpl	$1, %ecx
	jne	3f
	movl	(%rbx), %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	5f
	decl	%r12d
	movl	%r12d, %ecx
	orl	$0x80, %ecx
	movb	%cl, 28(%rax)
	jmp	4f
3:	movl	$4, %eax
	cmpl	$6, %ecx
	jne	31f
	leal	-100(,%r13,4), %eax		/* a place in memory */
	call	ovgpr
	movl	%eax, 48(%rbx)
	jmp	5f
31:	cmpl	$5, %ecx
	cmovnel	ovna(%rip), %eax
	cmpl	$7, %ecx
	jne	32f
	movl	$1, %eax
32:	subl	%eax, %r12d
4:	movl	%r12d, 48(%rbx)
5:	addq	$64, %rbx
	decl	%r13d
	jne	2b
	cmpl	$3, %r12d
	jl	.Log_bad
	leaq	ovQ(%rip), %rbx
	movl	ovqn(%rip), %r13d
	xorl	%r14d, %r14d
21:	decl	%r13d
	js	22f
	leal	-8(,%r13,4), %eax
	negl	%eax
	subl	$200, %eax
	call	ovgpr
	movl	%eax, 16(%rbx)
	orl	20(%rbx), %r14d
	addq	$32, %rbx
	jmp	21b
22:	testl	%r14d, %r14d
	je	23f
	movl	$-300, %eax
	call	ovgpr
	movl	%eax, ovt32(%rip)
23:
	movl	%r12d, %ecx
	movl	%ecx, ovlo(%rip)
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	movl	%eax, ovfree(%rip)
	/* AVX2, here too? */
	call	8f
	EM	0x74,0
	movq	jp(%rip), %r12
	leaq	nat_cpuq(%rip), %rdi
	call	jcallq
	call	8f
	TOLOOP	5
	movq	jp(%rip), %rax
	subq	%r12, %rax
	movb	%al, -1(%r12)
	jmp	9f
8:	EM	0x83,0x3c,0x25
	leaq	avx2(%rip), %rax
	call	je4
	EM	1
	ret
9:	/* how many rounds */
	movl	ovmain(%rip), %eax
	leaq	ovP(%rip), %rbx
	addq	%rax, %rbx
	movl	ovbr(%rip), %r12d
	movl	B(%rbp,%r12), %eax
	xorl	%edi, %edi
	call	oload
	movl	$7, %edi
	movl	$0x7fffffff, %ecx
	call	ovimm
	TOLOOP	7
	movl	(%rbx), %eax
	movl	$RCX, %edi
	call	oload
	movl	$7, %edi
	movl	$RCX, %edx
	movl	$0x7fffffff, %ecx
	call	oimmop
	TOLOOP	7
	EM	0x48,0x29,0xc8			/* sub rax,rcx */
	movq	24(%rbx), %rcx
	decq	%rcx
	subq	ovcadj(%rip), %rcx
	cmpb	$14, CC(%rbp,%r12)
	jne	1f
	incq	%rcx
1:	testq	%rcx, %rcx
	je	11f
	xorl	%edi, %edi
	call	ovimm
11:	cmpq	$1, 24(%rbx)
	je	2f
	EM	0x48,0x85,0xc0			/* test rax,rax */
	TOLOOP	8
	movq	24(%rbx), %rax
	leaq	-1(%rax), %rcx
	testq	%rax, %rcx
	jne	12f
	bsfq	%rax, %rcx
	EM	0x48,0xc1,0xe8			/* shr rax,k */
	call	ovb1
	jmp	2f
12:	EM	0x31,0xd2,0xb9			/* xor edx,edx; mov ecx,s; div rcx */
	movl	24(%rbx), %eax
	call	je4
	EM	0x48,0xf7,0xf1
2:	xorl	%r12d, %r12d			/* and no more than the lists have */
3:	cmpl	ovn(%rip), %r12d
	jge	4f
	leaq	ovL(%rip), %rax
	movl	(%rax,%r12,4), %r13d
	incl	%r12d
	cmpb	$O_BOUND, (%rbp,%r13)
	jne	3b
	movl	A(%rbp,%r13), %eax
	call	ovindex
	movq	%rdx, %r14
	movq	24(%rax), %r15
	leaq	ovP(%rip), %rcx			/* the same that ends the loop is asked for? */
	movslq	ovmain(%rip), %rdx
	addq	%rdx, %rcx
	cmpq	%rcx, %rax
	jne	32f
	movl	ovbr(%rip), %ecx
	cmpb	$12, CC(%rbp,%rcx)
	jne	32f
	movl	B(%rbp,%rcx), %ecx
	cmpl	%ecx, B(%rbp,%r13)
	jne	32f
	testq	%r14, %r14			/* it ends when i + ovcadj gets there, and this one is not after that */
	js	32f
	cmpq	%r14, ovcadj(%rip)
	jge	3b
32:	movl	(%rax), %eax
	movl	$RDX, %edi
	call	oload
	movl	B(%rbp,%r13), %eax
	movl	$RCX, %edi
	call	oload
	movq	%r14, %rcx
	movl	$RDX, %edx
	xorl	%edi, %edi
	call	oimmop
	EM	0x48,0x85,0xd2			/* test rdx,rdx: from 0 on */
	TOLOOP	8
	EM	0x48,0x29,0xd1			/* sub rcx,rdx */
	cmpq	$1, %r15
	je	31f
	EM	0x48,0x83,0xc1			/* (rcx+s-1)/s: add rcx,s-1; xchg rax,rcx; cqo; idiv s */
	leal	-1(%r15), %ecx
	call	ovb1
	EM	0x48,0x91,0x48,0x99,0x48,0xf7,0x3c,0x25
	movq	%r15, %rax
	call	ovkon
	call	je4
31:	EM	0x48,0x39,0xc1,0x48,0x0f,0x4c,0xc1	/* cmp rcx,rax; cmovl rax,rcx */
	jmp	3b
4:	movl	$7, %edi
	movl	$32, %ecx
	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
41:	cmpl	$5, 8(%rbx)
	jne	42f
	movl	$256, %ecx
42:	cmpl	$6, 8(%rbx)
	jne	43f
	movl	$160, %ecx
43:	addq	$64, %rbx
	decl	%r13d
	jne	41b
	call	ovimm
	TOLOOP	12
	movl	$0x89, %edi
	leaq	ovR(%rip), %rcx
	call	ovmem
	leaq	ovP(%rip), %rbx			/* other indexes, from 0 to 2^31 as well */
	movl	ovpn(%rip), %r13d
5:	cmpl	$1, 8(%rbx)
	jne	6f
	leaq	ovP(%rip), %rax
	movl	ovmain(%rip), %ecx
	addq	%rcx, %rax
	cmpq	%rbx, %rax
	je	6f
	movl	(%rbx), %eax
	movl	$RCX, %edi
	call	oload
	movl	$7, %edi
	movl	$RCX, %edx
	movl	$1<<30, %ecx
	call	oimmop
	TOLOOP	7
	EM	0x48,0x69,0xd0			/* imul rdx,rax,s */
	movl	24(%rbx), %eax
	call	je4
	movl	$7, %edi
	movl	$RDX, %edx
	movl	$1<<30, %ecx
	call	oimmop
	TOLOOP	7
6:	addq	$64, %rbx
	decl	%r13d
	jne	5b
	movl	$VSDST, %edi
	call	ovkeep
	xorl	%r12d, %r12d			/* the numbers from before: are they as big as that? Four times each */
7:	cmpl	ovvn(%rip), %r12d
	jge	8f
	leaq	ovV(%rip), %rax
	movl	(%rax,%r12,4), %eax
	xorl	%edi, %edi
	call	oload
	leaq	ovV(%rip), %rax
	movl	(%rax,%r12,4), %eax
	cmpb	$0, TY(%rbp,%rax)
	jne	72f
	EM	0x48,0x89,0xc1
	movl	ovk(%rip), %ebx
	cmpl	$0, ovsg(%rip)
	je	71f
	EM	0x48,0xba			/* mov rdx,2^k; add rcx,rdx */
	movl	%ebx, %ecx
	movl	$1, %eax
	shlq	%cl, %rax
	call	je8
	EM	0x48,0x01,0xd1
	incl	%ebx
71:	EM	0x48,0xc1,0xe9			/* shr rcx,k */
	movl	%ebx, %ecx
	call	ovb1
	TOEND	5
72:	call	ovfour				/* rax to ymm0 */
	movl	%r12d, %ecx
	shll	$5, %ecx
	leaq	ovK0(%rip), %rax
	addl	%eax, %ecx
	xorl	%esi, %esi
	xorl	%edx, %edx
	movl	$VSTU, %edi
	call	vx
	incl	%r12d
	jmp	7b
8:	cmpl	$2, ovpass(%rip)		/* those that are asked for in each round */
	jne	80f
	leaq	ovH(%rip), %rbx
	movl	ovhn(%rip), %r12d
78:	decl	%r12d
	js	80f
	cmpl	$0, 8(%rbx)
	js	79f
	VX	VLDU, 8(%rbx), $0, (%rbx)
79:	addq	$12, %rbx
	jmp	78b
80:	xorl	%r12d, %r12d			/* the lists that are not in a register */
81:	cmpl	ovbn(%rip), %r12d
	jge	82f
	leaq	ovB(%rip), %rcx
	movl	(%rcx,%r12,8), %eax
	movl	4(%rcx,%r12,8), %edi
	incl	%r12d
	testl	%eax, %eax
	js	81b
	call	oload
	jmp	81b
82:	cmpl	$0, ovqn(%rip)
	je	86f
	movl	$0x8b, %edi
	leaq	ovR(%rip), %rcx
	call	ovmem
	movl	$0x89, %edi
	leaq	ovR0(%rip), %rcx
	call	ovmem
	xorl	%r12d, %r12d
	leaq	ovQ(%rip), %rbx
83:	movl	(%rbx), %eax
	movl	A(%rbp,%rax), %eax
	movl	$RCX, %edi
	call	oload
	call	ovlong
	movl	$0x89, %edi
	leaq	ovL0(%rip), %rcx
	leaq	(%rcx,%r12,8), %rcx
	call	ovmem
	addq	$32, %rbx
	incl	%r12d
	cmpl	ovqn(%rip), %r12d
	jb	83b
86:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
.Log_phi:
	movl	8(%rbx), %ecx
	cmpl	$4, %ecx
	jne	1f
	movl	(%rbx), %eax			/* 32 bits? */
	xorl	%edi, %edi
	call	oload
	EM	0x48,0x63,0xc8,0x48,0x39,0xc1	/* movslq rcx,eax; cmp rcx,rax */
	TOEND	5
	jmp	9f
1:	cmpl	$1, %ecx
	jne	2f
	movl	(%rbx), %eax
	call	ovt
	cmpl	$0, 24(%rax)
	je	9f
	movl	(%rbx), %eax
	xorl	%edi, %edi
	call	oload
	call	ovfour
	xorl	%eax, %eax
	movq	24(%rbx), %rdx
	call	ovkon2
	VX	VADDQ, 48(%rbx), $0, %eax
	jmp	9f
2:	cmpl	$5, %ecx
	jne	9f
	movl	(%rbx), %eax			/* the 15 that would go before it, and it */
	xorl	%edi, %edi
	call	oload
	EM	0x48,0xba			/* mov rdx,2^k-1; cmp rax,rdx */
	movq	40(%rbx), %rax
	call	je8
	EM	0x48,0x39,0xd0
	TOEND	7
	movq	24(%rbx), %rcx			/* 1/a: a itself is right in three bits, and each time in twice as many */
	movq	%rcx, %rax
	.rept	5
	movq	%rax, %rdx
	imulq	%rcx, %rdx
	negq	%rdx
	addq	$2, %rdx
	imulq	%rdx, %rax
	.endr
	andq	40(%rbx), %rax
	pushq	%rax
	pushq	%rax
	EM	0x48,0xb9
	popq	%rax
	popq	%rax
	call	je8
	movl	$15, %r12d
3:	movl	$0x89, %edi
	leaq	ovY(%rip), %rcx
	leaq	(%rcx,%r12,8), %rcx
	call	ovmem
	decl	%r12d
	js	4f
	movq	32(%rbx), %rcx
	movl	$5, %edi
	call	ovimm
	EM	0x48,0x0f,0xaf,0xc1,0x48,0x21,0xd0	/* imul rax,rcx; and rax,rdx */
	jmp	3b
4:	xorl	%r12d, %r12d
5:	movl	%r12d, %ecx
	shll	$5, %ecx
	leaq	ovY(%rip), %rax
	addl	%eax, %ecx
	movl	48(%rbx), %esi
	addl	%r12d, %esi
	xorl	%edx, %edx
	movl	$VLDU, %edi
	call	vx
	incl	%r12d
	cmpl	$4, %r12d
	jb	5b
9:	addq	$64, %rbx
	decl	%r13d
	jne	.Log_phi
	/* a block */
	movq	jp(%rip), %rax
	movq	%rax, (%rsp)
	EM	0x48,0x8b,0x0c,0x25		/* mov rcx,[ovR]; mov eax,M; cmp rcx,rax; cmova rcx,rax; and rcx,-16 */
	leaq	ovR(%rip), %rax
	call	je4
	EM	0xb8
	movl	ovM(%rip), %eax
	call	je4
	EM	0x48,0x39,0xc1,0x48,0x0f,0x47,0xc8,0x48,0x83,0xe1,0xf0
	TOEND	4
	EM	0x48,0x89,0x0c,0x25
	leaq	ovm(%rip), %rax
	call	je4
	call	ovrooms
	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
1:	movl	8(%rbx), %ecx
	cmpl	$1, %ecx
	je	4f
	cmpl	$7, %ecx
	je	12f
	cmpl	$5, %ecx
	jae	4f
12:	movl	(%rbx), %eax
	xorl	%edi, %edi
	call	oload
	cmpl	$4, 8(%rbx)
	je	2f
	cmpl	$7, 8(%rbx)
	jne	13f
	movl	48(%rbx), %r14d
	VX	VMOVQX, $0, $0, $0		/* it begins below 2^59 */
	VX	VBCQ, %r14d, $0, $0
	EM	0x48,0xba
	movabsq	$1<<59, %rax
	call	je8
	EM	0x48,0x01,0xd0,0x48,0xc1,0xe8,60
	TOEND	5
	jmp	4f
13:
	EM	0x48,0xba			/* a sum begins below 2^62 */
	movabsq	$1<<62, %rax
	call	je8
	EM	0x48,0x01,0xd0
	TOEND	8
	xorl	%r12d, %r12d
11:	movl	48(%rbx), %r14d
	addl	%r12d, %r14d
	VX	VXOR, %r14d, %r14d, %r14d
	incl	%r12d
	cmpl	ovna(%rip), %r12d
	jb	11b
	jmp	4f
2:	xorl	%r12d, %r12d			/* the biggest is what it was */
	EM	0xc4,0xe1,0xf9,0x6e,0xc0	/* vmovq xmm0,rax */
21:	movl	48(%rbx), %r14d
	addl	%r12d, %r14d
	VX	VBCQ, %r14d, $0, $0
	incl	%r12d
	cmpl	ovna(%rip), %r12d
	jb	21b
4:	addq	$64, %rbx
	decl	%r13d
	jne	1b
	cmpl	$0, ovhas(%rip)
	je	5f
	movl	ovtop(%rip), %r14d
	VX	VXOR, %r14d, %r14d, %r14d
	incl	%r14d
	VX	VXOR, %r14d, %r14d, %r14d
5:	movslq	ovix(%rip), %rax
	testl	%eax, %eax
	js	51f
	leaq	ovP(%rip), %rcx
	movl	(%rcx,%rax), %eax
	movl	$RDX, %edi
	call	oload
	EM	0x48,0x8b,0x0c,0x25		/* mov rcx,[ovm]; add rcx,rdx */
	leaq	ovm(%rip), %rax
	call	je4
	cmpl	$1, ovst(%rip)
	je	53f
	EM	0x48,0x69,0xc9			/* imul rcx,rcx,s */
	movl	ovst(%rip), %eax
	call	je4
53:	EM	0x48,0x01,0xd1,0x48,0x8d,0x04,0xd5,0,0,0,0	/* lea rax,[rdx*8] */
	jmp	52f
51:	EM	0x48,0x8b,0x0c,0x25
	leaq	ovm(%rip), %rax
	call	je4
	EM	0x31,0xd2,0x31,0xc0
52:	leaq	ovQ(%rip), %rbx			/* where they write is told from the index 0 */
	movl	ovqn(%rip), %r13d
53:	decl	%r13d
	js	55f
	cmpl	$0, 20(%rbx)
	jne	54f
	cmpl	$1, ovst(%rip)			/* or it goes on by itself */
	jne	54f
	ENC	0x2b|W, 16(%rbx), $0
54:	addq	$32, %rbx
	jmp	53b
55:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
	leaq	ovfb(%rip), %r12
56:	cmpl	$6, 8(%rbx)
	jne	57f
	movl	48(%rbx), %edi
	movq	%r12, %rcx
	call	onum
	ENC	0x2b|W, 48(%rbx), $0
	addq	$8*OVFM, %r12
57:	addq	$64, %rbx
	decl	%r13d
	jne	56b
6:	movq	jp(%rip), %rcx			/* the loop begins at 32 */
	negl	%ecx
	andl	$31, %ecx
61:	testl	%ecx, %ecx
	je	63f
	movl	$8, %eax
	cmpl	%eax, %ecx
	cmovbl	%ecx, %eax
	subl	%eax, %ecx
	leaq	onops(%rip), %rsi
	movq	(%rsi,%rax,8), %rdx
	movq	jp(%rip), %r11
	movq	%rdx, (%r11)
	addq	%rax, jp(%rip)
	jmp	61b
63:	movq	jp(%rip), %rax
	movq	%rax, 8(%rsp)
	xorl	%r12d, %r12d
	movl	ovpass(%rip), %eax
	movl	%eax, ovhow(%rip)
7:	movl	%r12d, ovu(%rip)
	call	ovbody
	incl	%r12d
	cmpl	$4, %r12d
	jb	7b
	movl	$0, ovhow(%rip)
	cmpl	$1, ovst(%rip)
	je	73f
	leaq	ovQ(%rip), %rbx
	movl	ovqn(%rip), %r13d
71:	decl	%r13d
	js	73f
	cmpl	$0, 20(%rbx)
	jne	72f
	xorl	%edi, %edi
	movl	16(%rbx), %edx
	movl	$128, %ecx
	call	oimmop
72:	addq	$32, %rbx
	jmp	71b
73:	EM	0x48,0x81,0xc2			/* add rdx,16 s; cmp rdx,rcx; jb */
	movl	ovst(%rip), %eax
	shll	$4, %eax
	call	je4
	EM	0x48,0x39,0xca,0x0f,0x82
	movq	8(%rsp), %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	cmpl	$0, ovhas(%rip)
	je	8f
	movl	ovtop(%rip), %r14d		/* was some number too big? */
	leal	1(%r14), %r12d
	VX	VOR, %r14d, %r14d, %r12d
	movl	ovk(%rip), %ecx
	addl	ovsg(%rip), %ecx
	movq	$-1, %rax
	shlq	%cl, %rax
	call	ovkon
	VX	VTEST, %r14d, $0, %eax
	TOEND	5
8:	xorl	%r12d, %r12d			/* so many more has each list */
	leaq	ovQ(%rip), %rbx
81:	cmpl	ovqn(%rip), %r12d
	jge	84f
	movl	$0x8b, %edi
	leaq	ovm(%rip), %rcx
	call	ovmem
	movl	12(%rbx), %eax
	movl	RG(%rbp,%rax), %r15d
	cmpl	$0, 20(%rbx)
	jne	82f
	cmpl	$16, %r15d
	jb	811f
	movl	(%rbx), %eax
	movl	A(%rbp,%rax), %eax
	movl	$RCX, %edi
	call	oload
	EM	0x01,0x41,32			/* add [rcx+32],eax */
	jmp	83f
811:	ENC	0x01|W, $0, %r15d
	jmp	83f
82:	movl	(%rbx), %eax
	movl	A(%rbp,%rax), %eax
	movl	$RCX, %edi
	call	oload
	xorl	%edi, %edi
	movl	16(%rbx), %esi
	call	omov
	EM	0x48,0x2b,0x41,24,0x48,0xc1,0xf8,3	/* sub rax,[rcx+24]; sar rax,3 */
	cmpl	$16, %r15d
	jb	821f
	EM	0x89,0x41,32			/* mov [rcx+32],eax */
	jmp	83f
821:	movl	%r15d, %edi
	xorl	%esi, %esi
	call	omov
83:	addq	$32, %rbx
	incl	%r12d
	jmp	81b
84:	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
	leaq	ovfb(%rip), %r12
85:	cmpl	$6, 8(%rbx)
	jne	86f
	movl	$VSDLD, %r14d			/* the sum of what was kept, one after another */
	call	ovfplace
	EM	0xb8
	movl	%r12d, %eax
	call	je4
	leaq	nat_fblock(%rip), %rdi
	call	jcallq
	movl	$VSDST, %r14d
	call	ovfplace
	addq	$8*OVFM, %r12
86:	addq	$64, %rbx
	decl	%r13d
	jne	85b
	leaq	ovP(%rip), %rbx
	movl	ovpn(%rip), %r13d
.Log_got:
	movl	8(%rbx), %ecx
	movl	(%rbx), %eax
	movl	RG(%rbp,%rax), %r15d
	cmpl	$1, %ecx
	jne	1f
	EM	0x48,0x69,0x04,0x25		/* imul rax,[ovm],s */
	leaq	ovm(%rip), %rax
	call	je4
	movl	24(%rbx), %eax
	call	je4
	ENC	0x01|W, $0, %r15d
	jmp	9f
1:	cmpl	$6, %ecx
	je	9f
	cmpl	$7, %ecx
	jne	11f
	VX	VMOVQR, 48(%rbx), $0, $0
	jmp	8f
11:	cmpl	$5, %ecx
	jne	2f
	movl	48(%rbx), %r14d			/* the last one of the last four */
	addl	$3, %r14d
	VX	VEXT, %r14d, $0, $0
	movl	$1, %ecx
	call	ovb1
	VX	VUNPH, $0, $0, $0
	EM	0xc4,0xe1,0xf9,0x7e,0xc0	/* vmovq rax,xmm0 */
	jmp	8f
2:	movl	$VADDQ, %r14d
	cmpl	$4, %ecx
	jne	3f
	movl	52(%rbx), %r14d
3:	movl	ovna(%rip), %r12d
	movl	48(%rbx), %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	movl	$VLDU-VF3+V66, %edi		/* vmovdqa ymm0 */
	call	vx
4:	decl	%r12d
	je	5f
	movl	48(%rbx), %ecx
	addl	%r12d, %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	movl	%r14d, %edi
	call	vx
	jmp	4b
5:	VX	VEXT, $0, $0, $1
	movl	$1, %ecx
	call	ovb1
	movl	%r14d, %edi
	xorl	$VL, %edi
	movl	$1, %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	vx
	VX	VUNPH, $1, $0, $0
	movl	%r14d, %edi
	xorl	$VL, %edi
	movl	$1, %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	vx
	EM	0xc4,0xe1,0xf9,0x7e,0xc0
	cmpl	$4, 8(%rbx)
	je	8f
	cmpl	$0, 20(%rbx)			/* those that were not so: all of them less those that were */
	je	6f
	EM	0x48,0x03,0x04,0x25
	leaq	ovm(%rip), %rax
	call	je4
6:	cmpl	$0, 16(%rbx)
	je	61f
	EM	0x48,0x69,0x0c,0x25		/* imul rcx,[ovm],c; add rax,rcx */
	leaq	ovm(%rip), %rax
	call	je4
	movl	16(%rbx), %eax
	call	je4
	EM	0x48,0x01,0xc8
61:	ENC	0x01|W, $0, %r15d
	jmp	9f
8:	movl	%r15d, %edi
	xorl	%esi, %esi
	call	omov
9:	addq	$64, %rbx
	decl	%r13d
	jne	.Log_got
	movl	$0x8b, %edi
	leaq	ovm(%rip), %rcx
	call	ovmem
	movl	$0x29, %edi			/* sub [ovR],rax */
	leaq	ovR(%rip), %rcx
	call	ovmem
	EM	0xe9
	movq	(%rsp), %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	leaq	ovje(%rip), %rsi
	movl	ovjen(%rip), %edi
	call	ovhere
	EM	0xc5,0xf8,0x77			/* vzeroupper */
	movl	$VSDLD, %edi
	call	ovkeep
	leaq	ovjs(%rip), %rsi
	movl	ovjsn(%rip), %edi
	call	ovhere
	jmp	1f
.Log_bad:
	movl	$1, ovbad(%rip)
1:	OUT	40
/* the sum of the phi rbx, to xmm0 or back (r14d): it is with the registers of who has the loop, or in its frame */
ovfplace:
	movl	(%rbx), %eax
	movl	RG(%rbp,%rax), %ecx
	cmpl	$32, %ecx
	jae	1f
	leaq	ovS(%rip), %rdx
	leal	-128(%rdx,%rcx,8), %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	movl	%r14d, %edi
	jmp	vx
1:	movl	%ecx, %edx
	movzbl	%r14b, %edi
	orl	$OF|F2, %edi
	xorl	%esi, %esi
	jmp	oenc
/* have the lists room for a block? Where each one goes on */
ovrooms:
	IN	8
	leaq	oV(%rip), %rbp
	leaq	ovQ(%rip), %rbx
	xorl	%r12d, %r12d
1:	cmpl	ovqn(%rip), %r12d
	jge	9f
	movl	(%rbx), %eax
	movl	A(%rbp,%rax), %eax
	movl	$RCX, %edi
	call	oload
	call	ovlong
	EM	0x48,0x89,0x41,32,0x48,0x03,0x04,0x25	/* mov [rcx+32],rax; add rax,[ovm] */
	leaq	ovm(%rip), %rax
	call	je4
	EM	0x48,0x3b,0x41,8,0x7e,0		/* cmp rax,[rcx+8]; jle */
	movq	jp(%rip), %r13
	EM	0xba
	leal	(%r12,%r12), %eax
	cmpl	$0, 20(%rbx)
	jne	2f
	incl	%eax
2:	call	je4
	leaq	nat_vroom(%rip), %rdi
	call	jcallq
	EM	0x48,0x3b,0x41,8
	TOEND	15
	movq	jp(%rip), %rax
	subq	%r13, %rax
	movb	%al, -1(%r13)
	movl	16(%rbx), %esi			/* p: mov p,[rcx+24]; rax 8 times what it has; add */
	movl	$RCX, %ecx
	movl	$-1, %edx
	movl	$24, %r8d
	movl	$0x8b|W, %edi
	call	omem
	call	ovlong
	EM	0x48,0xc1,0xe0,3
	ENC	0x03|W, 16(%rbx), $0
	addq	$32, %rbx
	incl	%r12d
	jmp	1b
9:	OUT	8
/* how many the list rbx (of ovQ) has, to rax; its variable is at rcx. When no register has it, only the variable knows (O_PUSH) */
ovlong:	movl	12(%rbx), %eax
	xorl	%edi, %edi
	cmpl	$16, RG(%rbp,%rax)
	jb	oload
	EM	0x48,0x63,0x41,32		/* movslq rax,[rcx+32] */
	ret
	.macro	KEEPALL n=0
	pushq	%rax
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	pushq	%r8
	pushq	%r9
	pushq	%r10
	pushq	%r11
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$512, %rsp
	andq	$-32, %rsp
	.irp	r, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
	vmovdqu	%ymm\r, 32*\r(%rsp)
	.endr
	vzeroupper
	.endm
	.macro	BACKALL
	.irp	r, 0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
	vmovdqu	32*\r(%rsp), %ymm\r
	.endr
	movq	%rbp, %rsp
	popq	%rbp
	popq	%r11
	popq	%r10
	popq	%r9
	popq	%r8
	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rcx
	popq	%rax
	.endm
/* the variable at rcx, a list of numbers, needs room for rax of them. edx: 2 which one of the lists that the loop makes, 1 it gets one each round.
 * All registers are kept. As many as it seems that there will be: then it is not copied again and again */
nat_vroom:
	KEEPALL
	.irp	i, 3, 5, 6, 7, 8, 9, 10, 11, 14, 15	/* the collector looks at the stack */
	pushq	ovG+8*\i(%rip)
	.endr
	movq	%rcx, %rdi
	movq	%rax, %rsi
	movslq	32(%rdi), %r8
	movq	ovR(%rip), %r9			/* rounds left */
	leaq	(%r8,%r9), %r10			/* it will not have more than these */
	testl	$1, %edx
	jne	2f
	shrl	$1, %edx
	leaq	ovL0(%rip), %rax
	movq	%r8, %rcx
	subq	(%rax,%rdx,8), %rcx		/* what it got up to now, and in how many rounds */
	movq	ovR0(%rip), %r11
	subq	%r9, %r11
	jle	1f
	leaq	(%rcx,%rcx,8), %rax
	mulq	%r9
	shlq	$3, %r11
	cmpq	%r11, %rdx
	jae	1f
	divq	%r11
	addq	%r8, %rax
	jmp	3f
1:	leaq	(%r8,%r8), %rax
3:	cmpq	%r10, %rax
	cmovgq	%r10, %rax
	jmp	4f
2:	movq	%r10, %rax
4:	addq	$32, %rax
	cmpq	%rsi, %rax
	cmovgq	%rax, %rsi
	call	nat_wants
	addq	$80, %rsp
	BACKALL
	ret
/* what is at rax, ovm of them, added one after another to xmm0. All other registers are kept */
nat_fblock:
	KEEPALL
	vmovsd	(%rsp), %xmm0
	pushq	%rax
	pushq	%rax
	movq	%rax, %rdi
	subq	$160, %rsp			/* where nat_fsum wants it: 168 from its own */
	vmovsd	%xmm0, 160(%rsp)
	xorl	%esi, %esi
	xorl	%edx, %edx
	movq	ovm(%rip), %rcx
	incq	%rcx
	xorl	%r8d, %r8d
	call	nat_fsum
	vmovsd	160(%rsp), %xmm0
	movq	168(%rsp), %rdi
	addq	$176, %rsp
	movq	ovm(%rip), %rcx
1:	cmpq	%rcx, %rdx
	jge	2f
	addsd	(%rdi,%rdx,8), %xmm0
	incq	%rdx
	jmp	1b
2:	vmovsd	%xmm0, (%rsp)
	BACKALL
	ret
/* rax four times in ymm0 */
ovfour:	EM	0xc4,0xe1,0xf9,0x6e,0xc0,0xc4,0xe2,0x7d,0x59,0xc0
	ret
nat_cpuq:
	pushq	%rcx
	pushq	%rdx
	cmpl	$0, avx2(%rip)
	jne	1f
	call	nat_cpu
1:	popq	%rdx
	popq	%rcx
	ret

/* the loop of the label rbx: its rounds four at a time, before it */
ovect:
	IN	8
	cmpl	$0, avx2(%rip)
	jne	1f
	call	nat_cpuq
1:	movl	on(%rip), %eax
	movl	%eax, (%rsp)
	cmpl	$1, avx2(%rip)
	je	2f
	cmpl	$0, opt_both(%rip)
	je	9f
2:	movl	on(%rip), %eax
	movl	%eax, (%rsp)
	leaq	oV(%rip), %rax
	movq	%rbx, %rdi
	subq	%rax, %rdi
	call	ovform
	testl	%eax, %eax
	je	9f
	xorl	%r12d, %r12d
3:	movl	%r12d, %edi
	cmpl	$2, %r12d
	jb	31f
	incl	%edi				/* some below 0, and bigger */
31:	call	ovbest
	testl	%eax, %eax
	je	9f
	movq	jp(%rip), %r13
	movl	$4, ovna(%rip)
4:	movq	%r13, jp(%rip)			/* once to know what it needs, and once more */
	movl	$0, ovcn(%rip)
	movl	$0, ovvn(%rip)
	movl	$0, ovbn(%rip)
	movl	$0, ovhn(%rip)
	movl	$0, ovpk(%rip)
	movl	$1, ovpass(%rip)
	leaq	64(%r13), %rax
	andq	$-32, %rax
	movq	%rax, ovpool(%rip)
	call	ovgen
	cmpl	$0, ovbad(%rip)
	je	5f
	movq	%r13, jp(%rip)
	shrl	$1, ovna(%rip)
	jne	4b
	jmp	9f
5:	movq	%r13, jp(%rip)			/* the constants, and a jump over them */
	EM	0xe9
	movslq	ovcn(%rip), %rcx
	shlq	$5, %rcx
	addq	ovpool(%rip), %rcx
	movq	%rcx, %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	movq	ovpool(%rip), %rdi
	leaq	ovC(%rip), %rsi
	movl	ovcn(%rip), %ecx
6:	decl	%ecx
	js	7f
	movq	(%rsi), %rax
	movl	$4, %edx
61:	movq	%rax, (%rdi)
	addq	8(%rsi), %rax
	addq	$8, %rdi
	decl	%edx
	jne	61b
	addq	$16, %rsi
	jmp	6b
7:	movq	%rdi, jp(%rip)
	call	ovheat
	movl	$2, ovpass(%rip)
	call	ovgen
	cmpl	$0, ovhas(%rip)			/* nothing was supposed? */
	jne	8f
	cmpl	$0, ovvn(%rip)
	je	9f
8:	incl	%r12d
	movl	$2, %eax
	addl	ovmm(%rip), %eax
	cmpl	%eax, %r12d
	jb	3b
9:	movl	(%rsp), %eax
	movl	%eax, on(%rip)
	OUT	8

/* ---- looking for something ------------------------------------------------------------------------------------------------------------
 *
 * (1) A loop over the letters of a text, or over a list, that does nothing but go on until it finds a certain one: `?str_slice(s,i,i+1)==","{..}`.
 * Where it begins, each time, there is a question: where is the next one? 64 letters or 16 numbers are asked at once, and which of them are so is kept
 * in a place of the frame (oskm), a bit each; only for those the rounds are done.
 * (2) A loop that only looks for where to stop: `@i<n and get(xs,i)!=k{i=i+1}`. 16 numbers or 64 letters at once, after some one by one, before it.
 */
	.set	SKE, 48
	.bss
	.balign	8
sk_e:	.skip	8*SKE				/* what each phi is on the way where nothing happens: phi, value. -1 is the index and 1 more */
sk_n:	.skip	4
sk_lab:	.skip	4
sk_ix:	.skip	4				/* the index */
sk_ld:	.skip	4				/* what is looked at */
sk_br:	.skip	4				/* the question */
sk_to:	.skip	4				/* where it goes when it is so */
sk_end:	.skip	4				/* the end */
sk_bd:	.skip	4				/* and how many there are, when that is asked too; 0 */
sk_cn:	.skip	4
sk_c:	.skip	12*4				/* (2): what is looked at, against what, how it has to be to go on */
sk_lst:	.skip	4				/* the last step of the loop */
	.text
/* what the value eax is there > eax */
osk_is:	pushq	%rcx
	pushq	%rdx
	movl	sk_n(%rip), %ecx
	leaq	sk_e(%rip), %rdx
1:	decl	%ecx
	js	2f
	cmpl	(%rdx,%rcx,8), %eax
	jne	1b
	movl	4(%rdx,%rcx,8), %eax
2:	popq	%rdx
	popq	%rcx
	ret
/* the value eax is edx from here on. CF: there is no room */
osk_let: pushq	%rcx
	pushq	%rsi
	movslq	sk_n(%rip), %rcx
	cmpl	$SKE, %ecx
	jae	1f
	leaq	sk_e(%rip), %rsi
	movl	%eax, (%rsi,%rcx,8)
	movl	%edx, 4(%rsi,%rcx,8)
	incl	sk_n(%rip)
	popq	%rsi
	popq	%rcx
	clc
	ret
1:	popq	%rsi
	popq	%rcx
	stc
	ret
/* what the jump edi takes with it. CF: no room */
osk_go:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	oV(%rip), %rbx
	movl	MV(%rbx,%rdi), %r12d
	leaq	oM(%rip), %r13
1:	testl	%r12d, %r12d
	je	2f
	movl	4(%r13,%r12), %eax
	call	osk_is
	movl	%eax, %edx
	movl	(%r13,%r12), %eax
	call	osk_let
	jc	3f
	movl	8(%r13,%r12), %r12d
	jmp	1b
2:	clc
3:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* ZF: does the jump edi begin the next round with everything as it was, but for the index and 1 more? */
osk_same:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	leaq	oV(%rip), %rbx
	movl	MV(%rbx,%rdi), %r12d
	leaq	oM(%rip), %r13
1:	testl	%r12d, %r12d
	je	3f
	movl	4(%r13,%r12), %eax
	call	osk_is
	movl	(%r13,%r12), %ecx
	movl	$-1, %edx
	cmpl	sk_ix(%rip), %ecx
	cmovnel	%ecx, %edx
	cmpl	%edx, %eax
	jne	3f
	movl	8(%r13,%r12), %r12d
	jmp	1b
3:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* ZF: is the value eax from before the loop, or a constant? */
osk_inv: pushq	%rcx
	pushq	%rdx
	pushq	%rax
	leaq	oV(%rip), %rcx
	cmpb	$O_FCONST, (%rcx,%rax)
	jbe	1f
	movl	PS(%rcx,%rax), %eax
	movl	sk_lab(%rip), %edx
	cmpl	PS(%rcx,%rdx), %eax
	jae	2f
1:	cmpl	%eax, %eax
	jmp	3f
2:	testl	%esp, %esp			/* not */
3:	popq	%rax
	popq	%rdx
	popq	%rcx
	ret
/* is the loop of the label edi of the first kind? > eax */
osk1:
	IN	8
	leaq	oV(%rip), %rbp
	movl	%edi, sk_lab(%rip)
	movl	$0, sk_n(%rip)
	movl	$0, sk_bd(%rip)
	movl	%edi, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	je	1b
	cmpb	$O_BOUND, (%rbp,%rbx)
	jne	2f
	movl	B(%rbp,%rbx), %eax
	movl	%eax, sk_bd(%rip)
	call	osk_inv
	jne	.Lsk_no
	movl	A(%rbp,%rbx), %r12d
	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_ELEM, (%rbp,%rbx)
	jne	.Lsk_no
	cmpl	%r12d, B(%rbp,%rbx)
	jne	.Lsk_no
2:	movl	%ebx, sk_ld(%rip)
	cmpb	$O_ELEM, (%rbp,%rbx)
	je	3f
	cmpb	$O_CODE, (%rbp,%rbx)
	jne	.Lsk_no
	cmpb	$2, CC(%rbp,%rbx)
	jne	.Lsk_no
	testb	$F_BE, FL(%rbp,%rbx)
	je	.Lsk_no
3:	cmpb	$0, TY(%rbp,%rbx)
	jne	.Lsk_no
	movl	A(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsk_no
	movl	B(%rbp,%rbx), %r12d
	movl	%r12d, sk_ix(%rip)
	cmpb	$O_PHI, (%rbp,%r12)
	jne	.Lsk_no
	movl	PS(%rbp,%r12), %eax		/* of this loop */
	movl	sk_lab(%rip), %ecx
	cmpl	PS(%rbp,%rcx), %eax
	jbe	.Lsk_no
	movl	%ebx, %r13d
	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_BR, (%rbp,%rbx)
	jne	.Lsk_no
	testb	$F_FLO, FL(%rbp,%rbx)
	jne	.Lsk_no
	movl	%ebx, sk_br(%rip)
	cmpl	%r13d, A(%rbp,%rbx)
	jne	.Lsk_no
	movl	PS(%rbp,%rbx), %eax		/* nobody else asks which one it is */
	cmpl	%eax, EN(%rbp,%r13)
	ja	.Lsk_no
	movl	B(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsk_no
	cmpb	$O_CODE, (%rbp,%r13)
	jne	31f
	cmpb	$O_CONST, (%rbp,%rax)
	jne	.Lsk_no
	cmpq	$127, IM(%rbp,%rax)
	ja	.Lsk_no
31:	movl	%ebx, %r14d			/* r14 the jump of when it is so, r15 the other one */
	movl	NX(%rbp,%rbx), %r15d
	cmpb	$O_JMP, (%rbp,%r15)
	jne	.Lsk_no
	movzbl	CC(%rbp,%rbx), %ecx
	cmpl	$4, %ecx
	je	4f
	cmpl	$5, %ecx
	jne	.Lsk_no
	xchgl	%r14d, %r15d
4:	cmpl	$0, MV(%rbp,%r14)
	jne	.Lsk_no
	movl	IM(%rbp,%r14), %eax
	movl	%eax, sk_to(%rip)
	cmpl	sk_lab(%rip), %eax
	je	.Lsk_no
	movl	$20, %r12d
5:	movl	%r15d, %edi			/* the way where nothing happens */
	movl	IM(%rbp,%r15), %ebx
	cmpl	sk_lab(%rip), %ebx
	je	.Lsk_no
	call	osk_go
	jc	.Lsk_no
	cmpb	$0, CC(%rbp,%rbx)
	jne	.Lsk_no
6:	movl	NX(%rbp,%rbx), %ebx
	decl	%r12d
	js	.Lsk_no
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PHI, %ecx
	je	6b
	movl	%ebx, %r15d
	cmpl	$O_JMP, %ecx
	je	5b
	cmpl	$O_ADD, %ecx
	jne	7f
	call	osk_next
	jne	.Lsk_no
	jmp	6b
7:	cmpl	$O_BR, %ecx
	jne	.Lsk_no
	call	osk_back
	jne	.Lsk_no
	movl	$1, %eax
	jmp	9f
.Lsk_no:
	xorl	%eax, %eax
9:	OUT	8
/* ZF: is the step rbx the index and 1 more? It is that from here on */
osk_next:
	testb	$F_TRAP, FL(%rbp,%rbx)
	jne	1f
	movl	B(%rbp,%rbx), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	1f
	cmpq	$1, IM(%rbp,%rax)
	jne	1f
	movl	A(%rbp,%rbx), %eax
	call	osk_is
	cmpl	sk_ix(%rip), %eax
	jne	1f
	movl	%ebx, %eax
	movl	$-1, %edx
	call	osk_let
	jc	2f
	cmpl	%eax, %eax
1:	ret
2:	testl	%esp, %esp
	ret
/* ZF: does the jump rbx begin again while the index and 1 more is below something? */
osk_back:
	testb	$F_FLO, FL(%rbp,%rbx)
	jne	1f
	movl	sk_lab(%rip), %eax
	cmpl	%eax, IM(%rbp,%rbx)
	jne	1f
	cmpb	$12, CC(%rbp,%rbx)
	jne	1f
	movl	A(%rbp,%rbx), %eax
	call	osk_is
	cmpl	$-1, %eax
	jne	1f
	movl	B(%rbp,%rbx), %eax
	movl	%eax, sk_end(%rip)
	call	osk_inv
	jne	1f
	movl	%ebx, %edi
	call	osk_same
1:	ret

/* before registers are given: two places of the frame for each loop of the first kind. Its label says which (IM) */
oskips:
	IN	8
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_LABEL, (%rbp,%rbx)
	jne	1b
	cmpb	$1, CC(%rbp,%rbx)
	jne	1b
	movq	$0, IM(%rbp,%rbx)
	movl	%ebx, %edi
	call	osk1
	testl	%eax, %eax
	je	1b
	movl	sk_ix(%rip), %eax
	cmpl	$16, RG(%rbp,%rax)
	jae	1b
	movl	onsp(%rip), %eax
	addl	$2, onsp(%rip)
	leal	64(,%rax,8), %eax
	movq	%rax, IM(%rbp,%rbx)
	jmp	1b
9:	OUT	8

/* op (edi, for omem) of the register esi and the number edx + r8d of what the step ecx looks at. Its place is in a register, or it goes by rax */
osk_mem:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	leaq	oV(%rip), %rbx
	movl	%edi, %r12d
	movl	%esi, %r13d
	movl	%edx, %r14d
	movl	%r8d, %r15d
	pushq	%rcx
	movl	A(%rbx,%rcx), %eax
	call	owhere
	movl	%eax, %ecx
	cmpl	$16, %eax
	jb	1f
	movl	%eax, %esi
	xorl	%edi, %edi
	call	omov
	xorl	%ecx, %ecx
1:	popq	%rax
	addq	%rax, %rbx
	movl	%r15d, %r8d
	cmpb	$O_ELEM, (%rbx)
	jne	2f
	shll	$3, %r8d
2:	movl	%r14d, %edx
	movl	%r13d, %esi
	movl	%r12d, %edi
	call	omem
	cmpb	$O_ELEM, (%rbx)
	jne	3f
	movq	jp(%rip), %r11			/* by 8: where is its byte? */
	movl	%r15d, %eax
	shll	$3, %eax
	movsbl	%al, %ecx
	cmpl	%ecx, %eax
	movl	$-2, %ecx
	je	21f
	movl	$-5, %ecx
21:	movslq	%ecx, %rcx
	orb	$0xc0, (%r11,%rcx)
3:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* cmp of what the step ecx looks at, at edx, with the value eax: a constant of 32 bits, or in a register (or by rcx) */
osk_cmp:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%ecx, %ebx
	movl	%eax, %r12d
	movl	%edx, %r13d
	leaq	oV(%rip), %rcx
	cmpb	$O_CODE, (%rcx,%rbx)
	jne	1f
	movl	$0x80, %edi			/* cmpb $c,[..] */
	movl	$7, %esi
	movl	%ebx, %ecx
	xorl	%r8d, %r8d
	call	osk_mem
	leaq	oV(%rip), %rcx
	movl	IM(%rcx,%r12), %ecx
	call	ovb1
	jmp	9f
1:	movl	%r12d, %eax
	call	owhere
	movl	%eax, %esi
	cmpl	$16, %eax
	jb	2f
	movl	$RCX, %edi
	call	omov
	movl	$RCX, %esi
2:	movl	$0x39|W, %edi			/* cmp [..],r */
	movl	%ebx, %ecx
	movl	%r13d, %edx
	xorl	%r8d, %r8d
	call	osk_mem
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* a constant 32 bytes long, of the value eax (rcx what the step looks at), in the code, that jumps over it > eax where. A value that is no constant: 0 */
osk_pool:
	pushq	%rbx
	pushq	%r12
	leaq	oV(%rip), %rdx
	cmpb	$O_CONST, (%rdx,%rax)
	movq	IM(%rdx,%rax), %rbx
	movzbl	(%rdx,%rcx), %r12d
	movl	$0, %eax
	jne	9f
	EM	0xe9,0,0,0,0
	movq	jp(%rip), %rcx
	movq	%rcx, %rdx
	addq	$31, %rcx
	andq	$-32, %rcx
	leaq	32(%rcx), %rax
	movq	%rax, jp(%rip)
	subq	%rdx, %rax
	movl	%eax, -4(%rdx)
	cmpl	$O_ELEM, %r12d
	je	1f
	movabsq	$0x0101010101010101, %rdx
	movzbl	%bl, %ebx
	imulq	%rdx, %rbx
1:	movq	%rbx, (%rcx)
	movq	%rbx, 8(%rcx)
	movq	%rbx, 16(%rcx)
	movq	%rbx, 24(%rcx)
	movl	%ecx, %eax
9:	popq	%r12
	popq	%rbx
	ret
/* which of 64 letters, or of 16 numbers, from number rdx on, are the one at the address edi (0: in ymm1), esi 4 = 12 < 15 >: > in rax, a bit each.
 * ecx what is looked at. rcx is lost */
osk_mask:
	IN	24
	leaq	oV(%rip), %rbp
	movl	%edi, %r12d
	movl	%esi, %r13d
	movl	%ecx, %r14d
	xorl	%ebx, %ebx
1:	cmpb	$O_CODE, (%rbp,%r14)
	jne	3f
	movl	$0x6f|OF|0xf3000000, %edi	/* movdqu xmm0,[..]; pcmpeqb xmm0,[c]; pmovmskb */
	xorl	%esi, %esi
	movl	$RDX, %edx
	movl	%ebx, %r8d
	shll	$4, %r8d
	movl	%r14d, %ecx
	movl	$1, osk_rax(%rip)
	call	osk_memx
	EM	0x66,0x0f,0x74,0x04,0x25
	movl	%r12d, %eax
	call	je4
	testl	%ebx, %ebx
	jne	2f
	EM	0x66,0x0f,0xd7,0xc0
	jmp	6f
2:	EM	0x66,0x0f,0xd7,0xc8
	movl	%ebx, %ecx
	shll	$4, %ecx
	jmp	5f
3:	cmpl	$12, %r13d			/* c > x: c goes first */
	je	31f
	movl	$VLDU, %edi
	call	8f
	testl	%r12d, %r12d
	je	32f
	movl	$VEQQ, %edi
	cmpl	$15, %r13d
	jne	301f
	movl	$VGTQ, %edi
301:	movl	%r12d, %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	vx
	jmp	4f
32:	movl	$1, %r12d			/* (the register 1) */
	movl	$VEQQ, %edi
	cmpl	$15, %r13d
	jne	321f
	movl	$VGTQ, %edi
321:	movl	$1, %ecx
	xorl	%edx, %edx
	xorl	%esi, %esi
	call	vx
	xorl	%r12d, %r12d
	jmp	4f
31:	movl	$VLDU, %edi
	call	8f
	testl	%r12d, %r12d
	jne	33f
	VX	VGTQ, $0, $1, $0
	jmp	4f
33:	VX	(0x6f|V66|V0F|VL), $1, $0, %r12d	/* (its place is a multiple of 32) */
	VX	VGTQ, $0, $1, $0
4:	testl	%ebx, %ebx
	jne	41f
	VX	VMSK, $0, $0, $0
	jmp	6f
41:	VX	VMSK, $1, $0, $0
	leal	(,%rbx,4), %ecx
5:	pushq	%rcx				/* shl rcx,n; or rax,rcx */
	pushq	%rcx
	EM	0x48,0xc1,0xe1
	popq	%rcx
	call	ovb1
	popq	%rcx
	EM	0x48,0x09,0xc8
6:	incl	%ebx
	cmpl	$4, %ebx
	jb	1b
	cmpb	$O_CODE, (%rbp,%r14)
	je	7f
	cmpl	$0, osk_keep(%rip)		/* whoever wants to keep ymm1 says it when it is over */
	jne	7f
	EM	0xc5,0xf8,0x77
7:	OUT	24
8:	pushq	%rdi				/* the next four to ymm0: by its register, or rcx */
	movl	A(%rbp,%r14), %eax
	call	owhere
	movl	%eax, %ecx
	cmpl	$16, %eax
	jb	81f
	movl	%eax, %esi
	movl	$RCX, %edi
	call	omov
	movl	$RCX, %ecx
81:	popq	%rdi
	xorl	%esi, %esi
	movl	%ebx, %r8d
	shll	$5, %r8d
	jmp	vxlist
/* as osk_mem, but by rcx when the text has no register: rax has something */
osk_memx:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	pushq	%r8
	leaq	oV(%rip), %rax
	movl	A(%rax,%rcx), %eax
	call	owhere
	movl	%eax, %ecx
	cmpl	$16, %eax
	jb	1f
	movl	%eax, %esi
	movl	$RCX, %edi
	call	omov
	movl	$RCX, %ecx
1:	popq	%r8
	popq	%rdx
	popq	%rsi
	popq	%rdi
	jmp	omem
	.bss
osk_rax: .skip	4
osk_keep: .skip	4				/* 1: what is looked for is in ymm1, and it stays there */
	.text
/* cmp rax, the value ecx */
osk_cmpa:
	pushq	%rcx
	pushq	%rcx
	movl	%ecx, %eax
	call	oimm
	jnc	1f
	movl	$7, %edi
	xorl	%edx, %edx
	call	oimmop
	jmp	2f
1:	movl	(%rsp), %eax
	call	oread
	ENC	0x3b|W, $0, %eax
2:	popq	%rcx
	popq	%rcx
	ret

/* the loop of the label rbx, that has two places: before it (edi 0), nothing is known; and where it begins (1) */
oskip:
	IN	56
	leaq	oV(%rip), %rbp
	movq	%rbx, %r12
	subq	%rbp, %r12
	movl	IM(%rbp,%r12), %r13d
	testl	%r13d, %r13d
	je	.Lsk_out
	testl	%edi, %edi
	jne	2f
	movl	$2, %r14d
1:	ENC	0xc7|W, $0, %r13d
	movl	$0, %eax
	cmpl	$1, %r14d
	jne	11f
	movl	$-1<<31, %eax
11:	call	je4
	addl	$8, %r13d
	decl	%r14d
	jne	1b
	jmp	.Lsk_out
2:	movl	%r12d, %edi
	call	osk1
	testl	%eax, %eax
	je	.Lsk_out
	movl	sk_ix(%rip), %ebx
	movl	RG(%rbp,%rbx), %ebx		/* the register of the index */
	cmpl	$16, %ebx
	jae	.Lsk_out
	movl	sk_ld(%rip), %r14d
	movl	sk_br(%rip), %eax
	movl	B(%rbp,%rax), %eax
	movl	%r14d, %ecx
	call	osk_pool
	movl	%eax, (%rsp)
	.irp	i, 8, 12, 16, 20, 24
	call	jnewl
	movl	%eax, \i(%rsp)
	.endr
	/* 8 got one  12 the next ones  16 one by one  20 the loop as it is  24 again */
	ENC	0x8b|W, $RAX, %r13d		/* those that are waiting? */
	EM	0x48,0x85,0xc0
	movl	8(%rsp), %esi
	movl	$5, %eax
	call	jjump
	leal	8(%r13), %r15d
	ENC	0x8b|W, $RAX, %r15d		/* up to there there was no other */
	ENC	0x3b|W, %ebx, $RAX
	ENC	0x4c|W|OF, %ebx, $RAX		/* cmovl i,rax */
	cmpb	$O_ELEM, (%rbp,%r14)
	jne	3f
	EM	0x83,0x3c,0x25			/* cmpl $1,avx2 */
	leaq	avx2(%rip), %rax
	call	je4
	EM	1
	movl	16(%rsp), %esi
	movl	$5, %eax
	call	jjump
3:	movl	12(%rsp), %edi
	call	jhere
	movl	$64, %r8d
	cmpb	$O_ELEM, (%rbp,%r14)
	jne	31f
	movl	$16, %r8d
31:	movl	%r8d, 28(%rsp)
	movl	$0x8d|W, %edi			/* lea rax,[i+64]; as many more, and one? */
	xorl	%esi, %esi
	movl	%ebx, %ecx
	movl	$-1, %edx
	call	omem
	movl	sk_end(%rip), %ecx
	call	osk_cmpa
	movl	16(%rsp), %esi
	movl	$13, %eax
	call	jjump
	movl	sk_bd(%rip), %ecx
	testl	%ecx, %ecx
	je	32f
	call	osk_cmpa
	movl	16(%rsp), %esi
	movl	$13, %eax
	call	jjump
32:	ENC	0x8b|W, $RDX, %ebx
	cmpl	$0, (%rsp)			/* c is no constant: to ymm1 */
	jne	33f
	movl	sk_br(%rip), %eax
	movl	B(%rbp,%rax), %eax
	xorl	%edi, %edi
	call	oload
	EM	0xc4,0xe1,0xf9,0x6e,0xc8,0xc4,0xe2,0x7d,0x59,0xc9
33:	movl	(%rsp), %edi
	movl	$4, %esi
	movl	%r14d, %ecx
	movl	$0, osk_keep(%rip)
	call	osk_mask
	EM	0x48,0x85,0xc0
	movl	24(%rsp), %esi
	movl	$5, %eax
	call	jjump
	xorl	%edi, %edi			/* none: all of those are done */
	movl	%ebx, %edx
	movl	28(%rsp), %ecx
	call	oimmop
	movl	12(%rsp), %esi
	movl	$-1, %eax
	call	jjump
	movl	24(%rsp), %edi			/* they go from i on: rcx, and the next ones from there */
	call	jhere
	movl	$0x8d|W, %edi
	movl	$RCX, %esi
	movl	%ebx, %ecx
	movl	$-1, %edx
	movl	28(%rsp), %r8d
	call	omem
	ENC	0x89|W, $RCX, %r15d
	movl	8(%rsp), %edi
	call	jhere
	EM	0x48,0x0f,0xbc,0xc8,0x48,0x8d,0x50,0xff,0x48,0x21,0xd0	/* bsf rcx,rax; lea rdx,[rax-1]; and rax,rdx */
	ENC	0x89|W, $RAX, %r13d
	ENC	0x03|W, $RCX, %r15d
	movl	$0x8d|W, %edi
	movl	%ebx, %esi
	movl	$RCX, %ecx
	movl	$-1, %edx
	movl	28(%rsp), %r8d
	negl	%r8d
	call	omem
	movl	sk_to(%rip), %edi
	call	olab
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	/* few are left: one after another, but the last one */
	movl	16(%rsp), %edi
	call	jhere
	movl	$0x8d|W, %edi
	xorl	%esi, %esi
	movl	%ebx, %ecx
	movl	$-1, %edx
	movl	$1, %r8d
	call	omem
	movl	sk_end(%rip), %ecx
	call	osk_cmpa
	movl	20(%rsp), %esi
	movl	$13, %eax
	call	jjump
	movl	sk_bd(%rip), %ecx
	testl	%ecx, %ecx
	je	4f
	call	osk_cmpa
	movl	20(%rsp), %esi
	movl	$13, %eax
	call	jjump
4:	movl	sk_br(%rip), %eax
	movl	B(%rbp,%rax), %eax
	movl	%r14d, %ecx
	movl	%ebx, %edx
	call	osk_cmp
	movl	sk_to(%rip), %edi
	call	olab
	movl	%eax, %esi
	movl	$4, %eax
	call	jjump
	xorl	%edi, %edi
	movl	%ebx, %edx
	movl	$1, %ecx
	call	oimmop
	movl	16(%rsp), %esi
	movl	$-1, %eax
	call	jjump
	movl	20(%rsp), %edi
	call	jhere
.Lsk_out:
	OUT	56

/* is the loop of the label edi, whose last step is esi, of the second kind? > eax */
osk2:
	IN	8
	leaq	oV(%rip), %rbp
	movl	%edi, sk_lab(%rip)
	movl	%esi, sk_lst(%rip)
	movl	$0, sk_n(%rip)
	movl	$0, sk_bd(%rip)
	movl	$0, sk_cn(%rip)
	movl	$0, sk_end(%rip)
	movl	%edi, %ebx
	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	.Lsr_no
	movl	%ebx, sk_ix(%rip)
	movl	$30, %r12d
	xorl	%r13d, %r13d			/* what was looked at: 0 nothing, or the index then (2 it, 1 it and 1 more) */
	jmp	2f
1:	cmpb	$0, CC(%rbp,%rbx)		/* a label in it */
	jne	.Lsr_no
2:	movl	NX(%rbp,%rbx), %ebx
	decl	%r12d
	js	.Lsr_no
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_ADD, %ecx
	jne	3f
	call	osk_next
	jne	.Lsr_no
	jmp	2b
3:	cmpl	$O_BOUND, %ecx
	jne	4f
	movl	A(%rbp,%rbx), %eax
	call	osk_at
	jne	.Lsr_no
	movl	B(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsr_no
	cmpl	$0, sk_bd(%rip)
	je	31f
	cmpl	%eax, sk_bd(%rip)
	jne	.Lsr_no
31:	movl	%eax, sk_bd(%rip)
	jmp	2b
4:	cmpl	$O_ELEM, %ecx
	je	5f
	cmpl	$O_CODE, %ecx
	jne	6f
	cmpb	$2, CC(%rbp,%rbx)
	jne	.Lsr_no
	testb	$F_BE, FL(%rbp,%rbx)
	je	.Lsr_no
5:	cmpb	$0, TY(%rbp,%rbx)
	jne	.Lsr_no
	movl	A(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsr_no
	movl	B(%rbp,%rbx), %eax
	call	osk_at
	jne	.Lsr_no
	movl	EN(%rbp,%rbx), %eax		/* nobody asks for it when it ends */
	movl	sk_lst(%rip), %ecx
	cmpl	PS(%rbp,%rcx), %eax
	jae	.Lsr_no
	jmp	2b
6:	cmpl	$O_JMP, %ecx
	jne	7f
	movl	%ebx, %r14d
	movl	IM(%rbp,%rbx), %eax
	jmp	.Lsr_go
7:	cmpl	$O_BR, %ecx
	jne	.Lsr_no
	testb	$F_FLO, FL(%rbp,%rbx)
	jne	.Lsr_no
	movl	%ebx, %r14d			/* r14 the jump that stays; r15 the condition */
	movzbl	CC(%rbp,%rbx), %r15d
	movl	IM(%rbp,%rbx), %eax
	call	osk_ins
	jnc	71f
	movl	NX(%rbp,%rbx), %ecx		/* both cannot */
	cmpb	$O_JMP, (%rbp,%rcx)
	jne	.Lsr_no
	movl	IM(%rbp,%rcx), %eax
	call	osk_ins
	jc	.Lsr_no
	jmp	72f
71:	movl	NX(%rbp,%rbx), %r14d
	cmpb	$O_JMP, (%rbp,%r14)
	jne	.Lsr_no
	movl	IM(%rbp,%r14), %eax
	call	osk_ins
	jnc	.Lsr_no
	xorl	$1, %r15d
	cmpl	$12, %r15d			/* (12 13, 14 15) */
72:	movl	A(%rbp,%rbx), %eax
	call	osk_is
	cmpl	$-1, %eax
	je	73f
	cmpl	sk_ix(%rip), %eax
	je	73f
	movslq	sk_cn(%rip), %rcx		/* what is looked at, against something from before */
	cmpl	$4, %ecx
	jae	.Lsr_no
	cmpb	$O_ELEM, (%rbp,%rax)
	je	711f
	cmpb	$O_CODE, (%rbp,%rax)
	jne	.Lsr_no
	cmpl	$5, %r15d
	ja	.Lsr_no
	movl	B(%rbp,%rbx), %edx
	cmpb	$O_CONST, (%rbp,%rdx)
	jne	.Lsr_no
	cmpq	$127, IM(%rbp,%rdx)
	ja	.Lsr_no
711:	testl	%ecx, %ecx			/* all of the same thing */
	je	712f
	movl	sk_c(%rip), %edx
	movzbl	(%rbp,%rdx), %esi
	cmpb	%sil, (%rbp,%rax)
	jne	.Lsr_no
	movl	A(%rbp,%rdx), %esi
	cmpl	%esi, A(%rbp,%rax)
	jne	.Lsr_no
712:	leaq	(%rcx,%rcx,2), %rcx
	leaq	sk_c(%rip), %rdx
	leaq	(%rdx,%rcx,4), %rdx
	movl	%eax, (%rdx)
	movl	B(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsr_no
	movl	%eax, 4(%rdx)
	movl	%r15d, 8(%rdx)
	incl	sk_cn(%rip)
	jmp	74f
73:	cmpl	$-1, %eax			/* the index (and 1 more) below the end */
	jne	.Lsr_no
	cmpl	$12, %r15d
	jne	.Lsr_no
	movl	B(%rbp,%rbx), %eax
	call	osk_inv
	jne	.Lsr_no
	cmpl	$0, sk_end(%rip)
	jne	.Lsr_no
	movl	%eax, sk_end(%rip)
74:	movl	IM(%rbp,%r14), %eax
.Lsr_go:
	movl	%r14d, %edi
	cmpl	sk_lab(%rip), %eax
	je	8f
	call	osk_go
	jc	.Lsr_no
	movl	IM(%rbp,%r14), %ebx
	jmp	1b
8:	call	osk_same			/* the next round. Something was looked at, and it ends some day? */
	jne	.Lsr_no
	cmpl	$0, sk_cn(%rip)
	je	.Lsr_no
	movl	sk_end(%rip), %eax
	orl	sk_bd(%rip), %eax
	je	.Lsr_no
	movl	%r13d, %eax
	jmp	9f
.Lsr_no:
	xorl	%eax, %eax
9:	OUT	8
/* eax is the index (2) or it and 1 more (1), always the same one. ZF; r13d */
osk_at:	call	osk_is
	movl	$1, %ecx
	cmpl	$-1, %eax
	je	1f
	cmpl	sk_ix(%rip), %eax
	jne	2f
	movl	$2, %ecx
1:	testl	%r13d, %r13d
	cmovel	%ecx, %r13d
	cmpl	%ecx, %r13d
2:	ret
/* CF: does the label eax belong to the loop? */
osk_ins: pushq	%rdx
	pushq	%rcx
	movl	PS(%rbp,%rax), %edx
	movl	sk_lab(%rip), %ecx
	cmpl	PS(%rbp,%rcx), %edx
	jb	1f
	movl	sk_lst(%rip), %ecx
	cmpl	PS(%rbp,%rcx), %edx
	popq	%rcx
	popq	%rdx
	ret
1:	popq	%rcx
	popq	%rdx
	clc
	ret

/* before the loop of the label rbx: when it only looks for where to end, up to near there */
osearch:
	IN	72				/* 0 the constants  16.. places  32 the register of the index  36 what goes on after it  48 the way out of the many  52 that of the few */
	movl	$0, osk_keep(%rip)
	leaq	oV(%rip), %rbp
	movq	%rbx, %rdi
	subq	%rbp, %rdi
	leaq	oLs(%rip), %rcx
	movl	olsn(%rip), %eax
1:	decl	%eax
	js	9f
	cmpl	%edi, (%rcx)
	je	2f
	addq	$16, %rcx
	jmp	1b
2:	movl	4(%rcx), %esi
	call	osk2
	testl	%eax, %eax
	je	9f
	andl	$1, %eax
	movl	%eax, 36(%rsp)
	xorl	%r12d, %r12d
	xorl	%r15d, %r15d			/* at most one that is no constant */
	movl	sk_c(%rip), %r14d
3:	cmpl	sk_cn(%rip), %r12d
	jge	4f
	leaq	(%r12,%r12,2), %rax
	leaq	sk_c(%rip), %rcx
	movl	4(%rcx,%rax,4), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	je	31f
	incl	%r15d
	movl	%eax, 40(%rsp)
31:	incl	%r12d
	jmp	3b
4:	cmpl	$1, %r15d
	ja	9f
	xorl	%r12d, %r12d
5:	leaq	(%r12,%r12,2), %rax
	leaq	sk_c(%rip), %rcx
	movl	4(%rcx,%rax,4), %eax
	movl	%r14d, %ecx
	call	osk_pool
	movl	%eax, (%rsp,%r12,4)
	incl	%r12d
	cmpl	sk_cn(%rip), %r12d
	jb	5b
	.irp	i, 16, 20, 24, 28
	call	jnewl
	movl	%eax, \i(%rsp)
	.endr
	/* 16 out  20 one by one  24 many  28 found, a bit in rax */
	movl	sk_ix(%rip), %eax
	movl	$RDX, %edi
	call	oload
	cmpl	$0, 36(%rsp)
	je	51f
	xorl	%edi, %edi
	movl	$RDX, %edx
	movl	$1, %ecx
	call	oimmop
51:	movl	$80, %r8d			/* enough? */
	cmpb	$O_CODE, (%rbp,%r14)
	je	52f
	movl	$24, %r8d
52:	call	7f
	movl	$0x8d|W, %edi			/* eight, one after another: it is often near */
	xorl	%esi, %esi
	movl	$RDX, %ecx
	movl	$-1, %edx
	movl	$8, %r8d
	call	omem
	EM	0x48,0x89,0x04,0x25		/* mov [skz],rax */
	leaq	sk_z(%rip), %rax
	call	je4
	movl	20(%rsp), %edi
	call	jhere
	xorl	%r12d, %r12d
53:	leaq	(%r12,%r12,2), %rax
	leaq	sk_c(%rip), %rcx
	leaq	(%rcx,%rax,4), %r13
	movl	4(%r13), %eax
	movl	%r14d, %ecx
	movl	$RDX, %edx
	call	osk_cmp
	movl	8(%r13), %eax
	xorl	$1, %eax
	movl	16(%rsp), %esi
	call	jjump
	incl	%r12d
	cmpl	sk_cn(%rip), %r12d
	jb	53b
	EM	0x48,0xff,0xc2,0x48,0x3b,0x14,0x25	/* inc rdx; cmp rdx,[skz] */
	leaq	sk_z(%rip), %rax
	call	je4
	movl	20(%rsp), %esi
	movl	$12, %eax
	call	jjump
	cmpb	$O_ELEM, (%rbp,%r14)
	jne	54f
	EM	0x83,0x3c,0x25
	leaq	avx2(%rip), %rax
	call	je4
	EM	1
	movl	16(%rsp), %esi
	movl	$5, %eax
	call	jjump
54:	testl	%r15d, %r15d
	je	55f
	movl	40(%rsp), %eax
	xorl	%edi, %edi
	call	oload
	EM	0xc4,0xe1,0xf9,0x6e,0xc8,0xc4,0xe2,0x7d,0x59,0xc9
	movl	$VSTU, %edi			/* osk_mask leaves nothing in ymm1 */
	leaq	sk_y(%rip), %rcx
	xorl	%edx, %edx
	movl	$1, %esi
	call	vx
55:	cmpb	$O_ELEM, (%rbp,%r14)		/* one question of numbers: what is looked for stays in ymm1 all the time */
	jne	552f
	cmpl	$1, sk_cn(%rip)
	jne	552f
	movl	$1, osk_keep(%rip)
	testl	%r15d, %r15d
	jne	551f
	movl	(%rsp), %ecx
	VX	(0x6f|V66|V0F|VL), $1, $0, %ecx
551:	movl	16(%rsp), %eax
	movl	%eax, 52(%rsp)
	call	jnewl
	movl	%eax, 16(%rsp)
	call	onop32
552:	movl	24(%rsp), %edi
	call	jhere
	movl	$64, %r8d
	cmpb	$O_CODE, (%rbp,%r14)
	je	56f
	movl	$16, %r8d
56:	movl	%r8d, 44(%rsp)
	call	7f
	xorl	%r12d, %r12d
57:	leaq	(%r12,%r12,2), %rax
	leaq	sk_c(%rip), %rcx
	leaq	(%rcx,%rax,4), %r13
	movl	8(%r13), %eax
	movl	$4, %esi
	cmpl	$5, %eax
	jbe	58f
	movl	$12, %esi
	cmpl	$13, %eax
	jbe	58f
	movl	$15, %esi
58:	xorl	%edi, %edi
	cmpl	$0, osk_keep(%rip)
	jne	59f
	movl	(%rsp,%r12,4), %edi
	testl	%edi, %edi
	jne	59f
	leaq	sk_y(%rip), %rdi
59:	movl	%r14d, %ecx
	call	osk_mask
	movl	8(%r13), %eax			/* the bits are of those that are so: does it end with them? */
	cmpl	$5, %eax
	je	61f
	cmpl	$13, %eax
	je	61f
	cmpl	$14, %eax
	je	61f
	cmpb	$O_CODE, (%rbp,%r14)
	jne	60f
	EM	0x48,0xf7,0xd0			/* not rax */
	jmp	61f
60:	EM	0x35,0xff,0xff,0,0
61:	EM	0x48,0x85,0xc0
	movl	28(%rsp), %esi
	movl	$5, %eax
	call	jjump
	incl	%r12d
	cmpl	sk_cn(%rip), %r12d
	jb	57b
	xorl	%edi, %edi
	movl	$RDX, %edx
	movl	44(%rsp), %ecx
	call	oimmop
	movl	24(%rsp), %esi
	movl	$-1, %eax
	call	jjump
	cmpl	$0, osk_keep(%rip)
	je	611f
	movl	16(%rsp), %edi
	call	jhere
	EM	0xc5,0xf8,0x77			/* vzeroupper */
	movl	52(%rsp), %esi
	movl	%esi, 16(%rsp)
	movl	$-1, %eax
	call	jjump
611:	movl	28(%rsp), %edi			/* here, with some of them: the loop does the last rounds. With more than one question another may end it before */
	call	jhere
	cmpl	$0, osk_keep(%rip)
	je	612f
	EM	0xc5,0xf8,0x77
	movl	$0, osk_keep(%rip)
612:	cmpl	$1, sk_cn(%rip)
	jne	62f
	EM	0x48,0x0f,0xbc,0xc0,0x48,0x01,0xc2	/* bsf rax,rax; add rdx,rax */
62:	movl	16(%rsp), %edi
	call	jhere
	cmpl	$0, 36(%rsp)
	je	63f
	movl	$5, %edi
	movl	$RDX, %edx
	movl	$1, %ecx
	call	oimmop
63:	movl	sk_ix(%rip), %eax
	movl	RG(%rbp,%rax), %edi
	movl	$RDX, %esi
	call	omov
9:	OUT	72
/* are there r8d and one more from rdx on? Otherwise out */
7:	movl	$0x8d|W, %edi
	xorl	%esi, %esi
	movl	$RDX, %ecx
	movl	$-1, %edx
	call	omem
	movl	sk_end(%rip), %ecx
	testl	%ecx, %ecx
	je	71f
	call	osk_cmpa
	movl	16+8(%rsp), %esi
	movl	$13, %eax
	call	jjump
71:	movl	sk_bd(%rip), %ecx
	testl	%ecx, %ecx
	je	72f
	call	osk_cmpa
	movl	16+8(%rsp), %esi
	movl	$13, %eax
	jmp	jjump
72:	ret
	.bss
	.balign	32
sk_y:	.skip	32				/* four times what is looked for, when it is no constant */
sk_z:	.skip	8
	.text

/* ---- loops of Floats where each round waits for the one before ---------------------------------------------------------------------------
 *
 * A loop that only works out Floats from those of the round before, and counts. Before it, its rounds are done eight in a row: what each one gives has
 * another register in the next one, nothing is moved, and all that counts is told at the end. The last rounds are of the loop, as it is.
 *
 * And x + a*k, with a small k, is guessed: in one step (FMA) it is there four cycles sooner, and it is almost always the same number. Beside it both
 * steps are done, and compared, bit by bit; nobody waits for that. When it is another one, what follows is done again with the good one. When that comes
 * to happen too often (more than once in three times eight rounds) the loop goes on as it is.
 */
	.set	OKN, 12				/* steps at most */
	.set	OKF, 6				/* Floats that go from round to round, and things that count */
	.bss
	.balign	4
ok_f:	.skip	12*OKF				/* phi, what it gets, the register that it has in this round */
ok_c:	.skip	12*OKF				/* phi, what it gets, how much more each time */
ok_s:	.skip	4*OKN				/* the steps */
ok_g:	.skip	4*OKN				/* of each one: 0 as it is  1 it is guessed  2 a product that only who is guessed needs */
ok_i:	.skip	8*8				/* from before: what, its register */
ok_v:	.skip	8*OKN				/* what there is in this round: which step, its register */
ok_st:	.skip	24*8*OKN			/* the good ones: 0 where from  8 where it goes back  16 registers: of the guess, of the good one, of the other guess, of both */
ok_fn:	.skip	4
ok_cn:	.skip	4
ok_sn:	.skip	4
ok_in:	.skip	4
ok_vn:	.skip	4
ok_stn:	.skip	4
ok_gn:	.skip	4
ok_ix:	.skip	4				/* the index */
ok_br:	.skip	4
ok_lab:	.skip	4
ok_go:	.skip	4				/* 1 with guesses */
ok_pn:	.skip	4				/* pairs of numbers, at ok_p in the code */
	.balign	8
ok_p:	.skip	8
ok_jp:	.skip	8
	.text
	.set	VADDSD, 0x58|VF2|V0F
	.set	VMULSD, 0x59|VF2|V0F
	.set	VSUBSD, 0x5c|VF2|V0F
	.set	VDIVSD, 0x5e|VF2|V0F
	.set	VFM213, 0xa9|V66|V38|VW
	.set	VFM231, 0xb9|V66|V38|VW
	.set	VADDPD1, 0x58|V66|V0F
	.set	VMULPD1, 0x59|V66|V0F
	.set	VMOVA1, 0x28|V66|V0F
	.set	VUNPL, 0x14|V66|V0F
	.set	VUNPHD, 0x15|V66|V0F
	.set	VXORPD1, 0x57|V66|V0F
	.set	VTEST1, 0x17|V66|V38

/* is the loop of the label edi one of those? > eax */
okernq:
	IN	8
	leaq	oV(%rip), %rbp
	xorl	%eax, %eax
	movl	%eax, ok_fn(%rip)
	movl	%eax, ok_cn(%rip)
	movl	%eax, ok_sn(%rip)
	movl	%eax, ok_in(%rip)
	movl	%eax, ok_gn(%rip)
	movl	%edi, ok_lab(%rip)
	movl	%edi, %r12d
	movl	%edi, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lkq_no
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PHI, %ecx
	jne	2f
	testb	$F_LIVE, FL(%rbp,%rbx)
	je	.Lkq_no
	cmpb	$0, TY(%rbp,%rbx)
	jne	11f
	movslq	ok_cn(%rip), %rax
	cmpl	$OKF, %eax
	jae	.Lkq_no
	incl	ok_cn(%rip)
	leaq	ok_c(%rip), %rdx
	jmp	12f
11:	movslq	ok_fn(%rip), %rax
	cmpl	$OKF, %eax
	jae	.Lkq_no
	incl	ok_fn(%rip)
	leaq	ok_f(%rip), %rdx
12:	leaq	(%rax,%rax,2), %rax
	movl	%ebx, (%rdx,%rax,4)
	jmp	1b
2:	cmpl	$O_BR, %ecx
	je	3f
	cmpl	$O_JMP, %ecx			/* jumps and labels are not marked as needed, and they are not nothing */
	jne	20f
	movl	%ebx, %edi
	call	oplainj
	jne	.Lkq_no
	movl	%eax, %ebx
	jmp	1b
20:	cmpl	$O_LABEL, %ecx
	je	.Lkq_no
	testb	$F_LIVE, FL(%rbp,%rbx)
	je	1b
	cmpl	$O_FADD, %ecx
	jb	3f
	cmpl	$O_FDIV, %ecx
	jbe	21f
	cmpl	$O_FMA, %ecx
	jne	3f
21:	movslq	ok_sn(%rip), %rax
	cmpl	$OKN, %eax
	jae	.Lkq_no
	leaq	ok_s(%rip), %rdx
	movl	%ebx, (%rdx,%rax,4)
	leaq	ok_g(%rip), %rdx
	movl	$0, (%rdx,%rax,4)
	incl	ok_sn(%rip)
	jmp	1b
3:	cmpl	$O_ADD, %ecx			/* what counts */
	je	1b
	cmpl	$O_BR, %ecx
	jne	.Lkq_no
	cmpl	%r12d, IM(%rbp,%rbx)
	jne	.Lkq_no
	cmpb	$12, CC(%rbp,%rbx)
	jne	.Lkq_no
	testb	$F_FLO, FL(%rbp,%rbx)
	jne	.Lkq_no
	movl	%ebx, ok_br(%rip)
	cmpl	$0, ok_fn(%rip)
	je	.Lkq_no
	cmpl	$0, ok_sn(%rip)
	je	.Lkq_no
	movl	B(%rbp,%rbx), %eax		/* the end is from before */
	call	okout
	jne	.Lkq_no
	movl	$0, ok_ix(%rip)
	leaq	ok_c(%rip), %r13		/* each one gets itself and a number */
	movl	ok_cn(%rip), %r14d
	testl	%r14d, %r14d
	je	.Lkq_no
4:	movl	(%r13), %esi
	movl	%ebx, %edi
	call	ogets
	testl	%eax, %eax
	je	.Lkq_no
	movl	%eax, 4(%r13)
	cmpb	$O_ADD, (%rbp,%rax)
	jne	.Lkq_no
	movl	(%r13), %ecx
	cmpl	%ecx, A(%rbp,%rax)
	jne	.Lkq_no
	movl	B(%rbp,%rax), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	.Lkq_no
	movq	IM(%rbp,%rcx), %rcx
	leaq	-1(%rcx), %rdx
	cmpq	$1<<20, %rdx
	jae	.Lkq_no
	movl	%ecx, 8(%r13)
	cmpl	A(%rbp,%rbx), %eax
	jne	41f
	cmpl	$1, %ecx
	jne	.Lkq_no
	movl	(%r13), %eax
	movl	%eax, ok_ix(%rip)
41:	addq	$12, %r13
	decl	%r14d
	jne	4b
	cmpl	$0, ok_ix(%rip)
	je	.Lkq_no
	movl	%r12d, %r13d			/* no other sum is in it */
42:	movl	NX(%rbp,%r13), %r13d
	cmpl	%ebx, %r13d
	je	5f
	cmpb	$O_ADD, (%rbp,%r13)
	jne	42b
	leaq	ok_c+4(%rip), %rdx
	movl	ok_cn(%rip), %ecx
43:	cmpl	(%rdx), %r13d
	je	42b
	addq	$12, %rdx
	decl	%ecx
	jne	43b
	jmp	.Lkq_no
5:	leaq	ok_f(%rip), %r13		/* the Floats: what they get is of this round, or of the one before, or from before the loop */
	movl	ok_fn(%rip), %r14d
51:	movl	(%r13), %esi
	movl	%ebx, %edi
	call	ogets
	testl	%eax, %eax
	jne	52f
	movl	(%r13), %eax
52:	movl	%eax, 4(%r13)
	call	oktake
	jc	.Lkq_no
	addq	$12, %r13
	decl	%r14d
	jne	51b
	xorl	%r14d, %r14d			/* and what the steps ask for */
6:	cmpl	ok_sn(%rip), %r14d
	jge	7f
	leaq	ok_s(%rip), %rax
	movl	(%rax,%r14,4), %r13d
	incl	%r14d
	movl	A(%rbp,%r13), %eax
	call	oktake
	jc	.Lkq_no
	movl	B(%rbp,%r13), %eax
	call	oktake
	jc	.Lkq_no
	cmpb	$O_FMA, (%rbp,%r13)
	jne	6b
	movl	IM(%rbp,%r13), %eax
	call	oktake
	jc	.Lkq_no
	jmp	6b
7:	xorl	%r14d, %r14d			/* which ones are guessed */
71:	cmpl	ok_sn(%rip), %r14d
	jge	8f
	leaq	ok_s(%rip), %rax
	movl	(%rax,%r14,4), %r13d
	incl	%r14d
	movl	%r13d, %edi
	call	okguess
	testl	%eax, %eax
	je	71b
	leaq	ok_g-4(%rip), %rdx
	movl	$1, (%rdx,%r14,4)
	incl	ok_gn(%rip)
	leaq	ok_s(%rip), %rdx		/* its product is nobody's now */
	xorl	%ecx, %ecx
72:	cmpl	%eax, (%rdx,%rcx,4)
	je	73f
	incl	%ecx
	cmpl	ok_sn(%rip), %ecx
	jb	72b
	jmp	.Lkq_no
73:	leaq	ok_g(%rip), %rdx
	movl	$2, (%rdx,%rcx,4)
	jmp	71b
8:	movl	ok_fn(%rip), %eax		/* registers enough? What there is in a round, and four for a while */
	addl	ok_sn(%rip), %eax
	addl	ok_in(%rip), %eax
	addl	$4, %eax
	cmpl	$16, %eax
	ja	.Lkq_no
	movl	$1, %eax
	jmp	9f
.Lkq_no:
	xorl	%eax, %eax
9:	OUT	8
/* ZF: does the jump edi only go to what comes next, a label where no loop begins, and take nothing with it? > eax that label */
oplainj:
	leaq	oV(%rip), %rcx
	movl	NX(%rcx,%rdi), %eax
	cmpl	%eax, IM(%rcx,%rdi)
	jne	1f
	cmpl	$0, MV(%rcx,%rdi)
	jne	1f
	cmpb	$O_LABEL, (%rcx,%rax)
	jne	1f
	cmpb	$0, CC(%rcx,%rax)
1:	ret
/* ZF: is the value eax from before the loop? */
okout:	pushq	%rcx
	movl	ok_lab(%rip), %ecx
1:	cmpl	%ecx, %eax
	je	2f
	cmpl	ok_br(%rip), %ecx
	je	3f
	movl	NX(%rbp,%rcx), %ecx
	jmp	1b
2:	testl	%esp, %esp
3:	popq	%rcx
	ret
/* the Float eax is asked for: when it is from before the loop it needs a register. CF no */
oktake:
	call	okout
	jne	8f
	leaq	ok_i(%rip), %rdx
	movl	ok_in(%rip), %ecx
1:	decl	%ecx
	js	2f
	cmpl	%eax, (%rdx)
	je	8f
	addq	$8, %rdx
	jmp	1b
2:	cmpl	$8, ok_in(%rip)
	jae	9f
	cmpb	$0, TY(%rbp,%rax)
	je	9f
	movl	%eax, (%rdx)
	incl	ok_in(%rip)
8:	clc
	ret
9:	stc
	ret
/* is the step edi x + a*k, or x - a*k, with a small k, x and a of this loop, and nobody else asks for a*k? > eax the product, 0 no; r8d 1 less; ecx a, edx x, r9 k */
okguess:
	xorl	%r8d, %r8d
	movzbl	(%rbp,%rdi), %eax
	movl	A(%rbp,%rdi), %edx
	movl	B(%rbp,%rdi), %eax
	cmpb	$O_FADD, (%rbp,%rdi)
	je	1f
	cmpb	$O_FSUB, (%rbp,%rdi)
	jne	8f
	incl	%r8d
	jmp	2f
1:	cmpb	$O_FMUL, (%rbp,%rax)
	je	2f
	xchgl	%eax, %edx
2:	cmpb	$O_FMUL, (%rbp,%rax)
	jne	8f
	cmpl	%eax, %edx
	je	8f
	movl	PS(%rbp,%rdi), %ecx		/* only this one needs it */
	cmpl	%ecx, EN(%rbp,%rax)
	jne	8f
	leaq	ok_s(%rip), %r9
	movl	ok_sn(%rip), %ecx
21:	decl	%ecx
	js	23f
	movl	(%r9,%rcx,4), %esi
	cmpl	%edi, %esi
	je	21b
	cmpl	%eax, A(%rbp,%rsi)
	je	8f
	cmpl	%eax, B(%rbp,%rsi)
	je	8f
	cmpb	$O_FMA, (%rbp,%rsi)
	jne	21b
	cmpl	%eax, IM(%rbp,%rsi)
	jne	21b
	jmp	8f
23:	movl	A(%rbp,%rax), %ecx
	movl	B(%rbp,%rax), %esi
	cmpb	$O_FCONST, (%rbp,%rsi)
	je	3f
	xchgl	%ecx, %esi
	cmpb	$O_FCONST, (%rbp,%rsi)
	jne	8f
3:	movq	IM(%rbp,%rsi), %r9
	movq	%r9, %rsi			/* from 2^-30 to 1/16 */
	shrq	$52, %rsi
	andl	$2047, %esi
	subl	$993, %esi
	cmpl	$26, %esi
	jae	8f
	cmpb	$O_FCONST, (%rbp,%rcx)
	je	8f
	cmpb	$O_FCONST, (%rbp,%rdx)
	je	8f
	xchgl	%eax, %ecx			/* x and a are of the loop */
	call	okout
	xchgl	%eax, %ecx
	je	8f
	xchgl	%eax, %edx
	call	okout
	xchgl	%eax, %edx
	je	8f
	ret
8:	xorl	%eax, %eax
	ret

/* the register of the value eax in this round > eax, -1 it is not there yet */
okreg:	pushq	%rcx
	pushq	%rdx
	leaq	ok_v(%rip), %rdx
	movl	ok_vn(%rip), %ecx
1:	decl	%ecx
	js	2f
	cmpl	%eax, (%rdx,%rcx,8)
	jne	1b
	movl	4(%rdx,%rcx,8), %eax
	jmp	9f
2:	leaq	ok_i(%rip), %rdx
	movl	ok_in(%rip), %ecx
3:	decl	%ecx
	js	4f
	cmpl	%eax, (%rdx,%rcx,8)
	jne	3b
	movl	4(%rdx,%rcx,8), %eax
	jmp	9f
4:	leaq	ok_f(%rip), %rdx
	movl	ok_fn(%rip), %ecx
5:	decl	%ecx
	js	6f
	cmpl	%eax, (%rdx)
	je	7f
	addq	$12, %rdx
	jmp	5b
7:	movl	8(%rdx), %eax
	jmp	9f
6:	movl	$-1, %eax
9:	popq	%rdx
	popq	%rcx
	ret
/* ZF: does the step r14 end what the value eax is good for, so that its register can be written over? */
oklast:	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	pushq	%rdi
	cmpl	$0, ok_go(%rip)			/* (a guess asks for more than its step says) */
	jne	8f
	leaq	ok_i(%rip), %rdx		/* from before the loop: always needed */
	movl	ok_in(%rip), %ecx
1:	decl	%ecx
	js	2f
	cmpl	%eax, (%rdx,%rcx,8)
	jne	1b
	jmp	8f
2:	leaq	ok_s(%rip), %rdx		/* by a step after this one */
	movl	%r14d, %ecx
3:	incl	%ecx
	cmpl	ok_sn(%rip), %ecx
	jge	4f
	movl	(%rdx,%rcx,4), %esi
	cmpl	%eax, A(%rbp,%rsi)
	je	8f
	cmpl	%eax, B(%rbp,%rsi)
	je	8f
	cmpb	$O_FMA, (%rbp,%rsi)
	jne	3b
	cmpl	%eax, IM(%rbp,%rsi)
	jne	3b
	jmp	8f
4:	movl	%eax, %edi			/* by the round after this one; or it is in the register of another Float too */
	call	okreg
	leaq	ok_i(%rip), %rdx		/* (or it is one from before the loop, by another name) */
	movl	ok_in(%rip), %ecx
41:	decl	%ecx
	js	42f
	cmpl	%eax, 4(%rdx,%rcx,8)
	jne	41b
	jmp	8f
42:	leaq	ok_f(%rip), %rdx
	movl	ok_fn(%rip), %ecx
5:	cmpl	%edi, 4(%rdx)
	je	8f
	cmpl	%eax, 8(%rdx)
	jne	6f
	cmpl	%edi, (%rdx)
	jne	8f
6:	addq	$12, %rdx
	decl	%ecx
	jne	5b
	xorl	%ecx, %ecx
	jmp	9f
8:	orl	$1, %ecx
9:	popq	%rdi
	popq	%rsi
	popq	%rdx
	popq	%rcx
	ret
/* a new register for the step ebx > eax */
oknew:	call	ovget
/* the register eax is of the step ebx now */
okname:	pushq	%rcx
	pushq	%rdx
	movslq	ok_vn(%rip), %rcx
	leaq	ok_v(%rip), %rdx
	movl	%ebx, (%rdx,%rcx,8)
	movl	%eax, 4(%rdx,%rcx,8)
	incl	ok_vn(%rip)
	popq	%rdx
	popq	%rcx
	ret
/* the Float eax, as it is before the loop, to the register esi, or (edi VSDST) the other way round. Those of registers are in ovS */
okplace:
	leaq	oV(%rip), %rcx
	movl	RG(%rcx,%rax), %ecx
	cmpl	$32, %ecx
	jae	1f
	leaq	ovS(%rip), %rdx
	leal	-128(%rdx,%rcx,8), %ecx
	xorl	%edx, %edx
	jmp	vx
1:	movl	%ecx, %edx			/* of the frame, or a constant */
	addl	$16, %esi
	movzbl	%dil, %edi
	orl	$OF|F2, %edi
	jmp	oenc

/* the step rbx of this round, that is r14 in the list */
okstep:
	IN	72
	leaq	oV(%rip), %rbp
	leaq	ok_g(%rip), %rdx
	movl	(%rdx,%r14,4), %eax
	cmpl	$0, ok_go(%rip)
	cmovel	ok_go(%rip), %eax
	cmpl	$2, %eax
	je	.Lks_out
	cmpl	$1, %eax
	je	.Lks_guess
	movl	A(%rbp,%rbx), %eax
	call	okreg
	movl	%eax, %r12d
	movl	B(%rbp,%rbx), %eax
	call	okreg
	movl	%eax, %r13d
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_FMA, %ecx
	je	2f
	leaq	.Lks_ops-4*O_FADD(%rip), %rdx
	movl	(%rdx,%rcx,4), %r15d
	call	oknew
	movl	%eax, %esi
	movl	%r12d, %edx
	movl	%r13d, %ecx
	movl	%r15d, %edi
	call	vx
	jmp	.Lks_out
	.section .rodata
	.balign	4
.Lks_ops: .long	VADDSD, VSUBSD, VMULSD, VDIVSD
	.text
2:	movl	IM(%rbp,%rbx), %eax		/* d = b; d = a*d + c. What does not change is what is copied */
	call	okreg
	movl	%eax, %r15d
	movl	IM(%rbp,%rbx), %eax		/* nobody asks for c after this: c = a*b + c, that needs no copy */
	call	oklast
	jne	22f
	VX	VFM231, %r15d, %r12d, %r13d
	movl	%r15d, %eax
	jmp	24f
22:	movl	A(%rbp,%rbx), %eax		/* or for a, or b */
	call	oklast
	je	23f
	movl	B(%rbp,%rbx), %eax
	call	oklast
	jne	25f
	xchgl	%r12d, %r13d
23:	VX	VFM213, %r12d, %r13d, %r15d
	movl	%r12d, %eax
24:	call	okname
	jmp	.Lks_out
25:	movl	A(%rbp,%rbx), %eax
	cmpb	$O_FCONST, (%rbp,%rax)
	jne	21f
	xchgl	%r12d, %r13d
21:	call	oknew
	movl	%eax, (%rsp)
	VX	VMOVA1, (%rsp), $0, %r13d
	VX	VFM213, (%rsp), %r12d, %r15d
	jmp	.Lks_out
.Lks_guess:
	movl	%ebx, %eax			/* done, with the one before? */
	call	okreg
	testl	%eax, %eax
	jns	.Lks_out
	movl	%ebx, %edi			/* 0 a  4 x  8 its guess; 16 those of another one; 32 40 the numbers */
	movq	%rsp, %r12
	call	8f
	movl	$0, 28(%rsp)
	movq	32(%rsp), %rax
	movq	%rax, 40(%rsp)
	movl	%ebx, 48(%rsp)
	/* another one that can be asked for now too: both at once */
	movl	%r14d, %r13d
3:	incl	%r13d
	cmpl	ok_sn(%rip), %r13d
	jge	4f
	leaq	ok_g(%rip), %rdx
	cmpl	$1, (%rdx,%r13,4)
	jne	3b
	leaq	ok_s(%rip), %rdx
	movl	(%rdx,%r13,4), %ebx
	movl	%ebx, %eax
	call	okreg
	testl	%eax, %eax
	jns	3b
	movl	%ebx, %edi
	leaq	16(%rsp), %r12
	call	8f
	movl	(%r12), %eax
	orl	4(%r12), %eax
	js	3b
	movl	$1, 28(%rsp)
	jmp	41f
4:	movl	$-1, %ebx
41:	movq	ok_p(%rip), %r15			/* both numbers: they are there already? */
	movl	ok_pn(%rip), %ecx
	movq	32(%rsp), %rax
	movq	40(%rsp), %rdx
42:	decl	%ecx
	js	43f
	cmpq	%rax, (%r15)
	jne	421f
	cmpq	%rdx, 8(%r15)
	je	44f
421:	addq	$16, %r15
	jmp	42b
43:	movq	%rax, (%r15)
	movq	%rdx, 8(%r15)
	incl	ok_pn(%rip)
44:
	pushq	%rbx
	pushq	%rbx
	movl	48+16(%rsp), %ebx
	call	oknew
	popq	%rbx
	popq	%rbx
	movl	%eax, 8(%rsp)
	VX	VSDLD, 8(%rsp), $0, %r15d
	VX	VFM213, 8(%rsp), (%rsp), 4(%rsp)
	cmpl	$0, 28(%rsp)
	jne	5f
	call	ovget				/* one alone */
	movl	%eax, %r12d
	call	ovget
	movl	%eax, %r13d
	VX	VMULSD, %r12d, (%rsp), %r15d
	VX	VADDSD, %r12d, 4(%rsp), %r12d
	VX	VXORPD1, %r13d, 8(%rsp), %r12d
	movl	$-1, 24(%rsp)
	jmp	6f
5:	call	oknew
	movl	%eax, 24(%rsp)
	leal	8(%r15), %ecx
	VX	VSDLD, 24(%rsp), $0, %ecx
	VX	VFM213, 24(%rsp), 16(%rsp), 20(%rsp)
	call	ovget
	movl	%eax, %r12d			/* x y + (a b) (k l) */
	call	ovget
	movl	%eax, %r13d
	VX	VUNPL, %r12d, (%rsp), 16(%rsp)
	VX	VMULPD1, %r12d, %r12d, %r15d
	VX	VUNPL, %r13d, 4(%rsp), 20(%rsp)
	VX	VADDPD1, %r12d, %r13d, %r12d
	VX	VUNPL, %r13d, 8(%rsp), 24(%rsp)
	VX	VXORPD1, %r13d, %r13d, %r12d
6:	cmpl	$0, 28(%rsp)
	jne	60f
	movl	$7, %edi			/* one alone: what is above it is of nobody */
	movl	%r13d, %esi
	movl	%r13d, %edx
	movl	$8, %ecx
	call	vxsh
60:	VX	VTEST1, %r13d, $0, %r13d
61:	movslq	ok_stn(%rip), %rcx
	leaq	(%rcx,%rcx,2), %rcx
	leaq	ok_st(%rip), %rdx
	leaq	(%rdx,%rcx,8), %rdx
	incl	ok_stn(%rip)
	EM	0x0f,0x85,0,0,0,0		/* jne */
	movq	jp(%rip), %rax
	movq	%rax, (%rdx)
	movq	%rax, 8(%rdx)
	movb	8(%rsp), %al
	movb	%al, 16(%rdx)
	movb	%r12b, 17(%rdx)
	movb	24(%rsp), %al
	movb	%al, 18(%rdx)
	btsl	%r12d, ovfree(%rip)
	btsl	%r13d, ovfree(%rip)
.Lks_out:
	OUT	72
8:	call	okguess				/* what the guess edi is, to r12 */
	movl	%ecx, %eax
	call	okreg
	movl	%eax, (%r12)
	movl	%edx, %eax
	call	okreg
	movl	%eax, 4(%r12)
	movq	%r9, %rax
	testl	%r8d, %r8d
	je	81f
	btcq	$63, %rax
81:	leaq	8(%rsp), %rcx			/* (over where this goes back to) */
	cmpq	%rcx, %r12
	jne	82f
	movq	%rax, 32+8(%rsp)
	ret
82:	movq	%rax, 40+8(%rsp)
	ret

/* eight rounds, again and again, with (edi 1) guesses or without: rax how many times. Each Float begins and ends in its register. rcx is lost */
okrun:
	IN	40				/* 0 those registers  24 rounds  28 what was free  32 where it begins */
	leaq	oV(%rip), %rbp
	movl	%edi, ok_go(%rip)
	leaq	ok_f(%rip), %rsi
	leaq	(%rsp), %rdi
	movl	ok_fn(%rip), %ecx
32:	movl	8(%rsi), %eax
	movl	%eax, (%rdi)
	addq	$12, %rsi
	addq	$4, %rdi
	decl	%ecx
	jne	32b
	cmpl	$0, ok_go(%rip)
	je	33f
	EM	0xb9,64,0,0,0			/* mov ecx,64: how many times it may be wrong */
33:	movq	jp(%rip), %rcx
	negl	%ecx
	andl	$31, %ecx
	je	35f
34:	movl	$8, %eax			/* at 32 */
	cmpl	%eax, %ecx
	cmovbl	%ecx, %eax
	subl	%eax, %ecx
	leaq	onops(%rip), %rsi
	movq	(%rsi,%rax,8), %rdx
	movq	jp(%rip), %r11
	movq	%rdx, (%r11)
	addq	%rax, jp(%rip)
	testl	%ecx, %ecx
	jne	34b
35:	movq	jp(%rip), %rax
	movq	%rax, 32(%rsp)
	movl	$8, 24(%rsp)
.Lok_round:
	movl	$0, ok_vn(%rip)
	xorl	%r14d, %r14d
4:	cmpl	ok_sn(%rip), %r14d
	jge	5f
	leaq	ok_s(%rip), %rax
	movl	(%rax,%r14,4), %ebx
	call	okstep
	incl	%r14d
	jmp	4b
5:	leaq	ok_f(%rip), %r12		/* what each Float has now */
	movl	ok_fn(%rip), %r13d
	xorl	%r15d, %r15d
51:	movl	4(%r12), %eax
	call	okreg
	pushq	%rax
	pushq	%rax
	btsl	%eax, %r15d
	addq	$12, %r12
	decl	%r13d
	jne	51b
	movl	ok_fn(%rip), %r13d
52:	subq	$12, %r12
	popq	%rax
	popq	%rax
	movl	%eax, 8(%r12)
	decl	%r13d
	jne	52b
	leaq	ok_i(%rip), %rdx		/* and the other registers are free */
	movl	ok_in(%rip), %ecx
53:	decl	%ecx
	js	54f
	movl	4(%rdx,%rcx,8), %eax
	btsl	%eax, %r15d
	jmp	53b
54:	notl	%r15d
	andl	$0xffff, %r15d
	movl	%r15d, ovfree(%rip)
	decl	24(%rsp)
	jne	.Lok_round
	leaq	ok_f(%rip), %r12		/* each one where it was at the beginning: by others, that nobody is written over */
	movl	ok_fn(%rip), %r13d
	movl	ovfree(%rip), %eax
	movl	%eax, 28(%rsp)
	xorl	%r14d, %r14d
60:	movl	(%rsp,%r14,4), %eax
	btrl	%eax, ovfree(%rip)
	incl	%r14d
	cmpl	%r13d, %r14d
	jb	60b
	xorl	%r14d, %r14d
6:	movl	8(%r12), %eax
	cmpl	(%rsp,%r14,4), %eax
	je	61f
	movl	28(%rsp), %ecx			/* its place is free? */
	movl	(%rsp,%r14,4), %edx
	btl	%edx, %ecx
	jc	61f
	call	ovget				/* no: who is there goes elsewhere first */
	movl	%eax, %r15d
	leaq	ok_f(%rip), %rdx
	movl	ok_fn(%rip), %ecx
	movl	(%rsp,%r14,4), %eax
62:	cmpl	%eax, 8(%rdx)
	jne	63f
	movl	%r15d, 8(%rdx)
63:	addq	$12, %rdx
	decl	%ecx
	jne	62b
	movl	(%rsp,%r14,4), %eax
	VX	VMOVA1, %r15d, $0, %eax
61:	addq	$12, %r12
	incl	%r14d
	cmpl	%r13d, %r14d
	jb	6b
	leaq	ok_f(%rip), %r12
	xorl	%r14d, %r14d
64:	movl	8(%r12), %eax
	cmpl	(%rsp,%r14,4), %eax
	je	65f
	movl	(%rsp,%r14,4), %eax
	VX	VMOVA1, %eax, $0, 8(%r12)
65:	movl	(%rsp,%r14,4), %eax
	movl	%eax, 8(%r12)
	addq	$12, %r12
	incl	%r14d
	cmpl	%r13d, %r14d
	jb	64b
	xorl	%r15d, %r15d
	cmpl	$0, ok_go(%rip)
	je	7f
	EM	0x48,0xff,0xc8			/* dec rax, and it is told that it was; inc ecx; js: too often */
	EM	0xff,0xc1,0x0f,0x88,0,0,0,0
	movq	jp(%rip), %r15
	EM	0x48,0x85,0xc0
	jmp	71f
7:	EM	0x48,0xff,0xc8
71:	EM	0x0f,0x85
	movq	32(%rsp), %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	testq	%r15, %r15
	je	72f
	movq	jp(%rip), %rax
	subq	%r15, %rax
	movl	%eax, -4(%r15)
72:	OUT	40
/* what is done when a guess was wrong */
okgood:
	IN	24
	leaq	ok_st(%rip), %r12		/* the good ones, when a guess was wrong */
	movl	ok_stn(%rip), %r13d
9:	movq	(%r12), %rdx
	movq	jp(%rip), %rax
	subq	%rdx, %rax
	movl	%eax, -4(%rdx)
	movzbl	16(%r12), %eax
	movl	%eax, (%rsp)
	movzbl	17(%r12), %eax
	movl	%eax, 4(%rsp)
	movsbl	18(%r12), %eax
	movl	%eax, 8(%rsp)
	testl	%eax, %eax
	js	91f
	VX	VUNPHD, 8(%rsp), 4(%rsp), 4(%rsp)
91:	VX	VMOVA1, (%rsp), $0, 4(%rsp)
	EM	0x83,0xe9,3,0xe9		/* sub ecx,3; jmp */
	movq	8(%r12), %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	addq	$24, %r12
	decl	%r13d
	jne	9b
	OUT	24
/* rdi rsi the same rounds without guesses and with them, rdx how many times eight. Which one is sooner depends on the processor and on the numbers: when
 * there are many, both are tried, three times, and the rest is of that one. The registers of the Floats are of them; the others are kept, but rax rcx rdx */
nat_okrun:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %r12
	movq	%rsi, %r13
	movq	%rdx, %rbx
	cmpq	$4096, %rbx
	jb	4f
	movq	$-1, %r14
	movq	$-1, %r15
	movl	$3, %ebp
1:	call	9f
	movq	%rax, (%rsp)
	movl	$128, %eax
	call	*%r12
	call	9f
	subq	(%rsp), %rax
	cmpq	%r14, %rax
	cmovbq	%rax, %r14
	call	9f
	movq	%rax, (%rsp)
	movl	$128, %eax
	call	*%r13
	subq	$256, %rbx
	addq	%rax, %rbx
	testq	%rax, %rax
	jne	2f				/* it was wrong too often */
	call	9f
	subq	(%rsp), %rax
	cmpq	%r15, %rax
	cmovbq	%rax, %r15
2:	decl	%ebp
	jne	1b
	cmpq	%r14, %r15
	jae	4f
	movq	%rbx, %rax
	call	*%r13
	movq	%rax, %rbx
	testq	%rbx, %rbx
	je	5f
4:	movq	%rbx, %rax
	call	*%r12
5:	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
9:	rdtsc
	shlq	$32, %rdx
	orq	%rdx, %rax
	ret

/* the loop of the label rbx: before it, eight rounds at a time */
okern:
	IN	40
	leaq	oV(%rip), %rbp
	cmpl	$1, opt_fma(%rip)
	jne	.Lok_out
	movq	%rbx, %rdi
	subq	%rbp, %rdi
	call	okernq
	testl	%eax, %eax
	je	.Lok_out
	movl	$1, ofused(%rip)
	movl	$0, ovjsn(%rip)
	movl	$0, ovbn(%rip)
	movl	$0, ovbad(%rip)
	movl	$0, ok_stn(%rip)
	movq	jp(%rip), %rax
	movq	%rax, ok_jp(%rip)
	movl	ok_br(%rip), %ebx
	movl	B(%rbp,%rbx), %eax		/* how many times eight, less one round */
	xorl	%edi, %edi
	call	oload
	movl	ok_ix(%rip), %eax
	movl	$RCX, %edi
	call	oload
	EM	0x48,0x29,0xc8
	TOLOOP	0
	EM	0x48,0xff,0xc8,0x48,0xc1,0xf8,3,0x48,0x83,0xf8,2	/* dec rax; sar rax,3; cmp rax,2 */
	TOLOOP	12
	EM	0x48,0x89,0xc2			/* mov rdx,rax */
	leaq	ok_c(%rip), %r12		/* does all that counts fit? */
	movl	ok_cn(%rip), %r13d
1:	movl	(%r12), %eax
	cmpl	ok_ix(%rip), %eax
	je	11f
	EM	0x48,0x69,0xca			/* imul rcx,rdx,8s; jo; add rcx,it; jo */
	movl	8(%r12), %eax
	shll	$3, %eax
	call	je4
	TOLOOP	0
	movl	(%r12), %eax
	call	oread
	ENC	0x03|W, $RCX, %eax
	TOLOOP	0
11:	addq	$12, %r12
	decl	%r13d
	jne	1b
	movl	$VSDST, %edi
	call	ovkeep
	movl	$0xffff, ovfree(%rip)
	cmpl	$0, ok_gn(%rip)
	je	21f
	EM	0xe9				/* a place for their numbers */
	movq	jp(%rip), %rcx
	leaq	4+15(%rcx), %rdx
	andq	$-16, %rdx
	movq	%rdx, ok_p(%rip)
	movl	$0, ok_pn(%rip)
	leaq	16*OKN(%rdx), %rdx
	movq	%rdx, jp(%rip)
	subq	%rcx, %rdx
	subq	$4, %rdx
	movl	%edx, (%rcx)
21:
	leaq	ok_i(%rip), %r12
	movl	ok_in(%rip), %r13d
2:	decl	%r13d
	js	3f
	call	ovget
	movl	%eax, 4(%r12)
	movl	%eax, %esi
	movl	(%r12), %eax
	movl	$VSDLD, %edi
	call	okplace
	addq	$8, %r12
	jmp	2b
3:	leaq	ok_f(%rip), %r12
	movl	ok_fn(%rip), %r13d
31:	call	ovget
	movl	%eax, 8(%r12)
	movl	%eax, %esi
	movl	(%r12), %eax
	movl	$VSDLD, %edi
	call	okplace
	addq	$12, %r12
	decl	%r13d
	jne	31b
	cmpl	$0, ok_gn(%rip)
	jne	36f
	xorl	%edi, %edi
	call	okrun
	jmp	72f
36:	EM	0xe9,0,0,0,0			/* both ways, as functions: rax how many times eight > rax how many are left */
	movq	jp(%rip), %r12
	xorl	%edi, %edi
	call	okrun
	EM	0xc3
	movq	jp(%rip), %r13
	movl	$1, %edi
	call	okrun
	EM	0xc3
	call	okgood
	movq	jp(%rip), %rax
	subq	%r12, %rax
	movl	%eax, -4(%r12)
	EM	0x52,0x57,0x56,0x48,0x8d,0x3d	/* push rdx; push rdi; push rsi; lea rdi,[the first one] */
	movq	%r12, %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	EM	0x48,0x8d,0x35
	movq	%r13, %rax
	subq	jp(%rip), %rax
	subq	$4, %rax
	call	je4
	leaq	nat_okrun(%rip), %rdi
	call	jcallq
	EM	0x5e,0x5f,0x5a
72:	leaq	ok_f(%rip), %r12		/* what they are goes to where the loop has them */
	movl	ok_fn(%rip), %r13d
73:	movl	(%r12), %eax
	movl	8(%r12), %esi
	movl	$VSDST, %edi
	call	okplace
	addq	$12, %r12
	decl	%r13d
	jne	73b
	movl	$VSDLD, %edi
	call	ovkeep
	leaq	ok_c(%rip), %r12		/* rdx: so many times eight */
	movl	ok_cn(%rip), %r13d
8:	EM	0x48,0x69,0xca
	movl	8(%r12), %eax
	shll	$3, %eax
	call	je4
	movl	(%r12), %eax
	call	oread
	ENC	0x01|W, $RCX, %eax
	addq	$12, %r12
	decl	%r13d
	jne	8b
	leaq	ovjs(%rip), %rsi
	movl	ovjsn(%rip), %edi
	call	ovhere
	cmpl	$0, ovbad(%rip)
	je	.Lok_out
	movq	ok_jp(%rip), %rax		/* there were not registers enough */
	movq	%rax, jp(%rip)
.Lok_out:
	OUT	40

/* Does the loop of the label rbx only give to a list what another one has, or those of its numbers that are so? Then four at a time, before it (nat_filt,
 * fsum.S) */
ofilt:
	IN	72				/* 0 the index  4 the number  8 its question: a step  12 what is asked: 0 1 2  16 the push  20 the end  24 the new index
						   28 where it goes on  32 a label  36 against  40 x&this, or times  48 and more */
	xorl	%eax, %eax
	movq	%rsp, %rdi
	movl	$9, %ecx
	rep stosq
	movq	$0, oFn(%rip)
	leaq	oV(%rip), %r12
	movq	%rbx, %r13
	subq	%r12, %r13			/* the label */
	movl	$64, %eax			/* one comes to it from above */
1:	movl	%eax, %ecx
	movl	NX(%r12,%rcx), %eax
	testl	%eax, %eax
	je	.Lfi_no
	cmpl	%r13d, %eax
	jne	1b
	cmpb	$O_JMP, (%r12,%rcx)
	jne	.Lfi_no
	cmpl	%r13d, IM(%r12,%rcx)
	jne	.Lfi_no
	movl	NX(%r12,%r13), %ebx		/* one phi, and what a list has there */
	cmpb	$O_PHI, (%r12,%rbx)
	jne	.Lfi_no
	cmpb	$0, TY(%r12,%rbx)
	jne	.Lfi_no
	movl	%ebx, (%rsp)
	call	.Lfi_next
	cmpl	$O_ELEM, %ecx
	je	11f
	movl	(%rsp), %eax			/* no list: the index itself */
	movl	%eax, 4(%rsp)
	call	.Lfo_new
	movq	$1, 16(%r9)
	jmp	.Lfi_this
11:
	cmpb	$0, TY(%r12,%rbx)
	jne	.Lfi_no
	movl	(%rsp), %eax
	cmpl	%eax, B(%r12,%rbx)
	jne	.Lfi_no
	movl	A(%r12,%rbx), %eax
	call	.Lfo_before
	jne	.Lfi_no
	movl	%ebx, 4(%rsp)
	movl	%ebx, %eax
	call	.Lfo_new			/* as in ofold, and j is x here */
	movq	$1, 16(%r9)
.Lfi_step:
	call	.Lfi_next
.Lfi_this:
	cmpl	$O_BR, %ecx
	je	.Lfi_br
	cmpl	$O_PUSH, %ecx
	je	.Lfi_push
	cmpb	$0, TY(%r12,%rbx)
	jne	.Lfi_no
	cmpl	$O_AND, %ecx
	jne	2f
	movl	4(%rsp), %eax			/* only for the question */
	cmpl	%eax, A(%r12,%rbx)
	jne	.Lfi_no
	cmpl	$0, 12(%rsp)
	jne	.Lfi_no
	movl	B(%r12,%rbx), %eax
	cmpb	$O_CONST, (%r12,%rax)
	jne	.Lfi_no
	movq	IM(%r12,%rax), %rax
	movslq	%eax, %rcx
	cmpq	%rcx, %rax
	jne	.Lfi_no
	movq	%rax, 40(%rsp)
	movl	%ebx, 8(%rsp)
	movl	$2, 12(%rsp)
	jmp	.Lfi_step
2:	movl	A(%r12,%rbx), %eax
	call	.Lfi_get
	movq	%r9, %r14
	cmpl	$O_LEA, %ecx
	je	3f
	movl	B(%r12,%rbx), %eax
	cmpb	$O_CONST, (%r12,%rax)
	jne	.Lfi_no
	movq	IM(%r12,%rax), %rbp
	cmpl	$O_ADD, %ecx
	je	21f
	cmpl	$O_SUB, %ecx
	jne	22f
	negq	%rbp
21:	movl	%ebx, %eax
	call	.Lfo_new
	movq	8(%r14), %rax
	addq	%rbp, %rax
	jo	.Lfi_no
	movq	%rax, 8(%r9)
	movq	16(%r14), %rax
	movq	%rax, 16(%r9)
	jmp	4f
22:	cmpl	$O_MUL, %ecx
	jne	.Lfi_no
	movl	%ebx, %eax
	call	.Lfo_new
	movq	8(%r14), %rax
	imulq	%rbp, %rax
	jo	.Lfi_no
	movq	%rax, 8(%r9)
	movq	16(%r14), %rax
	imulq	%rbp, %rax
	jo	.Lfi_no
	movq	%rax, 16(%r9)
	jmp	4f
3:	movl	%ebx, %eax
	call	.Lfo_new
	movzbl	CC(%r12,%rbx), %ecx
	movq	8(%r14), %rax
	imulq	%rcx, %rax
	addq	IM(%r12,%rbx), %rax
	movq	%rax, 8(%r9)
	movq	16(%r14), %rax
	imulq	%rcx, %rax
	movq	%rax, 16(%r9)
4:	movslq	8(%r9), %rax			/* of 32 bits, on the way too */
	cmpq	%rax, 8(%r9)
	jne	.Lfi_no
	movslq	16(%r9), %rax
	cmpq	%rax, 16(%r9)
	jne	.Lfi_no
	cmpl	$6, oFn(%rip)
	jae	.Lfi_no
	jmp	.Lfi_step
.Lfi_push:
	cmpl	$0, 16(%rsp)
	jne	.Lfi_no
	movl	%ebx, 16(%rsp)
	movl	B(%r12,%rbx), %eax
	call	.Lfi_get
	call	.Lfi_next
	movl	28(%rsp), %eax
	testl	%eax, %eax
	je	6f
	cmpl	$O_JMP, %ecx			/* where those that are not so go on */
	jne	5f
	cmpl	%eax, IM(%r12,%rbx)
	jne	.Lfi_no
	cmpl	$0, MV(%r12,%rbx)
	jne	.Lfi_no
	movl	NX(%r12,%rbx), %ebx
5:	cmpl	28(%rsp), %ebx
	jne	.Lfi_no
	cmpb	$0, CC(%r12,%rbx)
	jne	.Lfi_no
	call	.Lfi_next
6:	cmpl	$O_ADD, %ecx
	jne	.Lfi_no
	movl	(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	.Lfi_no
	movl	B(%r12,%rbx), %eax
	cmpb	$O_CONST, (%r12,%rax)
	jne	.Lfi_no
	cmpq	$1, IM(%r12,%rax)
	jne	.Lfi_no
	movl	%ebx, 24(%rsp)
	call	.Lfi_next
	cmpl	$O_BR, %ecx
	jne	.Lfi_no
	cmpl	%r13d, IM(%r12,%rbx)
	jne	.Lfi_no
	cmpb	$12, CC(%r12,%rbx)
	jne	.Lfi_no
	movl	24(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	.Lfi_no
	movl	B(%r12,%rbx), %eax
	movl	%eax, 20(%rsp)
	call	.Lfo_before
	jne	.Lfi_no
	movl	MV(%r12,%rbx), %ecx
	testl	%ecx, %ecx
	je	.Lfi_no
	leaq	oM(%rip), %rdx
	cmpl	$0, 8(%rdx,%rcx)
	jne	.Lfi_no
	movl	24(%rsp), %eax
	cmpl	%eax, 4(%rdx,%rcx)
	jne	.Lfi_no
	jmp	.Lfi_is
.Lfi_br:					/* is it so? To what gives it, or to where it goes on */
	cmpl	$0, 28(%rsp)
	jne	.Lfi_no
	cmpl	$0, 16(%rsp)
	jne	.Lfi_no
	testb	$F_FLO, FL(%r12,%rbx)
	jne	.Lfi_no
	cmpl	$0, MV(%r12,%rbx)
	jne	.Lfi_no
	movl	NX(%r12,%rbx), %r14d
	cmpb	$O_JMP, (%r12,%r14)
	jne	.Lfi_no
	cmpl	$0, MV(%r12,%r14)
	jne	.Lfi_no
	movl	NX(%r12,%r14), %r15d
	cmpb	$O_LABEL, (%r12,%r15)
	jne	.Lfi_no
	cmpb	$0, CC(%r12,%r15)
	jne	.Lfi_no
	movzbl	CC(%r12,%rbx), %ebp
	movl	IM(%r12,%r14), %eax
	cmpl	%r15d, IM(%r12,%rbx)
	je	7f
	movl	IM(%r12,%rbx), %eax		/* the other way round */
	xorl	$1, %ebp
	cmpl	%r15d, IM(%r12,%r14)
	jne	.Lfi_no
7:	movl	%eax, 28(%rsp)
	movl	%ebp, %ecx
	shrl	$1, %ecx
	cmpl	$2, %ecx
	je	71f
	cmpl	$6, %ecx
	jb	.Lfi_no
	cmpl	$7, %ecx
	ja	.Lfi_no
71:	movl	%ebp, 56(%rsp)
	movl	B(%r12,%rbx), %eax
	movl	%eax, 36(%rsp)
	call	.Lfo_before
	jne	.Lfi_no
	movl	A(%r12,%rbx), %eax
	cmpl	$2, 12(%rsp)
	jne	72f
	cmpl	8(%rsp), %eax
	je	73f
	jmp	.Lfi_no
72:	call	.Lfi_get
	movl	$1, 12(%rsp)
	movq	16(%r9), %rax
	movq	%rax, 40(%rsp)
	movq	8(%r9), %rax
	movq	%rax, 48(%rsp)
73:	movl	%r15d, %ebx
	jmp	.Lfi_step
.Lfi_is:					/* it is so. More than 16 to go? */
	movl	64(%rsp), %eax
	testl	%eax, %eax
	je	85f
	cmpl	%eax, 20(%rsp)
	jne	.Lfi_no
85:
	xorl	%edi, %edi
	movl	20(%rsp), %eax
	call	oload
	movl	(%rsp), %eax
	call	owhere
	ENC	0x2b|W, $0, %eax
	movl	$7, %edi
	xorl	%edx, %edx
	movl	$16, %ecx
	call	oimmop
	call	jnewl
	movl	%eax, 32(%rsp)
	movl	%eax, %esi
	movl	$12, %eax
	call	jjump
	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_put
	movl	20(%rsp), %eax
	movl	$8, %edi
	call	.Lfo_put
	movl	4(%rsp), %eax
	cmpl	(%rsp), %eax
	jne	83f
	xorl	%ecx, %ecx
	movl	$16, %edi
	call	.Lfo_imm
	jmp	84f
83:	movl	A(%r12,%rax), %eax
	movl	$16, %edi
	call	.Lfo_put
84:
	movslq	12(%rsp), %rcx
	movl	$32, %edi
	call	.Lfo_imm
	movslq	56(%rsp), %rcx
	movl	$40, %edi
	call	.Lfo_imm
	movq	40(%rsp), %rcx
	movl	$48, %edi
	call	.Lfo_imm
	movq	48(%rsp), %rcx
	movl	$56, %edi
	call	.Lfo_imm
	cmpl	$0, 12(%rsp)
	je	8f
	movl	36(%rsp), %eax
	movl	$72, %edi
	call	.Lfo_put
8:	movl	16(%rsp), %eax
	movl	B(%r12,%rax), %eax
	call	.Lfi_get
	movq	%r9, %r14
	movq	16(%r14), %rcx
	movl	$80, %edi
	call	.Lfo_imm
	movq	8(%r14), %rcx
	movl	$88, %edi
	call	.Lfo_imm
	/* the variable, and how many it has, that may be in a register: at 32 of it */
	movl	16(%rsp), %ebx
	movl	A(%r12,%rbx), %eax
	movl	$24, %edi
	call	.Lfo_put
	movl	IM(%r12,%rbx), %eax
	call	owhere
	movl	%eax, %ebp
	cmpl	$16, %eax
	jae	81f
	call	.Lfi_len
	movl	$0x89, %edi			/* mov [rax+32], how many */
	call	omem
81:	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	leaq	nat_filt(%rip), %rdi
	leaq	nat_filtj(%rip), %rax
	movl	4(%rsp), %ecx
	cmpl	(%rsp), %ecx
	cmoveq	%rax, %rdi
	call	jcallq
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	cmpl	$16, %ebp
	jae	82f
	EM	0x48,0x8b,0x04,0x25		/* mov rax, [the variable] */
	movl	$nat_fa+24, %eax
	call	je4
	call	.Lfi_len
	movl	$0x63|W, %edi
	call	omem
82:	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_take
	movl	32(%rsp), %edi
	call	jhere
.Lfi_no:
	OUT	72
.Lfi_len:					/* the register ebp and [rax+32], for omem */
	movl	%ebp, %esi
	xorl	%ecx, %ecx
	movl	$-1, %edx
	movl	$32, %r8d
	ret
.Lfi_next:					/* the next one that somebody needs > ebx, ecx its kind */
	movl	NX(%r12,%rbx), %ebx
	movzbl	(%r12,%rbx), %ecx
	testl	%ebx, %ebx
	je	1f
	cmpl	$O_JMP, %ecx
	jae	2f
	cmpl	$O_BR, %ecx
	je	2f
	testb	$F_LIVE, FL(%r12,%rbx)
	je	.Lfi_next
2:	cmpl	$O_BOUND, %ecx			/* the index is below what it is always below of */
	jne	3f
	movl	8(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	3f
	movl	B(%r12,%rbx), %eax
	cmpl	$0, 8+64(%rsp)
	je	21f
	cmpl	%eax, 8+64(%rsp)
	jne	3f
21:	movl	%eax, 8+64(%rsp)
	jmp	.Lfi_next
3:	ret
1:	movl	$O_END, %ecx
	ret
.Lfi_get:					/* what the step eax is, times x and more > r9. ecx is kept */
	leaq	oFv(%rip), %r9
	movl	oFn(%rip), %edx
1:	decl	%edx
	js	2f
	cmpl	(%r9), %eax
	je	3f
	addq	$72, %r9
	jmp	1b
2:	addq	$8, %rsp
	jmp	.Lfi_no
3:	ret

/* Does the loop of the label rbx look for a number that divides another one, d, d+s, d+2s..., while d is below something, or its square is? Then most of
 * those that do not are looked at before it, eight at a time (nat_divs, fsum.S) */
odivs:
	IN	56				/* 0 d  4 what is left  8 the number  12 the next one  16 the end  20 how: 0 1 its square is <= <, 2 3 it is  24 how
						   much more  32 a label */
	leaq	oV(%rip), %r12
	movq	%rbx, %r13
	subq	%r12, %r13			/* the label */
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
	movl	NX(%r12,%r13), %ebx
	cmpb	$O_PHI, (%r12,%rbx)
	jne	9f
	cmpb	$0, TY(%r12,%rbx)
	jne	9f
	movl	%ebx, (%rsp)
	call	.Lfi_step1
	cmpl	$O_REM, %ecx
	jne	9f
	movl	(%rsp), %eax
	cmpl	%eax, B(%r12,%rbx)
	jne	9f
	movl	A(%r12,%rbx), %eax
	movl	%eax, 8(%rsp)
	call	.Lfo_before
	jne	9f
	movl	%ebx, 4(%rsp)
	call	.Lfi_step1
	cmpl	$O_SAME, %ecx
	jne	2f
	movl	4(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	9f
	movl	%ebx, 4(%rsp)
	call	.Lfi_step1
2:	cmpl	$O_BR, %ecx			/* nothing is left? */
	jne	9f
	testb	$F_FLO, FL(%r12,%rbx)
	jne	9f
	movl	4(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	9f
	movl	B(%r12,%rbx), %eax
	cmpb	$O_CONST, (%r12,%rax)
	jne	9f
	cmpq	$0, IM(%r12,%rax)
	jne	9f
	movl	NX(%r12,%rbx), %edx
	cmpb	$O_JMP, (%r12,%rdx)
	jne	9f
	movzbl	CC(%r12,%rbx), %ecx
	cmpl	$5, %ecx
	je	21f
	cmpl	$4, %ecx
	jne	9f
	movl	%edx, %ebx			/* the way of those that do not */
21:	cmpl	$0, MV(%r12,%rbx)
	jne	9f
	movl	IM(%r12,%rbx), %ebx
	cmpb	$O_LABEL, (%r12,%rbx)
	jne	9f
	cmpb	$0, CC(%r12,%rbx)
	jne	9f
	call	.Lfi_step1
	cmpl	$O_ADD, %ecx
	jne	9f
	movl	(%rsp), %eax
	cmpl	%eax, A(%r12,%rbx)
	jne	9f
	movl	B(%r12,%rbx), %eax
	cmpb	$O_CONST, (%r12,%rax)
	jne	9f
	movq	IM(%r12,%rax), %rax
	leaq	-1(%rax), %rdx
	cmpq	$1<<20, %rdx
	jae	9f
	movq	%rax, 24(%rsp)
	movl	%ebx, 12(%rsp)
	movl	%ebx, %r14d			/* what is asked about */
	movl	$2, 20(%rsp)
	call	.Lfi_step1
	cmpl	$O_MUL, %ecx
	jne	3f
	cmpl	%r14d, A(%r12,%rbx)
	jne	9f
	cmpl	%r14d, B(%r12,%rbx)
	jne	9f
	movl	%ebx, %r14d
	movl	$0, 20(%rsp)
	call	.Lfi_step1
3:	cmpl	$O_BR, %ecx
	jne	9f
	cmpl	%r13d, IM(%r12,%rbx)
	jne	9f
	testb	$F_FLO, FL(%r12,%rbx)
	jne	9f
	cmpl	%r14d, A(%r12,%rbx)
	jne	9f
	movzbl	CC(%r12,%rbx), %ecx
	cmpl	$14, %ecx
	je	31f
	incl	20(%rsp)
	cmpl	$12, %ecx
	jne	9f
31:	movl	B(%r12,%rbx), %eax
	movl	%eax, 16(%rsp)
	call	.Lfo_before
	jne	9f
	movl	MV(%r12,%rbx), %ecx
	testl	%ecx, %ecx
	je	9f
	leaq	oM(%rip), %rdx
	cmpl	$0, 8(%rdx,%rcx)
	jne	9f
	movl	12(%rsp), %eax
	cmpl	%eax, 4(%rdx,%rcx)
	jne	9f
	xorl	%edi, %edi			/* it is so. Is the end far? */
	movl	16(%rsp), %eax
	call	oload
	movl	$7, %edi
	xorl	%edx, %edx
	movl	$1024, %ecx
	call	oimmop
	call	jnewl
	movl	%eax, 32(%rsp)
	movl	%eax, %esi
	movl	$12, %eax
	call	jjump
	EM	0x48,0x89,0x04,0x25
	movl	$nat_fa+24, %eax
	call	je4
	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_put
	movl	8(%rsp), %eax
	movl	$8, %edi
	call	.Lfo_put
	movq	24(%rsp), %rcx
	movl	$16, %edi
	call	.Lfo_imm
	movslq	20(%rsp), %rcx
	movl	$32, %edi
	call	.Lfo_imm
	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	leaq	nat_divs(%rip), %rdi
	call	jcallq
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	(%rsp), %eax
	xorl	%edi, %edi
	call	.Lfo_take
	movl	32(%rsp), %edi
	call	jhere
9:	OUT	56
.Lfi_step1:					/* the next one that somebody needs > ebx, ecx its kind */
	movl	NX(%r12,%rbx), %ebx
	movzbl	(%r12,%rbx), %ecx
	testl	%ebx, %ebx
	je	1f
	cmpl	$O_BR, %ecx
	je	2f
	cmpl	$O_LABEL, %ecx			/* jumps and labels are not marked as needed: only one that goes to the next step is nothing */
	je	1f
	cmpl	$O_JMP, %ecx
	jne	3f
	movl	%ebx, %edi
	call	oplainj
	jne	1f
	movl	%eax, %ebx
	jmp	.Lfi_step1
3:	testb	$F_LIVE, FL(%r12,%rbx)
	je	.Lfi_step1
2:	ret
1:	movl	$O_END, %ecx
	ret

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

/* Does the loop of the label rbx only add Floats of a list to one, or those by a number, or by those of another list? Then most of it is done before it,
 * with the same answer (fsum.S) */
ofdots:
	IN	56				/* 0 the index  4 the sum  8 the first Float  12 the second one, or the number  16 what is added  20 the new sum  24 the end
						   28 the new index  32 who is asked to be below  36 a label  40 it is taken away */
	xorl	%eax, %eax
	movq	%rax, (%rsp)
	movq	%rax, 8(%rsp)
	movq	%rax, 16(%rsp)
	movq	%rax, 24(%rsp)
	movq	%rax, 32(%rsp)
	movq	%rax, 40(%rsp)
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
	je	2b
	movl	A(%r12,%rbx), %r14d
	movl	B(%r12,%rbx), %r15d
	cmpl	$O_PHI, %ecx
	jne	22f
	cmpb	$0, TY(%r12,%rbx)
	jne	211f
	cmpl	$0, (%rsp)
	jne	9f
	movl	%ebx, (%rsp)
	jmp	2b
211:	cmpl	$0, 4(%rsp)
	jne	9f
	movl	%ebx, 4(%rsp)
	jmp	2b
22:	cmpl	$O_BOUND, %ecx
	jne	23f
	cmpl	%r14d, (%rsp)
	jne	9f
	movl	PS(%r12,%r15), %eax
	cmpl	PS(%r12,%r13), %eax
	jae	9f
	movl	32(%rsp), %eax
	testl	%eax, %eax
	je	221f
	cmpl	%eax, %r15d
	jne	9f
221:	movl	%r15d, 32(%rsp)
	jmp	2b
23:	cmpl	$O_ELEM, %ecx
	jne	3f
	cmpb	$0, TY(%r12,%rbx)
	je	9f
	cmpl	%r15d, (%rsp)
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
3:	cmpl	$O_FMUL, %ecx
	jne	4f
	movl	8(%rsp), %eax
	testl	%eax, %eax
	je	9f
	cmpl	%eax, 16(%rsp)			/* only one product */
	jne	9f
	movl	12(%rsp), %edx
	testl	%edx, %edx
	jne	31f
	cmpl	%eax, %r14d
	je	32f
	xchgl	%r14d, %r15d
	cmpl	%eax, %r14d
	jne	9f
32:	cmpl	%eax, %r15d			/* by itself */
	je	33f
	cmpb	$O_FCONST, (%r12,%r15)		/* by a number that is from before */
	je	33f
	movl	PS(%r12,%r15), %ecx
	cmpl	PS(%r12,%r13), %ecx
	jae	9f
33:	movl	%r15d, 12(%rsp)
	jmp	35f
31:	cmpl	%eax, %r14d
	jne	34f
	cmpl	%edx, %r15d
	jne	9f
	jmp	35f
34:	cmpl	%edx, %r14d
	jne	9f
	cmpl	%eax, %r15d
	jne	9f
35:	movl	%ebx, 16(%rsp)
	jmp	2b
4:	cmpl	$O_ADD, %ecx
	jne	43f
	cmpl	(%rsp), %r14d			/* the index and 1 */
	jne	9f
	cmpb	$O_CONST, (%r12,%r15)
	jne	9f
	cmpq	$1, IM(%r12,%r15)
	jne	9f
	cmpl	$0, 28(%rsp)
	jne	9f
	movl	%ebx, 28(%rsp)
	jmp	2b
43:	movl	4(%rsp), %eax			/* the sum and what is added */
	movl	16(%rsp), %edx
	testl	%edx, %edx
	je	9f
	cmpl	$0, 20(%rsp)
	jne	9f
	cmpl	$O_FSUB, %ecx
	jne	44f
	movl	$4, 40(%rsp)
	jmp	45f
44:	cmpl	$O_FADD, %ecx
	jne	9f
	cmpl	%eax, %r14d
	je	45f
	xchgl	%r14d, %r15d
45:	cmpl	%eax, %r14d
	jne	9f
	cmpl	%edx, %r15d
	jne	9f
	movl	%ebx, 20(%rsp)
	jmp	2b
5:	cmpl	%r13d, IM(%r12,%rbx)		/* back while it is below the end */
	jne	9f
	cmpb	$12, CC(%r12,%rbx)
	jne	9f
	testb	$F_FLO, FL(%r12,%rbx)
	jne	9f
	cmpl	$0, 20(%rsp)
	je	9f
	movl	16(%rsp), %eax			/* two lists are only multiplied */
	cmpb	$O_FMUL, (%r12,%rax)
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
	xorl	%edi, %edi			/* that it is: more than 160? */
	movl	24(%rsp), %eax
	call	oload
	movl	(%rsp), %eax
	call	owhere
	ENC	0x2b|W, $0, %eax
	movl	$7, %edi
	xorl	%edx, %edx
	movl	$160, %ecx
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
	movl	4(%rsp), %eax			/* the sum after those, and then the number */
	call	owhere
	movl	%eax, %esi
	movl	$16, %edi
	call	omov
	EM	0xf2,0x0f,0x11,0x84,0x24,0xa0,0,0,0
	movl	40(%rsp), %r15d
	movl	12(%rsp), %ebp
	testl	%ebp, %ebp
	je	58f
	cmpb	$O_ELEM, (%r12,%rbp)
	je	57f
	incl	%r15d
	cmpb	$O_FCONST, (%r12,%rbp)
	jne	59f
	EM	0x48,0xb8			/* movabs rax, it */
	movq	IM(%r12,%rbp), %rax
	call	je8
	EM	0x48,0x89,0x84,0x24,0xa8,0,0,0
	xorl	%ebp, %ebp
	jmp	58f
59:	movl	%ebp, %eax
	call	owhere
	movl	%eax, %esi
	movl	$16, %edi
	call	omov
	EM	0xf2,0x0f,0x11,0x84,0x24,0xa8,0,0,0
	xorl	%ebp, %ebp
	jmp	58f
57:	addl	$2, %r15d
58:	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	movl	8(%rsp), %eax
	movl	A(%r12,%rax), %eax
	movl	$7, %edi
	call	opair
	testl	%ebp, %ebp
	je	6f
	movl	A(%r12,%rbp), %eax
	movl	$6, %edi
	call	opair
6:	movl	(%rsp), %eax
	movl	$RDX, %edi
	call	opair
	movl	24(%rsp), %eax
	movl	$RCX, %edi
	call	opair
	call	omoves
	movl	$8, %edi
	movslq	%r15d, %rcx
	call	onum
	leaq	nat_fsum(%rip), %rdi
	call	jcallq
	EM	0xf2,0x0f,0x10,0x84,0x24,0xa0,0,0,0
	subl	$22, obias(%rip)
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	4(%rsp), %eax
	movl	RG(%r12,%rax), %edi
	movl	$16, %esi
	call	omov
	movl	(%rsp), %eax
	movl	RG(%r12,%rax), %edi
	movl	$RDX, %esi
	call	omov
	movl	36(%rsp), %edi
	call	jhere
9:	OUT	56

/* the registers that a call does not keep, to the 160 bytes at rsp (edi 0x89) or back (0x8b) */
okeeps:
	pushq	%r12
	pushq	%r14
	subq	$8, %rsp
	movl	%edi, %r12d
	xorl	%r14d, %r14d
1:	leaq	okeep1(%rip), %rcx
	movzbl	(%rcx,%r14), %esi
	btl	%esi, ousd(%rip)		/* those that nobody has */
	jnc	4f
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
4:	incl	%r14d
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
	cmpb	$6, 12(%r12)
	je	61f
	cmpb	$7, 12(%r12)
	je	71f
	cmpb	$8, 12(%r12)
	je	81f
	cmpb	$10, 12(%r12)
	je	91f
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
	leaq	nat_toint_c(%rip), %rdi
	cmpl	$9, %eax
	je	2f
	leaq	nat_shift_c(%rip), %rdi
	cmpl	$11, %eax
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
91:	movq	%r12, %r13			/* a doubt of owithin: push how many, how far and the address, and ask */
	leaq	oS(%rip), %rax
	subq	%rax, %r13
	leaq	oBd(%rip), %rax
	addq	%rax, %r13
	movq	jp(%rip), %r11
	movb	$0x6a, (%r11)
	movb	5(%r13), %al
	movb	%al, 1(%r11)
	addq	$2, jp(%rip)
	movl	8(%r13), %eax
	testl	%eax, %eax
	js	92f
	call	93f
	jmp	94f
92:	EM	0x68
	movl	12(%r13), %eax
	call	je4
94:	movzbl	4(%r13), %eax
	call	93f
	leaq	nat_near(%rip), %rdi
	call	jcallq
	movl	$3, %eax			/* jae */
	movl	(%r13), %esi
	call	jjump
	movl	4(%r12), %edi
	movl	8(%r12), %esi
	call	olines
	call	oline13
	EM	0xe9
	leaq	nat_past_c(%rip), %rdi
	jmp	2b
93:	movq	jp(%rip), %r11			/* push eax */
	cmpl	$8, %eax
	jb	95f
	movb	$0x41, (%r11)
	incq	%r11
	andl	$7, %eax
95:	addl	$0x50, %eax
	movb	%al, (%r11)
	incq	%r11
	movq	%r11, jp(%rip)
	ret
61:	movl	12(%r12), %edi			/* no such letter: 0 */
	shrl	$8, %edi
	xorl	%ecx, %ecx
	call	onum
	jmp	57f
71:	movl	12(%r12), %r14d			/* a letter of more than one byte: lea rcx, [text + which] */
	shrl	$8, %r14d
	leaq	ocodeat(%rip), %rcx
	movl	(%rcx,%rbx,4), %eax
	movl	%eax, %ecx
	shrl	$8, %ecx
	movzbl	%al, %edx
	xorl	%r8d, %r8d
	movl	$RCX, %esi
	movl	$0x8d|W, %edi
	call	omem
	leaq	nat_utf(%rip), %rdi
	call	jcallq
	btl	$8, %r14d
	jnc	72f
	EM	0x48,0xc1,0xf8,3
	andl	$0xff, %r14d
72:	movl	%r14d, %edi
	xorl	%esi, %esi
	call	omov
	jmp	57f
81:	movl	12(%r12), %ebp			/* what goes at the end of a text, when it is not only to write it */
	shrl	$8, %ebp
	leaq	oV(%rip), %rax
	leaq	(%rax,%rbp), %r13
	call	oappcall
	jmp	57f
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
	cmpl	$0, other(%rip)			/* r13 had a number: the line of who is called again */
	je	33f
	ENC	0x8b|W, $13, o13(%rip)
33:	movq	obase0(%rip), %rdi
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
	movl	$0, osites0(%rip)
	movl	$0, olastc(%rip)
	movl	$0, opeel(%rip)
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
	call	nat_fma
	movl	fma_is(%rip), %eax
	movl	%eax, opt_fma(%rip)
1:	ret

/* ZF this processor has FMA, and the system keeps the registers of AVX. All registers are kept */
	.type	nat_fma, @function
nat_fma:
	cmpl	$0, fma_is(%rip)
	jne	2f
	pushq	%rax
	pushq	%rbx
	pushq	%rcx
	pushq	%rdx
	movl	$2, fma_is(%rip)
	movl	$1, %eax
	xorl	%ecx, %ecx
	cpuid
	btl	$12, %ecx
	jnc	1f
	btl	$27, %ecx
	jnc	1f
	xorl	%ecx, %ecx
	xgetbv
	andl	$6, %eax
	cmpl	$6, %eax
	jne	1f
	movl	$1, fma_is(%rip)
1:	popq	%rdx
	popq	%rcx
	popq	%rbx
	popq	%rax
2:	cmpl	$1, fma_is(%rip)
	ret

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
opt_elem: .skip	4				/* what is in the lists of this loop, those that say nothing: 1 Int, 4 Float; 0 it has none */
ounk:	.skip	4				/* how many are those */
oelkn:	.skip	4
oelk:	.skip	64				/* of each variable: 0 not asked  1 4 the function says it  255 nobody knows */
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
	testb	$8|32, (%rcx,%r12)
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
	cmpl	$1, %ebx
	jne	11f
	leaq	oV(%rip), %r9
	movq	$4096, LO(%r9,%rax)
	movabsq	$0x7fffffffffff, %rdx
	movq	%rdx, HI(%r9,%rax)
11:	cmpl	$2, %ebx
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
	cmpl	$0, oreg(%rip)
	jne	2f
	movslq	%ebx, %rcx
	shlq	$5, %rcx
	leaq	jv(%rip), %rdx
	cmpl	$1, 8(%rdx,%rcx)
	jne	2f
	testl	$1, onn(%rip)
	je	2f
	movq	$0, LO(%r9,%r12)
	testl	$8, onn(%rip)
	je	2f
	movzbl	obits(%rip), %ecx
	movl	$1, %edx
	shlq	%cl, %rdx
	decq	%rdx
	movq	%rdx, HI(%r9,%r12)
	movslq	osmk(%rip), %rdx
	testl	%edx, %edx
	je	2f
	cmpl	osmj(%rip), %ebx
	jne	2f
	decq	%rdx
	movq	%rdx, HI(%r9,%r12)
2:	leaq	oEn(%rip), %r8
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
	cmpl	$3, %eax
	je	23f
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
23:	movq	8(%rbx), %rdi			/* s = str_concat(s, e) */
	movl	$32, %esi
	call	oroles
	movq	16(%rbx), %r13
231:	movq	32(%r13), %rax
	movq	(%rax), %r13
	movq	8(%rax), %rdi
	call	orolet
	cmpl	$3, (%r13)
	je	231b
	jmp	8f
22:	movq	16(%rbx), %rdi			/* s = f(s, e), and f makes it longer: here all of s would be copied each time (jgrow) */
	call	jgbase
	testl	%eax, %eax
	js	221f
	movq	8(%rbx), %rdi
	call	jslot
	movl	%eax, %esi
	movq	oroot(%rip), %rdi
	call	jgcycle
	testl	%eax, %eax
	jne	ono
221:	movq	8(%rbx), %rdi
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
	pushq	%rdi
	pushq	%rdi
	call	opt_listk
	movl	%eax, %r13d
	popq	%rdi
	popq	%rdi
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
orolet:						/* what goes at the end of a text: rdi */
	pushq	%rbx
	movq	%rdi, %rbx
	call	otkind
	cmpl	$1, %eax
	jb	ono
	je	9f
	cmpl	$3, %eax
	jbe	2f
	ja	4f
9:	popq	%rbx
	ret
2:	movq	32(%rbx), %rax			/* str_int(n) str_chr(n) */
	movq	(%rax), %rdi
	call	orolex
	jmp	9b
4:	cmpl	$5, %eax
	je	5f
	movq	16(%rbx), %rdi			/* a text */
41:	movl	$16, %esi
	call	oroles
	jmp	9b
5:	movq	32(%rbx), %rax			/* a piece of one */
	movq	8(%rax), %rdi
	call	orolex
	movq	32(%rbx), %rax
	movq	16(%rax), %rdi
	call	orolex
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	movq	16(%rax), %rdi
	jmp	41b
/* what is the expression rdi, for the end of a text > eax 1 a text of the program  2 str_int  3 str_chr  4 a variable  5 str_slice of one  0 no */
otkind:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	cmpl	$1, %eax
	je	9f
	cmpl	$2, %eax
	jne	1f
	movl	$4, %eax
	jmp	9f
1:	cmpl	$3, %eax
	jne	8f
	movq	24(%rbx), %rdi
	call	jslot
	testl	%eax, %eax
	jns	8f
	movq	24(%rbx), %rdi
	call	juser
	testq	%rax, %rax
	jne	8f
	movq	24(%rbx), %rdi
	call	jkit
	cmpl	$K_SINT, %eax
	je	2f
	cmpl	$K_CHR, %eax
	je	3f
	cmpl	$K_SLICE, %eax
	jne	8f
	cmpl	$3, 40(%rbx)
	jne	8f
	movq	32(%rbx), %rax
	movq	(%rax), %rax
	cmpl	$2, (%rax)
	jne	8f
	movl	$5, %eax
	jmp	9f
2:	movl	$2, %eax
	jmp	4f
3:	movl	$3, %eax
4:	cmpl	$1, 40(%rbx)
	je	9f
8:	xorl	%eax, %eax
9:	popq	%rbx
	ret
/* is the comparison rdi `str_slice(a variable, a, b) == "a text"`, or not equal, of up to 8 bytes? > rax the call, 0 no; rsi the text, edx how long */
otslice:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movzbl	64(%rdi), %eax
	cmpl	$'=', %eax
	je	1f
	cmpl	$'!', %eax
	jne	8f
1:	movq	48(%rdi), %rbx
	movq	56(%rdi), %r12
	cmpl	$1, (%rbx)
	jne	2f
	xchgq	%rbx, %r12
2:	cmpl	$1, (%r12)
	jne	8f
	movq	%rbx, %rdi
	call	otkind
	cmpl	$5, %eax
	jne	8f
	movq	16(%r12), %rsi
	xorl	%edx, %edx
3:	cmpb	$0, (%rsi,%rdx)
	je	4f
	incl	%edx
	jmp	3b
4:	leal	-1(%rdx), %eax
	cmpl	$7, %eax
	ja	8f
	movq	%rbx, %rax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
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
	cmpl	$K_STRLEN, %eax
	je	32f
	cmpl	$K_CODE, %eax
	je	32f
	cmpl	$5, %eax
	jne	3f
31:	movl	$2, %r12d
	jmp	33f
32:	movl	$16, %r12d
33:	cmpl	$0, 40(%rbx)
	jle	ono
	movq	32(%rbx), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	ono
	movq	16(%rdi), %rdi
	movl	%r12d, %esi
	call	oroles
	movl	$1, %r12d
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
4:	cmpl	$5, %eax
	jne	41f
	movq	%rbx, %rdi
	call	otslice
	testq	%rax, %rax
	je	41f
	movq	%rax, %rdi
	call	orolet
	jmp	9f
41:	movq	48(%rbx), %rdi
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
	testl	$10|16|32, %eax
	je	11f
	testl	$1, %eax
	jne	ono
	testl	$16|32, %eax
	je	121f
	testl	$10, %eax
	jne	ono
121:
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
/* LYN_OPT=0: nothing of this, nor who writes loops another way before it (recs.S), nor lists and texts that only one variable has. What is left is the
 * code of jit.S, as lyn debug has it: to compare with, and to go on when something here is wrong. It is asked once */
	.globl	opt_ask, opt_off
	.type	opt_ask, @function
opt_ask:
	cmpl	$0, opt_asked(%rip)
	jne	1f
	movl	$1, opt_asked(%rip)
	subq	$8, %rsp
	leaq	.Loa_env(%rip), %rdi
	call	getenv@PLT
	addq	$8, %rsp
	testq	%rax, %rax
	je	1f
	cmpw	$'0', (%rax)			/* 0, and nothing after it */
	jne	1f
	movl	$1, opt_off(%rip)
1:	ret
	.section .rodata
.Loa_env: .string "LYN_OPT"
	.bss
	.balign	4
opt_asked: .skip 4
opt_off: .skip	4				/* 1 the switch */
	.text
opt_fn:
	cmpl	$0, opt_both(%rip)
	je	ofn1
	IN	24
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$1, opt_fma(%rip)
	movl	$0, ofused(%rip)
	call	ofn1
	testq	%rax, %rax
	je	9f
	cmpl	$0, ofused(%rip)
	je	9f
	movq	%rax, %r13
	movl	$2, opt_fma(%rip)
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	ofn1
	movl	$1, opt_fma(%rip)
	testq	%rax, %rax
	je	9f
	movq	%rax, %r14
	movq	jp(%rip), %rbx
	leaq	nat_fma(%rip), %rdi
	call	jcallq
	EM	0x0f,0x85
	movq	%r14, %rdi
	call	jrel
	EM	0xe9
	movq	%r13, %rdi
	call	jrel
	movq	%rbx, %rax
9:	OUT	24
ofn1:
	xorl	%eax, %eax
	cmpl	$ONV, jn(%rip)
	ja	1f
	movq	%rdi, oroot(%rip)
	movq	%rsi, obase0(%rip)
	movl	$0, oreg(%rip)
	movl	$0, onn(%rip)
	movl	$0, osmk(%rip)
	movq	$0, osmat(%rip)
	movl	$0, ohard(%rip)
	movl	$0, oself3(%rip)
	movl	$4, odeep(%rip)
	movl	$0, odeep1(%rip)
	call	ostart
	testq	%rax, %rax
	je	1f
	cmpl	$64*1000, on(%rip)		/* it is long to do, for what it gives */
	ja	1f
	cmpl	$0, oself3(%rip)		/* one that calls itself: also as it is when no whole number that comes is below 0, that asks less */
	je	1f
	subq	$8, %rsp
	movq	%rax, (%rsp)
	movq	%rax, oelse(%rip)
	movl	$31, obits(%rip)
	cmpl	$0, ohard(%rip)
	jne	11f
	movl	$47, obits(%rip)
11:	movl	$15, onn(%rip)			/* all of it at once: also that the arguments have up to 31 bits, that with those less can go over */
	cmpl	$1, osites0(%rip)		/* from one place: it grows by the same each time */
	jne	21f
	movl	$19, odeep(%rip)
	movl	$1, odeep1(%rip)
	jmp	2f
21:	call	osmall
2:	movl	$0, onnbad(%rip)
	call	ostart
	testq	%rax, %rax
	je	4f
	movl	onnbad(%rip), %ecx		/* what was supposed is not so: again without it */
	andl	onn(%rip), %ecx
	je	3f				/* it is so, each thing while the others are */
	notl	%ecx
	andl	%ecx, onn(%rip)
	movq	oJp(%rip), %rcx
	movq	%rcx, jp(%rip)
	movl	oJx(%rip), %ecx
	movl	%ecx, jfix(%rip)
	jmp	2b
4:	movq	(%rsp), %rax
3:	movl	$0, onn(%rip)
	movq	osmb(%rip), %rcx
	testq	%rcx, %rcx
	je	31f
	movq	oroot(%rip), %rdx
	movq	%rcx, 80(%rdx)
	decl	88(%rdx)
	movq	$0, osmb(%rip)
31:
	addq	$8, %rsp
1:	ret

/* A tree of calls has as many last calls as all of the others together. When an argument gets smaller each time, `f(n-1)`, those are the ones where it
 * is small: for them there is another code, with all that is below them written in it, that calls nobody and keeps nothing of who called */
osmall:
	IN
	movq	oroot(%rip), %rbx
	cmpl	$1, 36(%rbx)
	jne	9f
	movl	32(%rbx), %ecx
	cmpl	$8, %ecx
	ja	9f
	movl	$1, %eax
	shll	%cl, %eax
	decl	%eax
	movl	%eax, osmm(%rip)
	leaq	rnone(%rip), %rax
	movq	%rax, r_s(%rip)
	leaq	osm_e(%rip), %rax
	movq	%rax, r_e(%rip)
	movq	80(%rbx), %rdi
	movl	$0, r_stop(%rip)
	movl	88(%rbx), %esi
	call	rwalk
	movl	osmm(%rip), %eax
	testl	%eax, %eax
	je	9f
	bsfl	%eax, %eax
	movl	%eax, osmj(%rip)
	movl	onn(%rip), %r12d
	movl	$9, onn(%rip)
	movl	odeep(%rip), %eax
	incl	%eax
	movl	%eax, osmk(%rip)
	movl	%eax, osmn(%rip)
	call	ostart
	movq	%rax, osmat(%rip)
	movl	$0, osmk(%rip)
	movl	%r12d, onn(%rip)
	testq	%rax, %rax
	je	9f
	/* and the function is, until it is done, `?n<K{^that one} ` and what it was */
	movslq	88(%rbx), %rdi
	incq	%rdi
	shlq	$7, %rdi
	call	jalloc
	movq	%rax, %r13
	leaq	128(%rax), %rdi
	movq	80(%rbx), %rsi
	movslq	88(%rbx), %rcx
	shlq	$4, %rcx
	rep movsq
	movl	$128+88*3+64, %edi
	call	jalloc
	movq	%rax, %r12			/* the statement ^f(n, ..) */
	leaq	128(%r12), %r14			/* f(n, ..) */
	movl	$3, (%r12)
	movq	%r14, 16(%r12)
	movq	80(%rbx), %rax
	movl	4(%rax), %eax
	movl	%eax, 4(%r12)
	movl	%eax, 4(%r13)
	movl	$3, (%r14)
	movq	8(%rbx), %rax
	movq	%rax, 24(%r14)
	leaq	88*3(%r14), %r15
	movq	%r15, 32(%r14)
	movl	32(%rbx), %eax
	movl	%eax, 40(%r14)
	movl	$OLASTS, 84(%r14)
	xorl	%ebp, %ebp
1:	cmpl	32(%rbx), %ebp
	jge	2f
	movl	$88, %edi
	call	jalloc
	movq	%rax, (%r15,%rbp,8)
	movl	$2, (%rax)
	movq	%rbp, %rcx
	shlq	$4, %rcx
	addq	24(%rbx), %rcx
	movq	(%rcx), %rcx
	movq	%rcx, 16(%rax)
	incl	%ebp
	jmp	1b
2:	leaq	88(%r14), %rcx			/* n < K */
	movl	$5, (%rcx)
	movb	$'<', 64(%rcx)
	movslq	osmj(%rip), %rax
	movq	(%r15,%rax,8), %rax
	movq	%rax, 48(%rcx)
	leaq	88(%rcx), %rdx
	movq	%rdx, 56(%rcx)
	movslq	osmn(%rip), %rax
	movq	%rax, 8(%rdx)
	movl	$4, (%r13)
	movq	%rcx, 24(%r13)
	movq	%r12, 32(%r13)
	movl	$1, 40(%r13)
	movq	80(%rbx), %rax
	movq	%rax, osmb(%rip)
	movq	%r13, 80(%rbx)
	incl	88(%rbx)
9:	OUT
/* rdi the place of an expression: in the calls of itself, which arguments are what they were less a number */
osm_e:
	IN
	movq	(%rdi), %rbx
	cmpl	$3, (%rbx)
	jne	9f
	movq	24(%rbx), %rdi
	call	jres
	movq	oroot(%rip), %r12
	cmpq	%r12, 16(%r11)
	jne	9f
	movslq	40(%rbx), %r13
1:	decq	%r13
	js	9f
	movq	32(%rbx), %rax
	movq	(%rax,%r13,8), %r14
	cmpl	$4, (%r14)
	jne	8f
	cmpb	$'-', 64(%r14)
	jne	8f
	movq	56(%r14), %rax
	cmpl	$0, (%rax)
	jne	8f
	cmpq	$0, 8(%rax)
	jle	8f
	movq	48(%r14), %rax
	cmpl	$2, (%rax)
	jne	8f
	movq	16(%rax), %rdi
	movq	%r13, %rcx
	shlq	$4, %rcx
	addq	24(%r12), %rcx
	movq	(%rcx), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1b
8:	movl	%r13d, %ecx
	movl	$-2, %eax
	roll	%cl, %eax
	andl	%eax, osmm(%rip)
	jmp	1b
9:	xorl	%eax, %eax
	OUT

/* the loop rdi, in the function being made > eax 0 it cannot be  1 done  2 done, and the usual one has to follow, before the label edx */
	.globl	opt_loop
	.type	opt_loop, @function
opt_loop:
	cmpl	$0, opt_both(%rip)
	jne	1f
	jmp	oloop1
1:	/* for an image: with FMA and without it, when that is another thing. The processor where it runs says which */
	IN	40				/* 0 jp  8 jfix jlab  16 the label of the one without  20 of the usual loop  24 where the first one ends  28 what it said */
	movq	%rdi, %rbx
	movq	jp(%rip), %rax
	movq	%rax, (%rsp)
	movl	jfix(%rip), %eax
	movl	%eax, 8(%rsp)
	movl	jlab(%rip), %eax
	movl	%eax, 12(%rsp)
	movl	$1, opt_fma(%rip)
	movl	$0, ofused(%rip)
	call	oloop1
	testl	%eax, %eax
	je	9f
	cmpl	$0, ofused(%rip)
	je	9f
	call	8f
	leaq	nat_fma(%rip), %rdi
	call	jcallq
	call	jnewl
	movl	%eax, 16(%rsp)
	movl	%eax, %esi
	movl	$5, %eax
	call	jjump
	movq	%rbx, %rdi
	call	oloop1
	testl	%eax, %eax
	je	7f
	movl	%eax, 28(%rsp)
	movl	%edx, 24(%rsp)
	call	jnewl
	movl	%eax, 20(%rsp)
	movl	%eax, %esi
	movl	$-1, %eax
	call	jjump
	movl	16(%rsp), %edi
	call	jhere
	movl	$2, opt_fma(%rip)
	movq	%rbx, %rdi
	call	oloop1
	movl	$1, opt_fma(%rip)
	cmpl	%eax, 28(%rsp)
	jne	7f
	cmpl	$1, %eax
	je	2f
	movl	%edx, %r12d
	movl	20(%rsp), %esi
	movl	$-1, %eax
	call	jjump
	movl	24(%rsp), %edi			/* who ended in the first one goes where the second one ends */
	call	jhere
	movl	%r12d, %esi
	movl	$-1, %eax
	call	jjump
2:	movl	20(%rsp), %edi
	call	jhere
	movl	28(%rsp), %eax
	movl	%r12d, %edx
	jmp	9f
7:	call	8f
	xorl	%eax, %eax
9:	OUT	40
8:	movq	8(%rsp), %rax
	movq	%rax, jp(%rip)
	movl	8+8(%rsp), %eax
	movl	%eax, jfix(%rip)
	movl	8+12(%rsp), %eax
	movl	%eax, jlab(%rip)
	ret
oloop1:
	movl	$4, odeep(%rip)
	movl	$0, odeep1(%rip)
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
	movl	$0, ounk(%rip)
	leaq	oelk(%rip), %rdi
	xorl	%eax, %eax
	movl	$8, %ecx
	rep stosq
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
	cmpl	$0, osmk(%rip)			/* the one for the last calls calls nobody, or it is of no use */
	je	414f
	leaq	oV(%rip), %r9
	movl	$64, %ecx
413:	movl	NX(%r9,%rcx), %ecx
	testl	%ecx, %ecx
	je	414f
	cmpb	$O_CALL, (%r9,%rcx)
	jne	413b
	xorl	%eax, %eax
	jmp	ogiven
414:	movl	onsp(%rip), %eax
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
	cmpl	$0, osmk(%rip)
	je	416f
	call	onnask
	movq	jp(%rip), %rax
	movq	%rax, osmat2(%rip)
	jmp	411f
416:	call	onnask
	movq	jp(%rip), %rax
	movq	%rax, oself2(%rip)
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
	leaq	ogrow(%rip), %rcx		/* a list that grows is not a number that does: nothing of that is asked of it */
	movb	$0, (%rcx,%r12)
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
	jne	532f
	leaq	ogrow(%rip), %rcx		/* it begins in the loop: nothing is asked of what it had before */
	movb	$0, (%rcx,%r12)
	jmp	54f
532:	movl	%r12d, %eax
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
	cmpl	$0, ounk(%rip)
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

/* is some argument below 0? Then by the function that supposes nothing */
onnask:
	IN
	testl	$1, onn(%rip)
	je	9f
	movq	oroot(%rip), %rbx
	xorl	%r12d, %r12d
	movl	$-1, %r13d			/* the first one */
	xorl	%r14d, %r14d			/* how many */
1:	cmpl	32(%rbx), %r12d
	jge	3f
	movl	%r12d, %ecx
	shlq	$4, %rcx
	addq	24(%rbx), %rcx
	cmpl	$1, 8(%rcx)
	jne	2f
	leaq	oargs(%rip), %rcx
	movzbl	(%rcx,%r12), %r15d
	incl	%r14d
	cmpl	$1, %r14d
	jne	11f
	movl	%r15d, %r13d
	jmp	2f
11:	cmpl	$2, %r14d
	jne	12f
	ENC	0x8b|W, $0, %r13d
	xorl	%r13d, %r13d
12:	ENC	0x0b|W, $0, %r15d
2:	incl	%r12d
	jmp	1b
3:	testl	%r14d, %r14d
	je	9f
	testl	$8, onn(%rip)
	jne	4f
	ENC	0x85|W, %r13d, %r13d
	EM	0x0f,0x88
	jmp	5f
4:	testl	%r13d, %r13d			/* shr rax, how many bits */
	je	41f
	ENC	0x8b|W, $0, %r13d
41:	EM	0x48,0xc1,0xe8
	movq	jp(%rip), %r11
	movzbl	obits(%rip), %eax
	movb	%al, (%r11)
	incq	jp(%rip)
	EM	0x0f,0x85
5:	movq	oelse(%rip), %rdi
	call	jrel
9:	OUT

/* A function that only computes, of up to three whole numbers, and that calls itself from more than one place, is asked the same many
 * times: it keeps its last answers. When that does not help (4096 more questions that were new than answers that were known, 16 for each)
 * it stops. The code of it begins right after this. Nobody notices but the clock: its arguments say its answer */
oremember:
	IN
	leaq	.Lor_env(%rip), %rdi		/* LYN_MEMO=0: to measure how fast it is without it */
	call	getenv@PLT
	testq	%rax, %rax
	je	0f
	cmpb	$'0', (%rax)
	je	9f
	.section .rodata
.Lor_env: .string "LYN_MEMO"
	.text
0:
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

/* ---- texts ------------------------------------------------------------------------------------------------------------------------ */

/* the expression rdi is a variable that is a text > eax how long, ecx where; edx 0, or its number + 1 when it grows */
otvar:
	cmpl	$0, olvl(%rip)
	jne	ono
	cmpl	$2, (%rdi)
	jne	ono
	movq	16(%rdi), %rdi
	call	jslot
	cmpl	$ONV, %eax
	jae	ono
	movslq	%eax, %rdi
	leaq	orl(%rip), %rcx
	movzbl	(%rcx,%rdi), %r8d
	testl	$16|32, %r8d
	je	ono
	xorl	%edx, %edx
	testl	$32, %r8d
	je	1f
	leal	1(%rdi), %edx
1:	leaq	olc(%rip), %rcx
	movl	(%rcx,%rdi,4), %eax
	leaq	olp(%rip), %rcx
	movl	(%rcx,%rdi,4), %ecx
	ret

/* O_CODE: edi where the text is, esi which byte, edx how many it has, ecx its CC > eax */
oletter:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movl	%ecx, %r14d
	xorl	%r15d, %r15d
	leaq	oV(%rip), %r9
	cmpq	$0, LO(%r9,%r12)		/* is it known that there is such a byte? */
	js	3f
	movl	oun(%rip), %ecx
	leaq	oU(%rip), %rdx
	leal	1(%r12), %eax
1:	decl	%ecx
	js	3f
	leaq	(%rcx,%rcx,2), %r8
	leaq	(%rdx,%r8,8), %r8
	cmpl	%eax, (%r8)
	jne	1b
	cmpl	%r13d, 4(%r8)
	jne	1b
	cmpl	$12, 8(%r8)
	jne	1b
	movl	$F_BE<<16, %r15d
	jmp	34f
3:	cmpq	$0, LO(%r9,%r12)		/* i < n, and somewhere n:=str_len(s): it is asked once, before the loop, that n is no more than that */
	js	34f
	cmpl	$14, obgn(%rip)
	jae	34f
	movl	oun(%rip), %ecx
31:	decl	%ecx
	js	34f
	leaq	(%rcx,%rcx,2), %r8
	leaq	oU(%rip), %rdx
	leaq	(%rdx,%r8,8), %r8
	leal	1(%r12), %eax
	cmpl	%eax, (%r8)
	jne	31b
	cmpl	$12, 8(%r8)
	jne	31b
	movl	4(%r8), %ebp
	cmpb	$O_PARAM, (%r9,%rbp)
	jne	31b
	cmpl	$0, IM+4(%r9,%rbp)
	jne	31b
	pushq	%rcx
	pushq	%rcx
	movl	IM(%r9,%rbp), %edi
	movl	IM(%r9,%r13), %esi
	call	olenof
	popq	%rcx
	popq	%rcx
	leaq	oV(%rip), %r9
	testl	%eax, %eax
	je	31b
	movslq	obgn(%rip), %rcx
	incl	obgn(%rip)
	leaq	obg(%rip), %rdx
	movl	%ebp, (%rdx,%rcx,8)
	movl	%r13d, 4(%rdx,%rcx,8)
	movl	%r12d, %edi
	movl	%r13d, %esi
	movl	$12, %edx
	call	ofact
	movl	$F_BE<<16, %r15d
34:	movq	$0, olo(%rip)
	movl	$255, %eax
	cmpl	$1, %r14d
	ja	4f
	movl	$0x10ffff*8+4, %eax
	jb	4f
	movl	$0x10ffff, %eax
4:	movq	%rax, ohi(%rip)
	movl	%r14d, %edi
	shll	$24, %edi
	orl	%r15d, %edi
	orl	$O_CODE, %edi
	/* omk does not look at CC: the kind goes with TY, that is 0 for all of them */
	movl	%ebx, %esi
	movl	%r12d, %edx
	call	oletter1
	leaq	oV(%rip), %r9
	movl	%r13d, IM(%r9,%rax)
	OUT
/* does the function say `edi := str_len(esi)` anywhere, two variables? > eax */
olenof:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movl	%edi, %ebx
	movl	%esi, %r12d
	movq	jfn(%rip), %rdi
	movl	88(%rdi), %esi
	movq	80(%rdi), %rdi
	call	1f
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
1:	pushq	%r13				/* the statements rdi, esi of them */
	pushq	%r14
	pushq	%r15
	movq	%rdi, %r13
	movl	%esi, %r14d
2:	xorl	%eax, %eax
	decl	%r14d
	js	9f
	movl	(%r13), %eax
	cmpl	$2, %eax
	ja	4f
	testl	%eax, %eax
	je	8f
	movq	8(%r13), %rdi
	call	jslot
	cmpl	%eax, %ebx
	jne	8f
	movq	16(%r13), %r15
	cmpl	$3, (%r15)
	jne	8f
	cmpl	$1, 40(%r15)
	jne	8f
	movq	24(%r15), %rdi
	call	jkit
	cmpl	$K_STRLEN, %eax
	jne	8f
	movq	32(%r15), %rax
	movq	(%rax), %rdi
	cmpl	$2, (%rdi)
	jne	8f
	movq	16(%rdi), %rdi
	call	jslot
	cmpl	%eax, %r12d
	jne	8f
	movl	$1, %eax
9:	popq	%r15
	popq	%r14
	popq	%r13
	ret
4:	cmpl	$4, %eax
	jb	8f
	je	5f
	cmpl	$5, %eax
	je	6f
	cmpl	$7, %eax
	je	6f
8:	subq	$-128, %r13
	jmp	2b
5:	movq	32(%r13), %rdi
	movl	40(%r13), %esi
	call	1b
	testl	%eax, %eax
	jne	9b
	movq	48(%r13), %rdi
	movl	56(%r13), %esi
	testq	%rdi, %rdi
	je	8b
	jmp	7f
6:	movq	64(%r13), %rdi
	movl	72(%r13), %esi
7:	call	1b
	testl	%eax, %eax
	jne	9b
	jmp	8b
oletter1:					/* one with that CC is there already? */
	leaq	oAv(%rip), %r8
	leaq	oV(%rip), %r9
	movl	oavn(%rip), %ecx
	movl	$200, %r10d
1:	decl	%ecx
	js	omk
	decl	%r10d
	js	omk
	movl	(%r8,%rcx,4), %eax
	cmpb	$O_CODE, (%r9,%rax)
	jne	1b
	cmpl	%esi, A(%r9,%rax)
	jne	1b
	cmpl	%edx, B(%r9,%rax)
	jne	1b
	cmpb	%r14b, CC(%r9,%rax)
	jne	1b
	ret

/* str_slice(s, a, b), the call rdi, is the text rsi, edx bytes long: to the place ecx; it is not: to r8d */
opiece:
	IN	72				/* 0 the text  8 its length  12 14.. what goes on  16 yes 20 no  24 s 28 its length  32 a 36 b  40 omark */
	movq	%rsi, (%rsp)
	movl	%edx, 8(%rsp)
	movl	%ecx, 16(%rsp)
	movl	%r8d, 20(%rsp)
	movq	32(%rdi), %rbx
	movq	(%rbx), %rdi
	call	otvar
	testl	%edx, %edx
	jne	ono
	movl	%eax, 28(%rsp)
	movl	%ecx, 24(%rsp)
	movl	$1, %r12d
1:	movq	(%rbx,%r12,8), %rdi
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	(%rbx,%r12,8), %rdi
	call	oint
	movl	%eax, 28(%rsp,%r12,4)
	incl	%r12d
	cmpl	$2, %r12d
	jbe	1b
	leaq	oV(%rip), %r9
	movl	32(%rsp), %ebx
	movl	36(%rsp), %r12d
	cmpl	$1, 8(%rsp)
	jne	3f
	ISC	%r12				/* one byte: from a up to a+1 */
	jne	2f
	ISC	%rbx
	jne	3f
	movq	IM(%r9,%r12), %rax
	decq	%rax
	cmpq	IM(%r9,%rbx), %rax
	jne	3f
	jmp	21f
2:	cmpb	$O_ADD, (%r9,%r12)
	jne	3f
	cmpl	%ebx, A(%r9,%r12)
	jne	3f
	movl	B(%r9,%r12), %eax
	ISC	%rax
	jne	3f
	cmpq	$1, IM(%r9,%rax)
	jne	3f
21:	movl	24(%rsp), %edi
	movl	%ebx, %esi
	movl	28(%rsp), %edx
	movl	$2, %ecx
	call	oletter
	movl	%eax, %r12d
	movq	(%rsp), %rax
	movzbl	(%rax), %edi
	call	oconst
	movl	%eax, %edx
	movl	%r12d, %esi
	movl	$4<<24, %edi
	movl	16(%rsp), %ecx
	movl	20(%rsp), %r8d
	call	obranch
	OUT	72
3:	cmpq	$0, LO(%r9,%rbx)
	js	ono
	movl	%r12d, %edi			/* b - a = its length */
	movl	%ebx, %esi
	call	oisub
	movl	%eax, %r12d
	leaq	oV(%rip), %r9
	ISC	%r12
	jne	31f
	movslq	8(%rsp), %rax			/* a and that many more: when b is after the end, the piece is shorter than that */
	cmpq	%rax, IM(%r9,%r12)
	je	32f
31:	movl	36(%rsp), %esi			/* b, or the end when that is before it */
	movl	28(%rsp), %edx
	movl	$O_SET|14<<24, %edi
	call	onew
	movl	%eax, %r13d
	movl	36(%rsp), %esi
	movl	28(%rsp), %edx
	movl	$O_SEL, %edi
	call	onew
	leaq	oV(%rip), %r9
	movl	%r13d, IM(%r9,%rax)
	movl	%eax, %r13d
	call	oadd
	movl	%r13d, 36(%rsp)
	movl	%r13d, %edi
	movl	%ebx, %esi
	call	oisub
	movl	%eax, %r12d
32:	movslq	8(%rsp), %rdi
	call	oconst
	movl	%eax, %edx
	movl	%r12d, %esi
	movl	$4<<24, %edi
	call	5f
	movl	36(%rsp), %esi			/* b is not after the end */
	movl	28(%rsp), %edx
	movl	$14<<24, %edi
	call	5f
	xorl	%r13d, %r13d			/* and its bytes: 4, 2, 1 at a time */
4:	movl	8(%rsp), %ecx
	subl	%r13d, %ecx
	movl	$4, %r14d
41:	cmpl	%ecx, %r14d
	jbe	42f
	shrl	$1, %r14d
	jmp	41b
42:	movl	%r13d, %edi
	call	oconst
	movl	32(%rsp), %edi
	movl	%eax, %esi
	call	oiadd
	movl	%eax, %edx
	movl	24(%rsp), %esi
	movl	%r14d, %edi
	shll	$24, %edi
	orl	$O_LOAD, %edi
	call	onew
	movl	%eax, %r15d
	call	oadd
	movq	(%rsp), %rax
	addq	%r13, %rax
	movslq	(%rax), %rdi
	cmpl	$4, %r14d
	je	43f
	movswq	(%rax), %rdi
	cmpl	$2, %r14d
	je	43f
	movsbq	(%rax), %rdi
43:	call	oconst
	movl	%eax, %edx
	movl	%r15d, %esi
	movl	$4<<24, %edi
	addl	%r14d, %r13d
	cmpl	8(%rsp), %r13d
	jae	44f
	call	5f
	jmp	4b
44:	movl	16(%rsp), %ecx
	movl	20(%rsp), %r8d
	call	obranch
	OUT	72
5:	pushq	%rbx				/* that one is true and it goes on here, or no */
	movl	%edi, 16+48(%rsp)
	movl	%esi, 16+52(%rsp)
	movl	%edx, 16+56(%rsp)
	call	omark
	movq	%rax, 16+40(%rsp)
	call	ojoin
	movl	%eax, %ebx
	movl	16+48(%rsp), %edi
	movl	16+52(%rsp), %esi
	movl	16+56(%rsp), %edx
	movl	%ebx, %ecx
	movl	16+20(%rsp), %r8d
	call	obranch
	movl	%ebx, %edi
	movq	16+40(%rsp), %rsi
	call	okeep
	movl	%ebx, %edi
	call	oplace
	cmpl	$0, odead(%rip)
	jne	51f
	movl	%ebx, %edi
	call	oapply
51:	popq	%rbx
	cmpl	$0, odead(%rip)
	jne	52f
	ret
52:	popq	%rax				/* never: nothing goes on */
	OUT	72

/* the variable esi, a text, gets at its end what the call rdi of str_concat says */
oapp:
	IN	280				/* 0 its place  4 its length  8 how many  16.. expressions  80.. what each is: 24 bytes */
	movslq	%esi, %rsi
	leaq	olp(%rip), %rcx
	movl	(%rcx,%rsi,4), %eax
	movl	%eax, (%rsp)
	leaq	olc(%rip), %rcx
	movl	(%rcx,%rsi,4), %eax
	movl	%eax, 4(%rsp)
	xorl	%ebx, %ebx
1:	movq	32(%rdi), %rax
	cmpl	$8, %ebx
	jae	ono
	movq	8(%rax), %rcx
	movq	%rcx, 16(%rsp,%rbx,8)
	incl	%ebx
	movq	(%rax), %rdi
	cmpl	$3, (%rdi)
	je	1b
	movl	%ebx, 8(%rsp)
2:	decl	%ebx				/* first all of it is worked out: it may ask for str_len(itself) */
	js	8f
	movq	16(%rsp,%rbx,8), %r12
	movq	%r12, %rdi
	call	otkind
	movl	%eax, %r13d
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d
	xorl	%ebp, %ebp
	cmpl	$1, %eax
	je	3f
	cmpl	$3, %eax
	jbe	4f
	cmpl	$4, %eax
	je	5f
	movq	32(%r12), %rax			/* a piece of a text */
	movq	8(%rax), %rdi
	call	6f
	movl	%eax, %r14d
	movq	32(%r12), %rax
	movq	16(%rax), %rdi
	call	6f
	movl	%eax, %r15d
	movq	32(%r12), %rax
	movq	(%rax), %rdi
	call	otvarof
	movq	%rax, %rbp
	movl	$10, %r13d
	jmp	7f
3:	movq	16(%r12), %rbp
	xorl	%r13d, %r13d
31:	cmpb	$0, (%rbp,%r13)
	je	32f
	incl	%r13d
	jmp	31b
32:	cmpl	$7, %r13d
	jbe	7f
	movl	$12, %r13d
	jmp	7f
4:	movq	32(%r12), %rax
	movq	(%rax), %rdi
	call	6f
	movl	%eax, %r14d
	xorl	$2^9, %r13d			/* 2 the number, 3 the letter */
	cmpl	$9, %r13d
	je	7f
	movl	$8, %r13d
	jmp	7f
5:	movq	%r12, %rdi
	call	otvarof
	movq	%rax, %rbp
	movl	$11, %r13d
7:	leal	(%rbx,%rbx,2), %eax
	leaq	80(%rsp,%rax,8), %rax
	movl	%r13d, (%rax)
	movl	%r14d, 4(%rax)
	movl	%r15d, 8(%rax)
	movq	%rbp, 16(%rax)
	jmp	2b
8:	movl	8(%rsp), %ebx
81:	decl	%ebx
	js	9f
	leal	(%rbx,%rbx,2), %eax
	leaq	80(%rsp,%rax,8), %r12
	movl	(%r12), %edi
	testl	%edi, %edi
	je	81b
	shll	$24, %edi
	orl	$O_APP|F_KEEP<<16, %edi
	movl	(%rsp), %esi
	movl	4(%r12), %edx
	call	onew
	leaq	oV(%rip), %r9
	movl	4(%rsp), %ecx
	movl	%ecx, IM(%r9,%rax)
	movl	8(%r12), %ecx
	movl	%ecx, IM+4(%r9,%rax)
	movq	16(%r12), %rcx
	movq	%rcx, HI(%r9,%rax)
	call	oadd
	jmp	81b
9:	OUT	280
6:	subq	$8, %rsp
	movq	%rdi, (%rsp)
	call	jt
	cmpl	$1, %eax
	jne	ono
	movq	(%rsp), %rdi
	call	oint
	addq	$8, %rsp
	ret
/* the variable of the expression rdi, a text that does not grow > rax where its address and length are told */
otvarof:
	pushq	%rdi
	call	otvar
	popq	%rdi
	testl	%edx, %edx
	jne	ono
	subq	$8, %rsp
	movq	16(%rdi), %rdi
	call	jslot
	addq	$8, %rsp
	movl	%eax, %ecx
	movl	$1, %eax
	call	opkof
	subl	$OADDR, %eax
	ret

.Loe_code:
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	1f
	movl	%eax, %esi
	movl	$RCX, %edi
	movl	%edi, %r12d
	call	omov
1:	movl	B(%rbx), %eax
	call	oimm
	jnc	11f
	movl	$RDX, %edi
	movl	%edi, %r13d
	call	onum
	jmp	2f
11:	movl	B(%rbx), %eax
	call	owhere
	movl	%eax, %r13d
	cmpl	$16, %eax
	jb	2f
	movl	%eax, %esi
	movl	$RDX, %edi
	movl	%edi, %r13d
	call	omov
2:	movl	$0, 12(%rsp)
	testb	$F_BE, FL(%rbx)
	jne	3f
	movl	IM(%rbx), %eax
	call	owhere
	ENC	0x3b|W, %r13d, %eax
	movl	%r14d, %esi			/* not there: 0 */
	shll	$8, %esi
	orl	$6, %esi
	movl	$3, %edi
	call	otrap
	movl	osn(%rip), %eax
	movl	%eax, 12(%rsp)
3:	movl	$0, 16(%rsp)
	movl	$0xb6|OF, %edi			/* movzbl [p+i] */
	xorl	%esi, %esi
	cmpb	$1, CC(%rbx)
	jb	31f
	ja	30f
	cmpl	%r14d, %r12d			/* its number: to its place at once, when who needs both later does not lose them */
	je	31f
	cmpl	%r14d, %r13d
	je	31f
30:	movl	%r14d, %esi
	movl	%esi, 20(%rsp)
	jmp	32f
31:	movl	$0, 20(%rsp)
32:	movl	%r12d, %ecx
	movl	%r13d, %edx
	xorl	%r8d, %r8d
	call	omem
	cmpb	$2, CC(%rbx)
	je	5f
	movq	jp(%rip), %r11			/* testb r,r */
	movl	20(%rsp), %eax
	movl	%eax, %ecx
	shrl	$3, %ecx
	leal	0x40(%rcx,%rcx,4), %ecx
	movb	%cl, (%r11)
	movb	$0x84, 1(%r11)
	andl	$7, %eax
	leal	0xc0(%rax,%rax,8), %eax
	movb	%al, 2(%r11)
	addq	$3, jp(%rip)
	cmpb	$0, CC(%rbx)
	jne	4f
	movl	%r14d, %esi
	shll	$8, %esi
	orl	$7, %esi
	movl	$8, %edi
	call	6f
	movq	jp(%rip), %r11			/* lea r, [rax*8+1] */
	movl	%r14d, %eax
	shrl	$3, %eax
	shll	$2, %eax
	orl	$0x48, %eax
	movb	%al, (%r11)
	movb	$0x8d, 1(%r11)
	movl	%r14d, %eax
	andl	$7, %eax
	shll	$3, %eax
	orl	$4, %eax
	movb	%al, 2(%r11)
	movb	$0xc5, 3(%r11)
	movl	$1, 4(%r11)
	addq	$8, jp(%rip)
	jmp	5f
4:	movl	%r14d, %esi
	orl	$0x100, %esi
	shll	$8, %esi
	orl	$7, %esi
	movl	$8, %edi
	call	6f
	cmpl	$0, 20(%rsp)
	jne	5f
	ENC	0x8b, %r14d, $RAX
5:	call	jnewl				/* where those come back to */
	leaq	oS-16+8(%rip), %rdx
	movslq	12(%rsp), %rcx
	testl	%ecx, %ecx
	je	51f
	shlq	$4, %rcx
	movl	%eax, (%rdx,%rcx)
51:	movslq	16(%rsp), %rcx
	testl	%ecx, %ecx
	je	52f
	shlq	$4, %rcx
	movl	%eax, (%rdx,%rcx)
52:	movl	%eax, %edi
	call	jhere
	jmp	.Loe_put
6:	/* below 0: the bytes from 0x80 on. nat_utf looks at rcx and rdx */
	pushq	%rdi
	pushq	%rsi
	call	otrap
	popq	%rsi
	popq	%rdi
	movl	osn(%rip), %eax
	movl	%eax, 8+16(%rsp)
	leaq	ocodeat(%rip), %rdx
	movslq	%eax, %rcx
	movl	%r12d, %eax
	shll	$8, %eax
	orl	%r13d, %eax
	movl	%eax, -4(%rdx,%rcx,4)
	ret

.Loe_app:
	movzbl	CC(%rbx), %eax
	cmpl	$8, %eax
	jb	1f
	btrl	$7, %eax
	jc	1f
	movq	%rbx, %r13
	call	oappcall
	jmp	.Loe_n
1:	movl	%eax, 16(%rsp)			/* a few letters, that go at once when there is room for 8, or for 32 */
	movl	A(%rbx), %eax
	call	owhere
	movl	%eax, %r12d
	cmpl	$16, %eax
	jb	2f
	movl	$RCX, %edi
	movl	%edi, %r12d
	movl	%eax, %esi
	call	omov
2:	movl	IM(%rbx), %eax
	call	owhere
	movl	%eax, 8(%rsp)
	cmpl	$16, %eax
	jb	3f
	movl	$0, 8(%rsp)
	movl	$0x8b|W, %edi
	xorl	%esi, %esi
	movl	$32, %r8d
	call	9f
3:	movl	$0x8d|W, %edi			/* lea rdx, [length + 8] */
	movl	$RDX, %esi
	movl	8(%rsp), %ecx
	movl	$-1, %edx
	movl	$8, %r8d
	cmpl	%r8d, 16(%rsp)
	jb	31f
	movl	$32, %r8d
31:	call	omem
	movl	$0x3b|W, %edi
	movl	$RDX, %esi
	movl	$24, %r8d
	call	9f
	movl	%ebp, %esi
	shll	$8, %esi
	orl	$8, %esi
	movl	$15, %edi
	call	otrap
	call	jnewl
	movslq	osn(%rip), %rcx
	shlq	$4, %rcx
	leaq	oS-16+8(%rip), %rdx
	movl	%eax, (%rdx,%rcx)
	movl	%eax, 12(%rsp)
	movl	$0x8b|W, %edi			/* mov rdx, [S+16] */
	movl	$RDX, %esi
	movl	$16, %r8d
	call	9f
	movl	8(%rsp), %eax			/* add rdx, length */
	ENC	0x03|W, $RDX, %eax
	movq	HI(%rbx), %rax			/* what is written: with the 0 at its end */
	movl	16(%rsp), %ecx
	cmpl	$8, %ecx
	jb	40f
	movq	%rax, %r13
	EM	0x0f,0x10,0x04,0x25		/* movups xmm0,[..]; movups [rdx],xmm0 */
	call	je4
	EM	0x0f,0x11,0x02
	cmpl	$16, 16(%rsp)
	jb	7f
	EM	0x0f,0x10,0x04,0x25
	leaq	16(%r13), %rax
	call	je4
	EM	0x0f,0x11,0x42,16
	jmp	7f
40:
	xorl	%r13d, %r13d
4:	decl	%ecx
	shlq	$8, %r13
	movzbl	(%rax,%rcx), %esi
	orq	%rsi, %r13
	testl	%ecx, %ecx
	jne	4b
	cmpl	$1, 16(%rsp)
	jne	5f
	EM	0x66,0xc7,0x02			/* movw [rdx], number */
	movq	jp(%rip), %r11
	movw	%r13w, (%r11)
	addq	$2, jp(%rip)
	jmp	7f
5:	cmpl	$3, 16(%rsp)
	ja	6f
	EM	0xc7,0x02
	movl	%r13d, %eax
	call	je4
	jmp	7f
6:	EM	0xc7,0x02
	movl	%r13d, %eax
	call	je4
	EM	0xc7,0x42,4
	movq	%r13, %rax
	shrq	$32, %rax
	call	je4
7:	movl	IM(%rbx), %eax
	call	owhere
	cmpl	$16, %eax
	jae	71f
	movslq	16(%rsp), %rcx
	xorl	%edi, %edi
	movl	%eax, %edx
	call	oimmop
	movl	$0x89|W, %edi
	movl	8(%rsp), %esi
	movl	$32, %r8d
	call	9f
	jmp	72f
71:	movl	$0x83|W, %edi			/* addq [S+32], n */
	xorl	%esi, %esi
	movl	$32, %r8d
	call	9f
	movq	jp(%rip), %r11
	movl	16(%rsp), %eax
	movb	%al, (%r11)
	incq	jp(%rip)
72:	movl	12(%rsp), %edi
	call	jhere
	jmp	.Loe_n
9:	movl	%r12d, %ecx
	movl	$-1, %edx
	jmp	omem
/* the step r13, an O_APP, by a call: with all registers kept, and back */
oappcall:
	pushq	%r12
	pushq	%r14
	subq	$8, %rsp
	EM	0x48,0x81,0xec,0xb0,0,0,0
	movl	$0x89, %edi
	call	okeeps
	addl	$22, obias(%rip)
	movl	$RAX, otemp(%rip)
	movl	$0, opn(%rip)
	movl	A(%r13), %eax
	movl	$7, %edi
	call	opair
	movl	B(%r13), %eax
	testl	%eax, %eax
	je	1f
	movl	$6, %edi
	call	opair
1:	movl	IM+4(%r13), %eax
	testl	%eax, %eax
	je	2f
	movl	$RDX, %edi
	call	opair
2:	call	omoves
	movzbl	CC(%r13), %r12d
	btrl	$7, %r12d
	jnc	21f
	movl	%r12d, %ecx
	movl	$RDX, %edi
	call	onum
	movl	$1, %r12d
	jmp	3f
21:	cmpl	$10, %r12d
	jae	3f
	leaq	nat_appc(%rip), %rdi
	cmpl	$8, %r12d
	je	5f
	leaq	nat_appi(%rip), %rdi
	ja	5f
	movl	%r12d, %ecx			/* a text of the program: rsi it, rdx how long */
	movl	$RDX, %edi
	call	onum
3:	movq	HI(%r13), %rcx
	movl	$6, %edi
	cmpl	$10, %r12d
	jb	4f
	cmpl	$12, %r12d
	je	4f
	movl	$RCX, %edi
4:	call	onum
	leaq	nat_appl(%rip), %rdi
	cmpl	$10, %r12d
	jb	5f
	leaq	nat_apps(%rip), %rdi
	je	5f
	leaq	nat_appt(%rip), %rdi
	cmpl	$11, %r12d
	je	5f
	leaq	nat_appz(%rip), %rdi
5:	call	jcallq
	subl	$22, obias(%rip)
	movl	$0x8b, %edi
	call	okeeps
	EM	0x48,0x81,0xc4,0xb0,0,0,0
	movl	IM(%r13), %eax			/* and how many there are now */
	call	owhere
	cmpl	$16, %eax
	jae	6f
	movl	%eax, %r14d
	movl	A(%r13), %eax
	call	oat
	movl	$0x8b|W, %edi
	movl	%r14d, %esi
	call	omem
6:	addq	$8, %rsp
	popq	%r14
	popq	%r12
	ret

/* where the list of the variable ecx is told, eax 1 its numbers 2 how many > eax */
opkof:	pushq	%rbx
	movl	%eax, %ebx
	leaq	orl(%rip), %rdx
	xorl	%eax, %eax
	xorl	%r8d, %r8d
1:	cmpl	%ecx, %r8d
	jge	2f
	testb	$2|8|16|32, (%rdx,%r8)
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
	testb	$2|8|16|32, (%rcx,%rbx)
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
	call	oonlysum
	movl	%eax, %r12d
	movl	%ebx, %eax
	call	olk
	orl	%r12d, %eax
	call	je4
	leaq	nat_packed(%rip), %rdi
	leaq	orl(%rip), %rcx
	testb	$8, (%rcx,%rbx)
	je	11f
	leaq	nat_grows(%rip), %rdi
11:	testb	$16|32, (%rcx,%rbx)		/* a text */
	je	12f
	leaq	nat_textq(%rip), %rdi
	testb	$32, (%rcx,%rbx)
	je	12f
	leaq	nat_textgrow(%rip), %rdi
12:	call	jcallq
	EM	0x48,0x85,0xc0
	movl	oold(%rip), %esi
	movl	$4, %eax
	call	jjump
	leaq	orl(%rip), %rcx
	testb	$8|32, (%rcx,%rbx)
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

/* are the numbers of the list ebx only added (O_SUM)? Then 4 bytes each will do > eax 8, or 0 */
oonlysum:
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movl	%ebx, %eax
	call	olk
	movl	%eax, %ecx
	xorl	%eax, %eax
	cmpl	$1, %ecx
	jne	3f
	leaq	olp(%rip), %rcx
	movl	(%rcx,%rbx,4), %r12d
	leaq	oV(%rip), %r8
	movl	$64, %ecx
	xorl	%r13d, %r13d
1:	movl	NX(%r8,%rcx), %ecx
	testl	%ecx, %ecx
	je	2f
	cmpl	%r12d, A(%r8,%rcx)
	jne	1b
	movzbl	(%r8,%rcx), %edx
	cmpl	$O_CALL, %edx
	je	1b
	cmpl	$O_OUT, %edx
	je	1b
	cmpl	$O_TAIL, %edx
	je	1b
	movl	$8, %r13d
	cmpl	$O_SUM, %edx
	je	1b
	xorl	%r13d, %r13d
2:	movl	%r13d, %eax
3:	addq	$8, %rsp
	popq	%r13
	popq	%r12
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

/* ---- loops done two at a time -------------------------------------------------------------------------------------------------------- */

	.pushsection .bss.zz,"aw",@nobits
oMa:	.skip	4*OMAX				/* what each step is in the copy that is being made, 0 the same */
oMb:	.skip	4*OMAX
oMc:	.skip	4*OMAX
oMp:	.skip	4*OMAX				/* its phis, in the new one */
oMr:	.skip	4*OMAX				/* what who reads after the loop reads now */
oIn:	.skip	OMAX				/* 1 it is in the loop  2 in the one inside of it */
	.popsection
	.bss
ocur:	.skip	4				/* new steps go after this one */
oxit:	.skip	4				/* the label after the loop */
	.balign	8
omap:	.skip	8				/* oMa oMb or oMc */
ohook:	.skip	8				/* rbx the jump, r12 its copy: where it goes, with what */
	.text

/* what eax is in the copy > eax */
omapv:	movq	omap(%rip), %rcx
	movl	%eax, %edx
	shrl	$6, %edx
	movl	(%rcx,%rdx,4), %edx
	testl	%edx, %edx
	cmovnz	%edx, %eax
	ret
/* eax is edx in it */
omapt:	movq	omap(%rip), %rcx
	shrl	$6, %eax
	movl	%edx, (%rcx,%rax,4)
	ret
omap0:	movq	omap(%rip), %rdi		/* nothing is another one */
	movl	$OMAX/2, %ecx
	xorl	%eax, %eax
	rep stosq
	ret
/* eax after ocur */
oins:	leaq	oV(%rip), %r8
	movl	ocur(%rip), %ecx
	movl	NX(%r8,%rcx), %edx
	movl	%edx, NX(%r8,%rax)
	movl	%eax, NX(%r8,%rcx)
	movl	%eax, ocur(%rip)
	cmpl	%ecx, otail(%rip)
	jne	1f
	movl	%eax, otail(%rip)
1:	ret
/* a step edi with nothing to read, there > eax */
oins0:	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	$0, MV(%rcx)
	jmp	oins
/* a copy of the step edi, there or (esi 0) in no list > eax */
ocopy:
	IN
	movl	%edi, %ebx
	movl	%esi, %r13d
	leaq	oV(%rip), %rbp
	movl	A(%rbp,%rbx), %eax
	call	omapv
	movl	%eax, %esi
	movl	B(%rbp,%rbx), %eax
	call	omapv
	movl	%eax, %edx
	movl	(%rbp,%rbx), %edi
	call	onew
	movl	%eax, %r12d
	movl	LN(%rbp,%rbx), %eax
	movl	%eax, LN(%rbp,%r12)
	movq	IM(%rbp,%rbx), %rax
	movq	%rax, IM(%rbp,%r12)
	movq	LO(%rbp,%rbx), %rax
	movq	%rax, LO(%rbp,%r12)
	movq	HI(%rbp,%rbx), %rax
	movq	%rax, HI(%rbp,%r12)
	movl	MV(%rbp,%rbx), %eax
	movl	%eax, MV(%rbp,%r12)
	movl	PS(%rbp,%rbx), %eax
	movl	%eax, PS(%rbp,%r12)
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_SEL, %ecx			/* its comparison is in no list */
	je	1f
	cmpl	$O_MORE, %ecx
	jne	2f
1:	movl	IM(%rbp,%rbx), %edi
	xorl	%esi, %esi
	call	ocopy
	movl	%eax, IM(%rbp,%r12)
2:	testl	%r13d, %r13d
	je	3f
	movl	%r12d, %eax
	call	oins
3:	movl	%ebx, %eax
	movl	%r12d, %edx
	call	omapt
	movl	%r12d, %eax
	OUT

/* may the step ecx (its kind) be copied, and done before others? ZF yes */
ocan:	cmpl	$O_AND, %ecx
	je	1f
	cmpl	$O_SEL, %ecx
	je	1f
	cmpl	$O_MORE, %ecx
	je	1f
	cmpl	$O_ELEM, %ecx
	je	1f
	cmpl	$O_ADD, %ecx
	jb	1f
	cmpl	$O_SET, %ecx
	ja	1f
	cmpl	%ecx, %ecx
1:	ret

/* a copy of the steps from edi up to esi (that one too): labels, jumps between them, what the ways that meet get. Each jump that leaves
 * is told to ohook. PRE and END are not copied; a phi of the label that begins is not either, when it is in the map already */
oclone:
	IN
	leaq	oV(%rip), %rbp
	movl	%edi, %ebx
	movl	%esi, %r13d
	movl	%edi, %r14d
1:	cmpb	$O_LABEL, (%rbp,%rbx)		/* labels and phis first: who jumps ahead needs them */
	jne	2f
	movl	%ebx, %eax
	call	omapv
	cmpl	%ebx, %eax
	jne	2f
	movl	%ebx, %edi
	xorl	%esi, %esi
	call	ocopy
	movb	$0, CC(%rbp,%rax)
	jmp	3f
2:	cmpb	$O_PHI, (%rbp,%rbx)
	jne	3f
	movl	%ebx, %eax
	call	omapv
	cmpl	%ebx, %eax
	jne	3f
	movl	%ebx, %edi
	xorl	%esi, %esi
	call	ocopy
	movl	$0, MV(%rbp,%rax)
3:	cmpl	%r13d, %ebx
	je	4f
	movl	NX(%rbp,%rbx), %ebx
	jmp	1b
4:	movl	%r14d, %ebx
5:	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PRE, %ecx
	je	8f
	cmpl	$O_END, %ecx
	je	8f
	cmpl	$O_JMP, %ecx
	je	6f
	cmpl	$O_BR, %ecx
	je	6f
	movl	%ebx, %edi
	movl	%ebx, %eax
	cmpl	$O_LABEL, %ecx
	je	51f
	cmpl	$O_PHI, %ecx
	je	51f
	movl	$1, %esi
	call	ocopy
	jmp	8f
51:	call	omapv				/* made before; is it somewhere? Who asked for the copy did that with the first ones */
	cmpl	$0, EN(%rbp,%rax)
	jne	8f
	call	oins
	jmp	8f
6:	movl	%ebx, %edi
	movl	$1, %esi
	call	ocopy
	movl	%eax, %r12d
	movl	$0, MV(%rbp,%r12)
	movl	IM(%rbp,%rbx), %eax
	leaq	oIn(%rip), %rdx
	movl	%eax, %ecx
	shrl	$6, %ecx
	cmpb	$2, (%rdx,%rcx)
	jne	7f
	cmpl	%r14d, %eax
	je	7f
	call	omapv
	movl	%eax, IM(%rbp,%r12)
	call	ogive
	jmp	8f
7:	call	*ohook(%rip)
8:	cmpl	%r13d, %ebx
	je	9f
	movl	NX(%rbp,%rbx), %ebx
	jmp	5b
9:	OUT
/* what the jump rbx gives, its copy r12 gives to the copies */
ogive:
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	leaq	oM(%rip), %r14
	movl	MV(%rbp,%rbx), %r13d
1:	testl	%r13d, %r13d
	je	2f
	movl	4(%r14,%r13), %eax
	call	omapv
	movl	%eax, (%rsp)
	movl	(%r14,%r13), %eax
	call	omapv
	movl	%eax, %esi
	movl	(%rsp), %edx
	movl	%r12d, %edi
	call	omove
	movl	8(%r14,%r13), %r13d
	jmp	1b
2:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	ret

/* a loop more, of the label edi to the step esi */
oloops:	movslq	olsn(%rip), %rax
	cmpl	$1020, %eax
	jae	ono
	incl	olsn(%rip)
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	%edi, (%rcx,%rax)
	movl	%esi, 4(%rcx,%rax)
	ret

/* what the phi esi gets from the jump edi > eax, 0 nothing */
ogets:	leaq	oV(%rip), %rcx
	movl	MV(%rcx,%rdi), %ecx
	leaq	oM(%rip), %rdx
1:	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	2f
	movl	4(%rdx,%rcx), %eax
	cmpl	%esi, (%rdx,%rcx)
	je	2f
	movl	8(%rdx,%rcx), %ecx
	jmp	1b
2:	ret

	.bss
	.balign	4
ouL:	.skip	4				/* the loop: its label, the jump to it, the last one back, the step after that one, its end */
ouJ0:	.skip	4
ouB:	.skip	4
ouX:	.skip	4
ouE:	.skip	4
oui:	.skip	4				/* its index, how many (the index is below it), and 1 less */
oun1:	.skip	4
ouF:	.skip	4				/* its first step that is no phi */
ouN:	.skip	4				/* the new loop: its label, the jump back */
ouNB:	.skip	4
ouW:	.skip	4				/* the loop inside: its label, the jump to it, the last step before the label where all its ways go, that label */
ouWJ:	.skip	4
ouWE:	.skip	4
ouK:	.skip	4
	.text

/* a loop that counts: `label phis ... br index+1 < n label; jmp out; end`. edi where it begins > eax 1 it is one, and what is said above is known. The steps
 * from it to the jump out are marked with 1 */
oucount:
	IN
	leaq	oV(%rip), %rbp
	movl	%edi, %ebx
0:	cmpb	$O_LABEL, (%rbp,%rbx)		/* what goes before it is before it */
	je	1f
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	jne	0b
	jmp	8f
1:	movl	%ebx, ouL(%rip)
	leaq	oIn(%rip), %rdi
	xorl	%eax, %eax
	movl	$OMAX/8, %ecx
	rep stosq
	movl	$64, %eax			/* the jump to it comes right before */
1:	movl	%eax, %ecx
	movl	NX(%rbp,%rcx), %eax
	testl	%eax, %eax
	je	8f
	cmpl	%ebx, %eax
	jne	1b
	cmpb	$O_JMP, (%rbp,%rcx)
	jne	8f
	cmpl	%ebx, IM(%rbp,%rcx)
	jne	8f
	movl	%ecx, ouJ0(%rip)
	leaq	oIn(%rip), %r14
	movl	$0, ouF(%rip)
	movl	%ebx, %r12d
2:	movl	%r12d, %eax
	shrl	$6, %eax
	movb	$1, (%r14,%rax)
	movzbl	(%rbp,%r12), %ecx
	cmpl	$O_BR, %ecx
	jne	3f
	cmpl	%ebx, IM(%rbp,%r12)
	je	4f
3:	movl	NX(%rbp,%r12), %r12d
	testl	%r12d, %r12d
	je	8f
	cmpl	$0, ouF(%rip)
	jne	2b
	cmpb	$O_PHI, (%rbp,%r12)
	je	2b
	movl	%r12d, ouF(%rip)
	jmp	2b
4:	movl	%r12d, ouB(%rip)
	cmpb	$12, CC(%rbp,%r12)
	jne	8f
	testb	$F_FLO, FL(%rbp,%r12)
	jne	8f
	movl	NX(%rbp,%r12), %eax
	cmpb	$O_JMP, (%rbp,%rax)
	jne	8f
	movl	%eax, ouX(%rip)
	movl	%eax, %ecx
	shrl	$6, %ecx
	movb	$1, (%r14,%rcx)
	movl	NX(%rbp,%rax), %eax
	cmpb	$O_END, (%rbp,%rax)
	jne	8f
	movl	%eax, ouE(%rip)
	movl	A(%rbp,%r12), %eax
	cmpb	$O_ADD, (%rbp,%rax)
	jne	8f
	testb	$F_TRAP, FL(%rbp,%rax)
	jne	8f
	movl	B(%rbp,%rax), %ecx
	cmpb	$O_CONST, (%rbp,%rcx)
	jne	8f
	cmpq	$1, IM(%rbp,%rcx)
	jne	8f
	movl	A(%rbp,%rax), %esi
	cmpb	$O_PHI, (%rbp,%rsi)
	jne	8f
	movl	%esi, oui(%rip)
	movl	%eax, %r13d
	movl	%r12d, %edi
	call	ogets
	cmpl	%r13d, %eax
	jne	8f
	movl	B(%rbp,%r12), %eax		/* n is from before */
	movl	%eax, %ecx
	shrl	$6, %ecx
	cmpb	$0, (%r14,%rcx)
	jne	8f
	movl	oui(%rip), %esi
	movl	ouJ0(%rip), %edi
	call	ogets
	testl	%eax, %eax
	je	8f
	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	OUT

/* n-1, before the loop, and the question whether there are two left: if so to the new label. ocur is after it */
ouguard:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %eax			/* before the jump */
1:	movl	%eax, %ecx
	movl	NX(%rbp,%rcx), %eax
	cmpl	ouJ0(%rip), %eax
	jne	1b
	movl	%ecx, ocur(%rip)
	movl	ouB(%rip), %ebx
	movl	B(%rbp,%rbx), %r12d
	cmpb	$O_CONST, (%rbp,%r12)
	jne	2f
	movq	IM(%rbp,%r12), %rdi
	movslq	ouTm(%rip), %rax
	subq	%rax, %rdi
	call	oconst
	jmp	3f
2:	movslq	ouTm(%rip), %rdi
	negq	%rdi
	call	oconst
	movl	%eax, %edx
	movl	%r12d, %esi
	movl	$O_ADD, %edi
	call	onew
	movq	LO(%rbp,%r12), %rdx
	movslq	ouTm(%rip), %rcx
	subq	%rcx, %rdx
	jno	21f
	addq	%rcx, %rdx
21:	movq	%rdx, LO(%rbp,%rax)
	movq	HI(%rbp,%r12), %rdx
	subq	%rcx, %rdx
	movq	%rdx, HI(%rbp,%rax)
	call	oins
3:	movl	%eax, oun1(%rip)
	movl	$O_LABEL|1<<24, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, ouN(%rip)
	movl	ouJ0(%rip), %edi
	movl	oui(%rip), %esi
	call	ogets
	movl	%eax, %esi
	movl	oun1(%rip), %edx
	movl	$O_BR|12<<24, %edi
	call	onew
	movl	$0, MV(%rbp,%rax)
	movl	ouN(%rip), %ecx
	movl	%ecx, IM(%rbp,%rax)
	movl	%eax, %r12d
	call	oins
	movl	ouJ0(%rip), %eax		/* when it is not so, as always */
	movl	%eax, ocur(%rip)
	movl	ouN(%rip), %eax
	call	oins
	movl	ouL(%rip), %ebx			/* its phis */
4:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	5f
	movl	%ebx, %edi
	movl	$1, %esi
	call	ocopy
	movl	$0, MV(%rbp,%rax)
	movl	%eax, %r13d
	movl	ouJ0(%rip), %edi
	movl	%ebx, %esi
	call	ogets
	movl	%eax, %edx
	movl	%r13d, %esi
	movl	%r12d, %edi
	call	omove
	jmp	4b
5:	OUT

/* the end of the new loop: back to it when there are two more; if not, to the old one when there is one; and out. The map says what each phi is now
 * in oMp (what it gets), and the values of the last time are those of omap */
ouend:
	IN
	leaq	oV(%rip), %rbp
	movl	ouB(%rip), %ebx
	movl	A(%rbp,%rbx), %eax
	call	omapv
	movl	%eax, %r14d
	movl	%eax, %esi
	movl	oun1(%rip), %edx
	movl	$O_BR|12<<24, %edi
	call	onew
	movl	$0, MV(%rbp,%rax)
	movl	ouN(%rip), %ecx
	movl	%ecx, IM(%rbp,%rax)
	movl	%eax, %r12d
	call	oins
	movl	ouL(%rip), %r13d
1:	movl	NX(%rbp,%r13), %r13d
	cmpb	$O_PHI, (%rbp,%r13)
	jne	2f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	ogets
	call	omapv
	movl	%eax, %edx
	movl	%r13d, %eax
	shrl	$6, %eax
	leaq	oMp(%rip), %rcx
	movl	(%rcx,%rax,4), %esi
	movl	%r12d, %edi
	call	omove
	jmp	1b
2:	movl	$O_LABEL, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r15d
	movl	$O_JMP, %edi
	call	oins0
	movl	%r15d, IM(%rbp,%rax)
	movl	$O_END, %edi
	call	oins0
	movl	%eax, %esi
	movl	ouN(%rip), %edi
	call	oloops
	movl	%r15d, %eax
	call	oins
	movl	%r14d, %esi
	movl	B(%rbp,%rbx), %edx
	movl	$O_BR|12<<24, %edi
	call	onew
	movl	$0, MV(%rbp,%rax)
	movl	ouL(%rip), %ecx
	movl	%ecx, IM(%rbp,%rax)
	movl	%eax, %r12d
	call	oins
	movl	ouL(%rip), %r13d
3:	movl	NX(%rbp,%r13), %r13d
	cmpb	$O_PHI, (%rbp,%r13)
	jne	4f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	ogets
	call	omapv
	movl	%eax, %edx
	movl	%r13d, %esi
	movl	%r12d, %edi
	call	omove
	jmp	3b
4:	movl	ouX(%rip), %ebx			/* and out, with what the old one says */
	movl	$O_JMP, %edi
	call	oins0
	movl	%eax, %r12d
	movl	IM(%rbp,%rbx), %ecx
	movl	%ecx, IM(%rbp,%rax)
	leaq	oM(%rip), %r14
	movl	MV(%rbp,%rbx), %r13d
5:	testl	%r13d, %r13d
	je	6f
	movl	4(%r14,%r13), %eax
	call	omapv
	movl	%eax, %edx
	movl	(%r14,%r13), %esi
	movl	%r12d, %edi
	call	omove
	movl	8(%r14,%r13), %r13d
	jmp	5b
6:	movl	$1, olev(%rip)
	movl	IM(%rbp,%rbx), %eax
	movl	%eax, oxit(%rip)
	leaq	ougive(%rip), %rax
	movq	%rax, ohook(%rip)
	movl	%r12d, %edi
	call	ouafter
	OUT
/* the phi r13 for ebx: from the old loop and from the new one */
ougive:
	movl	ouX(%rip), %edi
	movl	%r13d, %esi
	movl	%ebx, %edx
	call	omove
	movl	%ebx, %eax
	call	omapv
	movl	%eax, %edx
	movl	%r13d, %esi
	movl	ouXn(%rip), %edi
	call	omove
	ret

/* who reads after the loop what the loop made, gets it from either: the jump edi comes from the new one, with omap */
ouafter:
	IN
	leaq	oV(%rip), %rbp
	movl	%edi, ouXn(%rip)
	pushq	omap(%rip)
	pushq	omap(%rip)
	leaq	oMr(%rip), %rax
	movq	%rax, omap(%rip)
	call	omap0
	popq	omap(%rip)
	popq	omap(%rip)
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	2f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	movb	olev(%rip), %r8b
	cmpb	%r8b, (%rcx,%rax)
	jae	1b
	cmpl	on0(%rip), %ebx			/* not in what was made now */
	jae	1b
	movl	%ebx, %edi
	leaq	3f(%rip), %rsi
	call	oeach
	jmp	1b
2:	leaq	oM(%rip), %r14			/* and what is given to others */
	movl	$20, %r13d
21:	cmpl	omn(%rip), %r13d
	jae	29f
	movl	16(%r14,%r13), %eax
	cmpl	on0(%rip), %eax
	jae	22f
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	movb	olev(%rip), %r8b
	cmpb	%r8b, (%rcx,%rax)
	jae	22f
	movl	4(%r14,%r13), %eax
	call	3f
	testl	%edx, %edx
	je	22f
	movl	%edx, 4(%r14,%r13)
22:	addl	$20, %r13d
	jmp	21b
29:	movl	$64, %ebx			/* now those that read */
4:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	movb	olev(%rip), %r8b
	cmpb	%r8b, (%rcx,%rax)
	jae	4b
	cmpl	on0(%rip), %ebx
	jae	4b
	leaq	A(%rbp,%rbx), %rdi
	call	5f
	leaq	B(%rbp,%rbx), %rdi
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_CALL, %ecx
	je	41f
	cmpl	$O_TAIL, %ecx
	je	41f
	cmpl	$O_OUT, %ecx
	je	42f
	call	5f
	leaq	IM(%rbp,%rbx), %rdi
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_FMA, %ecx
	je	43f
	cmpl	$O_STORE, %ecx
	je	43f
	cmpl	$O_SUM, %ecx
	je	43f
	cmpl	$O_PUSH, %ecx
	je	43f
	cmpl	$O_CODE, %ecx
	je	43f
	cmpl	$O_APP, %ecx
	je	431f
	cmpl	$O_SEL, %ecx
	je	44f
	cmpl	$O_MORE, %ecx
	jne	4b
44:	movl	IM(%rbp,%rbx), %r13d
	leaq	A(%rbp,%r13), %rdi
	call	5f
	leaq	B(%rbp,%r13), %rdi
43:	call	5f
	jmp	4b
431:	call	5f
	leaq	IM+4(%rbp,%rbx), %rdi
	jmp	43b
41:	movl	$1, %r15d
	jmp	45f
42:	movl	$2, %r15d
45:	xorl	%r13d, %r13d
46:	cmpl	B(%rbp,%rbx), %r13d
	jge	4b
	movl	A(%rbp,%rbx), %eax
	addl	%r13d, %eax
	leaq	oA(%rip), %rdi
	leaq	(%rdi,%rax,4), %rdi
	call	5f
	addl	%r15d, %r13d
	jmp	46b
5:	movl	(%rdi), %eax			/* the one at rdi */
	shrl	$6, %eax
	cmpl	$OMAX, %eax
	jae	51f
	leaq	oMr(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	testl	%eax, %eax
	je	51f
	movl	%eax, (%rdi)
51:	ret
9:	OUT
/* eax is read after the loop: is it of the loop? Then it gets a phi where the loop ends > edx, 0 it is not (oMr says which) */
3:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%eax, %ebx
	shrl	$6, %eax
	xorl	%edx, %edx
	leaq	oIn(%rip), %rcx
	movb	olev(%rip), %r8b
	cmpb	%r8b, (%rcx,%rax)
	jb	39f
	leaq	oMr(%rip), %rcx
	movl	(%rcx,%rax,4), %edx
	testl	%edx, %edx
	jne	39f
	movl	%ebx, %r12d
	leaq	oV(%rip), %r8
	movzbl	TY(%r8,%rbx), %edi
	shll	$8, %edi
	orl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r13d
	leaq	oV(%rip), %r8
	movl	$0, MV(%r8,%r13)
	movq	LO(%r8,%rbx), %rcx
	movq	%rcx, LO(%r8,%r13)
	movq	HI(%r8,%rbx), %rcx
	movq	%rcx, HI(%r8,%r13)
	movl	oxit(%rip), %ecx		/* after the label */
	movl	NX(%r8,%rcx), %edx
	movl	%edx, NX(%r8,%r13)
	movl	%r13d, NX(%r8,%rcx)
	cmpl	%ecx, otail(%rip)
	jne	31f
	movl	%r13d, otail(%rip)
31:	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oMr(%rip), %rcx
	movl	%r13d, (%rcx,%rax,4)
	call	*ohook(%rip)
	movl	%r13d, %edx
39:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	.bss
olev:	.skip	4				/* what is of the loop: marked with this or more */
on0:	.skip	4				/* the first step that is new */
ouXn:	.skip	4				/* the jump out of the new loop */
	.text

/* Loops that divide Floats, one after another: two divisions at a time take as long as one. What is added stays in its order, so the
 * answer is the same to the last bit */
ounroll:
	IN	24
	movl	olsn(%rip), %eax
	movl	%eax, (%rsp)
	movl	$-1, 4(%rsp)
	leaq	oV(%rip), %rbp
.Lun_next:
	incl	4(%rsp)
	movslq	4(%rsp), %rax
	cmpl	(%rsp), %eax
	jge	.Lun_out
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	(%rcx,%rax), %edi
	call	ovok
	testl	%eax, %eax
	jne	.Lun_next
	movslq	4(%rsp), %rax
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	(%rcx,%rax), %edi
	call	oucount
	testl	%eax, %eax
	je	.Lun_next
	movl	ouF(%rip), %ebx			/* what is in it */
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	movl	$1, ouTm(%rip)
1:	cmpl	ouB(%rip), %ebx
	je	3f
	incl	%r12d
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_JMP, %ecx
	jne	11f
	movl	NX(%rbp,%rbx), %eax
	cmpl	%eax, IM(%rbp,%rbx)
	jne	.Lun_next
	cmpl	$0, MV(%rbp,%rbx)
	jne	.Lun_next
	cmpb	$0, CC(%rbp,%rax)
	jne	.Lun_next
	movl	%eax, %ebx
	jmp	2f
11:	cmpl	$O_APP, %ecx			/* a text that gets some letters more: those of some rounds at once (ojoinapp) */
	jne	110f
	movzbl	CC(%rbp,%rbx), %ecx
	cmpl	$3, %ecx
	ja	.Lun_next
	cmpl	$1, ouTm(%rip)			/* only one, and nothing else that asks for it */
	jne	.Lun_next
	testl	%r13d, %r13d
	jne	.Lun_next
	movl	$14, ouTm(%rip)			/* so many rounds more: 31 letters at most */
	cmpl	$3, %ecx
	jne	111f
	movl	$9, ouTm(%rip)
111:
	incl	%r13d
	jmp	2f
110:	call	ocan
	jne	.Lun_next
	cmpl	$O_AND, %ecx
	jne	12f
	call	oleapq
	testl	%eax, %eax
	je	2f
	movl	$3, ouTm(%rip)
	incl	%r13d
	jmp	2f
12:	cmpl	$O_FDIV, %ecx
	jne	2f
	movl	%ebx, %edi
	call	ofeeds
	testl	%eax, %eax
	jne	2f
	incl	%r13d
2:	movl	NX(%rbp,%rbx), %ebx
	jmp	1b
3:	testl	%r13d, %r13d
	je	.Lun_next
	cmpl	$40, %r12d
	ja	.Lun_next
	cmpl	$64*(OMAX-400), on(%rip)
	jae	.Lun_next
	cmpl	$9, ouTm(%rip)
	jb	30f
	cmpl	$10, %r12d
	jbe	30f
	movl	$7, ouTm(%rip)
	cmpl	$20, %r12d
	ja	.Lun_next
30:	cmpl	$1, ouTm(%rip)
	je	31f
	movl	ouJ0(%rip), %edi		/* the end less three is a number: the index begins above -2^62 */
	movl	oui(%rip), %esi
	call	ogets
	movabsq	$-1<<62, %rcx
	cmpq	%rcx, LO(%rbp,%rax)
	jl	.Lun_next
31:
	movl	on(%rip), %eax
	movl	%eax, on0(%rip)
	leaq	oMb(%rip), %rax
	movq	%rax, omap(%rip)
	call	omap0
	leaq	oMa(%rip), %rax
	movq	%rax, omap(%rip)
	call	omap0
	call	ouguard
	call	ophis
	call	9f				/* once */
	movl	ouTm(%rip), %r12d		/* and each other time the phis are what they got */
40:	movq	omap(%rip), %r14
	leaq	oMa(%rip), %r15
	leaq	oMb(%rip), %rax
	cmpq	%rax, %r14
	cmovneq	%rax, %r15
	movq	%r15, omap(%rip)
	call	omap0
	movl	ouL(%rip), %ebx
4:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	5f
	movl	ouB(%rip), %edi
	movl	%ebx, %esi
	call	ogets
	movq	%r14, omap(%rip)
	call	omapv
	movl	%ebx, %ecx
	shrl	$6, %ecx
	movl	%eax, (%r15,%rcx,4)
	jmp	4b
5:	movq	%r15, omap(%rip)
	call	9f
	decl	%r12d
	jne	40b
	call	ouend
	cmpl	$1, ouTm(%rip)
	je	56f
	call	oleap
	jmp	.Lun_next
56:	movl	ouF(%rip), %ebx			/* two divisions, one */
6:	cmpl	ouB(%rip), %ebx
	je	.Lun_next
	cmpb	$O_FDIV, (%rbp,%rbx)
	jne	7f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oMa(%rip), %rcx
	movl	(%rcx,%rax,4), %edi
	leaq	oMb(%rip), %rcx
	movl	(%rcx,%rax,4), %esi
	call	otwo
7:	movl	NX(%rbp,%rbx), %ebx
	jmp	6b
.Lun_out:
	OUT	24
9:	movl	ouF(%rip), %ebx			/* the steps, a copy */
91:	cmpl	ouB(%rip), %ebx
	je	93f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_JMP, %ecx
	je	92f
	cmpl	$O_LABEL, %ecx
	je	92f
	movl	%ebx, %edi
	movl	$1, %esi
	call	ocopy
92:	movl	NX(%rbp,%rbx), %ebx
	jmp	91b
93:	ret
	.set	APPS, 0x80			/* so many letters, and that, 31 at most (CC of O_APP): their place has 32 bits, and 32 bytes */
/* A text that gets some letters, and then some more: all of them at once, when they are 31 at most and nobody looks in between */
ojoinapp:
	IN
	leaq	oV(%rip), %rbp
	xorl	%r12d, %r12d			/* the one before, and the step before it */
	xorl	%r13d, %r13d
	movl	$64, %ebx
1:	movl	%ebx, %r14d
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_APP, %ecx
	je	3f
	testl	%r12d, %r12d
	je	1b
	cmpl	$O_ADD, %ecx			/* only numbers, that are not how long it is */
	jb	2f
	cmpl	$O_MUL, %ecx
	ja	2f
	testb	$F_TRAP, FL(%rbp,%rbx)
	jne	2f
	movl	IM(%rbp,%r12), %eax
	cmpl	%eax, A(%rbp,%rbx)
	je	2f
	cmpl	%eax, B(%rbp,%rbx)
	je	2f
	cmpl	%r12d, A(%rbp,%rbx)
	je	2f
	cmpl	%r12d, B(%rbp,%rbx)
	jne	1b
2:	xorl	%r12d, %r12d
	jmp	1b
3:	movzbl	CC(%rbp,%rbx), %r15d
	cmpl	$7, %r15d
	jbe	30f
	btrl	$7, %r15d
	jnc	2b
30:
	testl	%r12d, %r12d
	je	5f
	movl	A(%rbp,%rbx), %eax
	cmpl	%eax, A(%rbp,%r12)
	jne	5f
	movl	IM(%rbp,%rbx), %eax
	cmpl	%eax, IM(%rbp,%r12)
	jne	5f
	movzbl	CC(%rbp,%r12), %ecx
	andl	$~APPS, %ecx
	leal	(%rcx,%r15), %eax
	cmpl	$31, %eax
	ja	5f
	movl	$32, %edi
	call	jalloc
	movzbl	CC(%rbp,%r12), %ecx
	andl	$~APPS, %ecx
	leal	(%rcx,%r15), %esi
	cmpl	$7, %esi
	jbe	40f
	movq	%rax, %rsi
	shrq	$31, %rsi
	jne	5f
40:	movq	HI(%rbp,%r12), %rsi		/* both, one after the other */
	xorl	%edx, %edx
41:	movb	(%rsi,%rdx), %r8b
	movb	%r8b, (%rax,%rdx)
	incl	%edx
	cmpl	%ecx, %edx
	jb	41b
	movq	HI(%rbp,%rbx), %rsi
	addl	%ecx, %r15d
42:	movb	(%rsi), %r8b
	incq	%rsi
	movb	%r8b, (%rax,%rdx)
	incl	%edx
	cmpl	%r15d, %edx
	jb	42b
	movb	$0, (%rax,%rdx)
	movq	%rax, HI(%rbp,%rbx)
	cmpl	$7, %r15d
	jbe	43f
	orl	$APPS, %r15d
43:	movb	%r15b, CC(%rbp,%rbx)
	movl	NX(%rbp,%r12), %eax		/* the first one leaves the list */
	movl	%eax, NX(%rbp,%r13)
	movb	$0, (%rbp,%r12)
	cmpl	%r12d, %r14d
	jne	5f
	movl	%r13d, %r14d
5:	movl	%ebx, %r12d
	movl	%r14d, %r13d
	jmp	1b
9:	OUT

/* is the step rbx, an AND of the loop, what x is after x=(x*a+c) of so many bits, 31 at most? > eax 1 */
oleapq:
	xorl	%eax, %eax
	movl	%ebx, %edi
	call	oleap1
	jc	9f
	movl	A(%rbp,%rsi), %esi		/* x */
	cmpb	$O_PHI, (%rbp,%rsi)
	jne	8f
	movl	ouB(%rip), %edi
	call	ogets
	cmpl	%ebx, %eax
	jne	8f
	movl	$1, %eax
	ret
8:	xorl	%eax, %eax
9:	ret
/* the step edi: is it (x*a+c) of so many bits? > CF no; rsi the product, r8 a, r9 c, r10 the mask, r11d the sum or 0 */
oleap1:
	cmpb	$O_AND, (%rbp,%rdi)
	jne	8f
	movl	B(%rbp,%rdi), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	8f
	movq	IM(%rbp,%rax), %r10
	movq	%r10, %rax
	shrq	$31, %rax
	jne	8f
	leaq	1(%r10), %rax
	testq	%rax, %r10
	jne	8f
	xorl	%r9d, %r9d
	xorl	%r11d, %r11d
	movl	A(%rbp,%rdi), %esi
	cmpb	$O_ADD, (%rbp,%rsi)
	jne	1f
	movl	%esi, %r11d
	movl	B(%rbp,%rsi), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	8f
	movq	IM(%rbp,%rax), %r9
	movq	%r9, %rax
	shrq	$31, %rax
	jne	8f
	movl	A(%rbp,%rsi), %esi
1:	cmpb	$O_MUL, (%rbp,%rsi)
	jne	8f
	movl	B(%rbp,%rsi), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	8f
	movq	IM(%rbp,%rax), %r8
	movq	%r8, %rax
	shrq	$31, %rax
	jne	8f
	cmpq	$1, %r8
	jbe	8f
	clc
	ret
8:	stc
	ret
/* x=(x*a+c) of so many bits, time after time: each one from the first x and not from the one before, so that nobody waits. (x*a+c)*b+d is x*(a*b)+(c*b+d),
 * and of so many bits it does not matter whether they went over */
oleap:
	IN	56
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	%ebx, %r12d			/* the step before it */
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movl	%ebx, %edi
	call	oleap1
	jc	1b
	movl	%esi, (%rsp)
	movl	%r11d, 4(%rsp)
	movq	%r8, 8(%rsp)
	movq	%r9, 16(%rsp)
	movq	%r10, 24(%rsp)
	movl	A(%rbp,%rsi), %edi
	call	oleap1				/* of another one of them? */
	jc	1b
	cmpq	24(%rsp), %r10
	jne	1b
	movl	A(%rbp,%rsi), %r14d
	movq	8(%rsp), %rax
	imulq	%rax, %r9
	addq	16(%rsp), %r9
	andq	%r10, %r9
	movq	%r9, 40(%rsp)
	imulq	%rax, %r8
	andq	%r10, %r8
	cmpq	$1, %r8
	jbe	1b
	movq	%r8, 32(%rsp)
	movl	(%rsp), %eax			/* what it was does not go over: both are below 2^31 */
	andb	$~F_TRAP, FL(%rbp,%rax)
	movl	4(%rsp), %eax
	testl	%eax, %eax
	je	2f
	andb	$~F_TRAP, FL(%rbp,%rax)
2:	movl	%r12d, ocur(%rip)
	movq	32(%rsp), %rdi
	call	oconst
	movl	%eax, %edx
	movl	%r14d, %esi
	movl	$O_MUL, %edi
	call	onew
	call	oins
	movl	%eax, %r15d
	movq	40(%rsp), %rdi
	testq	%rdi, %rdi
	je	3f
	call	oconst
	movl	%eax, %edx
	movl	%r15d, %esi
	movl	$O_ADD, %edi
	call	onew
	call	oins
	movl	%eax, %r15d
3:	movl	%r15d, A(%rbp,%rbx)
	jmp	1b
9:	OUT	56
	.bss
	.balign	4
ouTm:	.skip	4				/* how many times more it is written: 1, or 3 */
	.text
/* the phis of the new loop, for ouend */
ophis:	leaq	oMa(%rip), %rsi
	leaq	oMp(%rip), %rdi
	movl	$OMAX/2, %ecx
	rep movsq
	ret

/* does the step edi of the loop need what it was itself the time before? > eax */
ofeeds:
	IN
	leaq	oV(%rip), %rbp
	movl	%edi, %r12d
	movl	$0, opn(%rip)
	movl	$60, %r15d			/* so many at most: then we say yes */
	movl	A(%rbp,%r12), %eax
	call	8f
	movl	B(%rbp,%r12), %eax
	call	8f
	xorl	%ebx, %ebx
1:	xorl	%eax, %eax
	cmpl	opn(%rip), %ebx
	jge	9f
	leaq	oWk(%rip), %rcx
	movl	(%rcx,%rbx,4), %r13d
	incl	%ebx
	movl	$1, %eax
	cmpl	%r12d, %r13d
	je	9f
	decl	%r15d
	js	9f
	cmpb	$O_PHI, (%rbp,%r13)
	jne	2f
	movl	ouB(%rip), %edi
	movl	%r13d, %esi
	call	ogets
	call	8f
	jmp	1b
2:	movl	A(%rbp,%r13), %eax
	call	8f
	movl	B(%rbp,%r13), %eax
	call	8f
	movzbl	(%rbp,%r13), %ecx
	cmpl	$O_SEL, %ecx
	je	3f
	cmpl	$O_MORE, %ecx
	jne	1b
3:	movl	IM(%rbp,%r13), %r13d
	jmp	2b
9:	OUT
8:	testl	%eax, %eax			/* eax to those to look at, when it is of the loop */
	je	82f
	movl	%eax, %ecx
	shrl	$6, %ecx
	leaq	oIn(%rip), %rdx
	cmpb	$0, (%rdx,%rcx)
	je	82f
	leaq	oWk(%rip), %rdx
	movslq	opn(%rip), %rcx
81:	decl	%ecx
	js	83f
	cmpl	%eax, (%rdx,%rcx,4)
	jne	81b
82:	ret
83:	movslq	opn(%rip), %rcx
	incl	opn(%rip)
	movl	%eax, (%rdx,%rcx,4)
	ret

/* the divisions edi and, later, esi, at once: what the second one needs goes before the first one */
otwo:
	IN	24
	leaq	oV(%rip), %rbp
	movl	%edi, %r12d
	movl	%esi, %r13d
	leaq	oWk(%rip), %r14			/* those between them */
	xorl	%r15d, %r15d
	movl	%r12d, %eax
1:	movl	NX(%rbp,%rax), %eax
	cmpl	%r13d, %eax
	je	2f
	movl	%eax, (%r14,%r15,4)
	incl	%r15d
	cmpl	$200, %r15d
	jb	1b
	jmp	9f
2:	leaq	200*4(%r14), %rbx		/* and those that are needed */
	movl	A(%rbp,%r13), %eax
	movl	%eax, (%rbx)
	movl	B(%rbp,%r13), %eax
	movl	%eax, 4(%rbx)
	movl	$2, (%rsp)
	movl	%r15d, %ecx
3:	decl	%ecx
	js	5f
	movl	(%r14,%rcx,4), %eax
	movl	(%rsp), %edx
31:	decl	%edx
	js	32f
	cmpl	%eax, (%rbx,%rdx,4)
	jne	31b
	testb	$F_TRAP, FL(%rbp,%rax)
	jne	9f
	cmpb	$O_SEL, (%rbp,%rax)
	je	9f
	cmpb	$O_MORE, (%rbp,%rax)
	je	9f
	movslq	(%rsp), %rdx
	movl	A(%rbp,%rax), %esi
	movl	%esi, (%rbx,%rdx,4)
	movl	B(%rbp,%rax), %esi
	movl	%esi, 4(%rbx,%rdx,4)
	addl	$2, (%rsp)
	jmp	3b
32:	movl	$0, (%r14,%rcx,4)
	jmp	3b
5:	movl	(%rsp), %edx			/* not the first one itself */
51:	decl	%edx
	js	6f
	cmpl	%r12d, (%rbx,%rdx,4)
	jne	51b
	jmp	9f
6:	movl	$64, %eax			/* who comes before the first one */
61:	movl	%eax, %ecx
	movl	NX(%rbp,%rcx), %eax
	cmpl	%r12d, %eax
	jne	61b
	movl	%ecx, 4(%rsp)
	xorl	%ebx, %ebx
7:	cmpl	%r15d, %ebx
	jge	8f
	movl	(%r14,%rbx,4), %edi
	incl	%ebx
	testl	%edi, %edi
	je	7b
	call	ounlink
	movl	4(%rsp), %ecx
	movl	NX(%rbp,%rcx), %eax
	movl	%eax, NX(%rbp,%rdi)
	movl	%edi, NX(%rbp,%rcx)
	movl	%edi, 4(%rsp)
	jmp	7b
8:	movl	A(%rbp,%r13), %eax
	movl	%eax, IM(%rbp,%r12)
	movl	B(%rbp,%r13), %eax
	movl	%eax, IM+4(%rbp,%r12)
	movb	$O_DIV2, (%rbp,%r12)
	movl	%r13d, %edi
	call	ounlink
	movl	NX(%rbp,%r12), %eax
	movl	%eax, NX(%rbp,%r13)
	movl	%r13d, NX(%rbp,%r12)
	movb	$O_HIGH, (%rbp,%r13)
	movl	%r12d, A(%rbp,%r13)
	movl	$0, B(%rbp,%r13)
9:	OUT	24
ounlink:					/* the step edi out of the list */
	movl	$64, %eax
1:	movl	%eax, %ecx
	movl	NX(%rbp,%rcx), %eax
	cmpl	%edi, %eax
	jne	1b
	movl	NX(%rbp,%rdi), %eax
	movl	%eax, NX(%rbp,%rcx)
	ret

/* ---- two rounds of the loop outside at a time, when the one inside waits for itself ------------------------------------------------------ */

	.pushsection .bss.zz,"aw",@nobits
oPo:	.skip	4*OMAX				/* where each step is in the list */
oNa:	.skip	4*OMAX				/* what each phi of the loop inside is the next time, in the first of both */
oNe:	.skip	OMAX				/* 1 it is needed to begin the next round  2 a phi of the loop outside that is */
	.popsection
	.bss
	.balign	4
ojW:	.skip	4				/* the loop inside: its label, the jump to it, its last step, the label where all its ways go, that go back */
ojJ:	.skip	4
ojE:	.skip	4
ojK:	.skip	4
ojB:	.skip	4
ojH:	.skip	4				/* which copy: 0 first of both  1 the second one  2 it alone, the first one ended  3 the first one alone */
ojW2:	.skip	4				/* the loop of both */
ojC:	.skip	4				/* where the second one begins in it */
ojPa:	.skip	4				/* where the second one ended first, and where the first one did; and where both did */
ojPb:	.skip	4
ojJJ:	.skip	4
ojT:	.skip	4				/* the loop of one alone */
	.text

/* what the K phi eax is at the place edx (0 ojPa 1 ojPb 2 3 ojJJ of the first, of the second) > eax: in tables of its own */
	.pushsection .bss.zz,"aw",@nobits
oKv:	.skip	16*OMAX
ocodeat: .skip	4*4096				/* for the ends of O_CODE: registers of the text << 8, and which byte */
	.popsection
okv:	shrl	$6, %eax
	shll	$4, %eax
	leaq	oKv(%rip), %rcx
	addq	%rax, %rcx
	movl	(%rcx,%rdx,4), %eax
	ret

ojam:
	IN	24
	movl	olsn(%rip), %eax
	movl	%eax, (%rsp)
	movl	$-1, 4(%rsp)
	leaq	oV(%rip), %rbp
.Loj_next:
	incl	4(%rsp)
	movslq	4(%rsp), %rax
	cmpl	(%rsp), %eax
	jge	.Loj_out
	cmpl	$64*(OMAX-900), on(%rip)
	jae	.Loj_out
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	(%rcx,%rax), %edi
	call	oucount
	testl	%eax, %eax
	je	.Loj_next
	call	ojfind
	testl	%eax, %eax
	je	.Loj_next
	call	ojdo
	jmp	.Loj_next
.Loj_out:
	OUT	24

/* is it a loop with only one inside, that this helps? > eax */
ojfind:
	IN	24
	leaq	oV(%rip), %rbp
	leaq	oPo(%rip), %r14			/* the order */
	movl	$64, %ebx
	xorl	%ecx, %ecx
1:	movl	%ebx, %eax
	shrl	$6, %eax
	movl	%ecx, (%r14,%rax,4)
	incl	%ecx
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	jne	1b
	movl	ouF(%rip), %ebx			/* what is before the one inside */
	xorl	%r13d, %r13d
2:	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PRE, %ecx
	je	23f
	cmpl	$O_LABEL, %ecx
	jne	21f
	cmpb	$1, CC(%rbp,%rbx)
	je	3f
	jmp	23f
21:	cmpl	$O_JMP, %ecx
	je	23f
	call	ocan
	jne	8f
23:	cmpl	ouB(%rip), %ebx
	je	8f
	movl	%ebx, %r13d
	movl	NX(%rbp,%rbx), %ebx
	jmp	2b
3:	movl	%ebx, ojW(%rip)
	cmpb	$O_JMP, (%rbp,%r13)
	jne	8f
	cmpl	%ebx, IM(%rbp,%r13)
	jne	8f
	movl	%r13d, ojJ(%rip)
	/* until where: the label that no way inside goes further than */
	movl	$0, ojB(%rip)
	movl	%ebx, %r12d
	movl	%ebx, %eax
	shrl	$6, %eax
	movl	(%r14,%rax,4), %r15d
	incl	%r15d				/* the furthest */
	movl	$0, (%rsp)			/* how many steps, and what kind */
	movl	$0, 4(%rsp)
	movl	$0, 8(%rsp)
4:	movl	%ebx, %eax
	shrl	$6, %eax
	cmpl	$0, ojB(%rip)
	je	41f
	cmpl	%r15d, (%r14,%rax,4)
	je	6f
41:	leaq	oIn(%rip), %rcx
	movb	$2, (%rcx,%rax)
	incl	(%rsp)
	cmpl	ouB(%rip), %ebx
	je	8f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PRE, %ecx
	je	5f
	cmpl	$O_END, %ecx
	je	5f
	cmpl	$O_PHI, %ecx
	je	5f
	cmpl	$O_LABEL, %ecx
	jne	42f
	cmpb	$1, CC(%rbp,%rbx)
	jne	5f
	cmpl	%r12d, %ebx			/* another one */
	je	5f
	jmp	8f
42:	cmpl	$O_JMP, %ecx
	je	43f
	cmpl	$O_BR, %ecx
	je	43f
	call	ocan
	jne	8f
	testb	$F_TRAP, FL(%rbp,%rbx)
	jne	8f
	cmpl	$O_DIV, %ecx
	jne	421f
	incl	4(%rsp)
421:	cmpl	$O_FADD, %ecx
	jb	5f
	cmpl	$O_FDIV, %ecx
	ja	5f
	incl	8(%rsp)
	jmp	5f
43:	movl	IM(%rbp,%rbx), %eax
	cmpl	%r12d, %eax
	jne	44f
	cmpl	$0, ojB(%rip)			/* only one goes back */
	jne	8f
	movl	%ebx, ojB(%rip)
	jmp	5f
44:	shrl	$6, %eax
	movl	(%r14,%rax,4), %eax
	cmpl	%r15d, %eax
	cmovg	%eax, %r15d
5:	movl	%ebx, ojE(%rip)
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	jne	4b
	jmp	8f
6:	cmpb	$O_LABEL, (%rbp,%rbx)
	jne	8f
	movl	%ebx, ojK(%rip)
	cmpl	$45, (%rsp)
	ja	8f
	cmpl	$0, 4(%rsp)			/* it waits for divisions, or for Floats */
	jne	61f
	cmpl	$3, 8(%rsp)
	jb	8f
61:	cmpl	$2, 4(%rsp)
	ja	8f
	movl	$1, 8(%rsp)			/* phis, and then nothing that jumps */
7:	movl	NX(%rbp,%rbx), %ebx
	cmpl	ouB(%rip), %ebx
	je	9f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PHI, %ecx
	jne	71f
	cmpl	$0, 8(%rsp)
	je	8f
	jmp	7b
71:	movl	$0, 8(%rsp)
	cmpl	$O_JMP, %ecx
	jne	72f
	movl	NX(%rbp,%rbx), %eax
	cmpl	%eax, IM(%rbp,%rbx)
	jne	8f
	cmpl	$0, MV(%rbp,%rbx)
	jne	8f
	jmp	7b
72:	cmpl	$O_LABEL, %ecx
	jne	73f
	cmpb	$0, CC(%rbp,%rbx)
	jne	8f
	jmp	7b
73:	call	ocan
	je	7b
	cmpl	$O_BOUND, %ecx
	je	7b
8:	xorl	%eax, %eax
	jmp	99f
	/* what the next round needs to begin */
9:	call	ojcanon
	leaq	oNe(%rip), %rdi
	xorl	%eax, %eax
	movl	$OMAX/8, %ecx
	rep stosq
	movl	$0, opn(%rip)
	movl	ouF(%rip), %ebx			/* those who begin it, and the loop inside: which phis do they read? */
91:	movzbl	(%rbp,%rbx), %ecx
	movl	%ebx, %edi
	leaq	ojask(%rip), %rsi
	call	oeach
	cmpl	ojE(%rip), %ebx
	je	92f
	movl	NX(%rbp,%rbx), %ebx
	jmp	91b
92:	leaq	oM(%rip), %r12
	movl	$20, %r13d
93:	cmpl	omn(%rip), %r13d
	jae	95f
	movl	16(%r12,%r13), %eax
	cmpl	ojJ(%rip), %eax
	je	94f
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	cmpb	$2, (%rcx,%rax)
	jne	941f
94:	movl	4(%r12,%r13), %eax
	call	ojask
941:	addl	$20, %r13d
	jmp	93b
95:	movl	oui(%rip), %eax
	call	ojask
	xorl	%ebx, %ebx			/* what they get, down to what is there already */
96:	movl	$1, %eax
	cmpl	opn(%rip), %ebx
	jge	99f
	leaq	oWk(%rip), %rcx
	movl	(%rcx,%rbx,4), %r12d
	incl	%ebx
	cmpb	$O_PHI, (%rbp,%r12)
	je	97f
	testb	$F_TRAP, FL(%rbp,%r12)		/* a step of the round: not one that says errors */
	jne	8b
	movl	%r12d, %edi
	leaq	ojneed(%rip), %rsi
	movl	$0, ojbad(%rip)
	call	oeach
	cmpl	$0, ojbad(%rip)
	jne	8b
	jmp	96b
97:	movl	ouB(%rip), %edi
	movl	%r12d, %esi
	call	ogets
	movl	$0, ojbad(%rip)
	call	ojneed
	cmpl	$0, ojbad(%rip)
	jne	8b
	jmp	96b
99:	OUT	24
	.bss
ojbad:	.skip	4
	.text
/* eax is read by the next round before it can wait: a phi of the loop outside has to be known */
ojask:	movl	%eax, %ecx
	cmpb	$O_PHI, (%rbp,%rax)
	jne	9f
	shrl	$6, %ecx
	leaq	oIn(%rip), %rdx
	cmpb	$1, (%rdx,%rcx)
	jne	9f
	leaq	oNe(%rip), %rdx
	cmpb	$0, (%rdx,%rcx)
	jne	9f
	movb	$2, (%rdx,%rcx)
	movslq	opn(%rip), %rcx
	incl	opn(%rip)
	leaq	oWk(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
9:	ret
/* eax says it: it is of before the loops, or a phi of the one outside (as it is in this round), or a step that is not of the one inside */
ojneed:	cmpl	on0(%rip), %eax			/* one of where the loop inside ends, that ojcanon made */
	jae	8f
	movl	%eax, %ecx
	shrl	$6, %ecx
	leaq	oIn(%rip), %rdx
	cmpb	$0, (%rdx,%rcx)
	je	9f
	cmpb	$2, (%rdx,%rcx)
	je	8f
	cmpb	$O_PHI, (%rbp,%rax)
	jne	1f
	leaq	oPo(%rip), %rdx			/* one of where the loop inside ends is not known yet */
	movl	(%rdx,%rcx,4), %ecx
	movl	ojK(%rip), %r8d
	shrl	$6, %r8d
	cmpl	(%rdx,%r8,4), %ecx
	ja	8f
	ret
1:	leaq	oNe(%rip), %rdx
	cmpb	$0, (%rdx,%rcx)
	jne	9f
	movb	$1, (%rdx,%rcx)
	movslq	opn(%rip), %rcx
	incl	opn(%rip)
	leaq	oWk(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
9:	ret
8:	movl	$1, ojbad(%rip)
	ret

/* who reads something of the loop inside after it, reads a phi of its end from now on */
ojcanon:
	movl	$2, olev(%rip)
	movl	on(%rip), %eax
	movl	%eax, on0(%rip)
	movl	ojK(%rip), %eax
	movl	%eax, oxit(%rip)
	leaq	ojgive(%rip), %rax
	movq	%rax, ohook(%rip)
	xorl	%edi, %edi
	jmp	ouafter
/* the phi r13 for ebx: from each jump that goes to the end */
ojgive:	pushq	%r14
	pushq	%r15
	pushq	%rbx
	movl	%ebx, %r15d
	movl	%r13d, %eax			/* it is of the loop outside, that was looked at before there was one: who reads it after that loop has two ways to come */
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	movb	$1, (%rcx,%rax)
	movl	ojW(%rip), %r14d
1:	movzbl	(%rbp,%r14), %ecx
	subl	$O_BR, %ecx
	cmpl	$1, %ecx
	ja	2f
	movl	ojK(%rip), %eax
	cmpl	%eax, IM(%rbp,%r14)
	jne	2f
	movl	%r14d, %edi
	movl	%r13d, %esi
	movl	%r15d, %edx
	call	omove
2:	cmpl	ojE(%rip), %r14d
	je	3f
	movl	NX(%rbp,%r14), %r14d
	jmp	1b
3:	popq	%rbx
	popq	%r15
	popq	%r14
	ret

/* steps of the round that are not of the loop inside, a copy: from edi to before esi */
ojsteps:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
1:	cmpl	%r12d, %ebx
	je	9f
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_BOUND, %ecx
	je	11f
	cmpl	$O_AND, %ecx
	je	11f
	cmpl	$O_ELEM, %ecx
	je	11f
	cmpl	$O_SEL, %ecx
	je	11f
	cmpl	$O_MORE, %ecx
	je	11f
	cmpl	$O_ADD, %ecx
	jb	2f
	cmpl	$O_SET, %ecx
	ja	2f
11:	movl	%ebx, %eax			/* it may be there already */
	shrl	$6, %eax
	movq	omap(%rip), %rcx
	cmpl	$0, (%rcx,%rax,4)
	jne	2f
	movl	%ebx, %edi
	movl	$1, %esi
	call	ocopy
2:	movl	NX(%rbp,%rbx), %ebx
	jmp	1b
9:	OUT

/* a new label, in no list (edi its condition<<24) > eax */
ojlabel: orl	$O_LABEL, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	jmp	onew
/* the label edi, and phis for those of the end of the loop inside, in the column esi of oKv */
ojphis:
	IN
	movl	%esi, %r12d
	movl	%edi, %eax
	testl	%edi, %edi
	je	1f
	call	oins
1:	movl	ojK(%rip), %ebx
2:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	9f
	movl	%ebx, %eax
	movl	%r12d, %edx
	call	okv
	call	oins
	jmp	2b
9:	OUT

/* where the jump rbx goes in the copy ojH: r12 is the copy of it */
ojgoes:
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	movl	ojW(%rip), %eax
	cmpl	%eax, IM(%rbp,%rbx)
	jne	5f
	movl	ojH(%rip), %ecx			/* back */
	testl	%ecx, %ecx
	je	1f
	cmpl	$1, %ecx
	je	2f
	movl	ojT(%rip), %eax
	movl	%eax, IM(%rbp,%r12)
	call	ogive
	jmp	9f
1:	movl	ojC(%rip), %eax			/* the second one now. What the first one gets is kept */
	movl	%eax, IM(%rbp,%r12)
	leaq	oM(%rip), %r14
	movl	MV(%rbp,%rbx), %r13d
11:	testl	%r13d, %r13d
	je	9f
	movl	4(%r14,%r13), %eax
	call	omapv
	movl	(%r14,%r13), %ecx
	shrl	$6, %ecx
	leaq	oNa(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	movl	8(%r14,%r13), %r13d
	jmp	11b
2:	movl	ojW2(%rip), %eax
	movl	%eax, IM(%rbp,%r12)
	call	ogive
	leaq	oM(%rip), %r14
	movl	MV(%rbp,%rbx), %r13d
21:	testl	%r13d, %r13d
	je	9f
	movl	(%r14,%r13), %ecx
	shrl	$6, %ecx
	leaq	oNa(%rip), %rdx
	movl	(%rdx,%rcx,4), %edx
	leaq	oMa(%rip), %rax
	movl	(%rax,%rcx,4), %esi
	movl	%r12d, %edi
	call	omove
	movl	8(%r14,%r13), %r13d
	jmp	21b
5:	movl	ojH(%rip), %ecx			/* it ended */
	movl	ojPb(%rip), %eax
	testl	%ecx, %ecx
	je	51f
	movl	ojPa(%rip), %eax
	cmpl	$1, %ecx
	je	51f
	movl	ojJJ(%rip), %eax
51:	movl	%eax, IM(%rbp,%r12)
	leaq	oM(%rip), %r14
	movl	MV(%rbp,%rbx), %r13d
52:	testl	%r13d, %r13d
	je	9f
	movl	4(%r14,%r13), %eax
	call	omapv
	movl	%eax, (%rsp)
	movl	ojH(%rip), %ecx
	movl	(%r14,%r13), %eax
	movl	$1, %edx			/* 0: ojPb  1: ojPa  2: ojJJ, the second one  3: ojJJ, the first one */
	testl	%ecx, %ecx
	je	53f
	xorl	%edx, %edx
	cmpl	$1, %ecx
	je	53f
	movl	$3, %edx
	cmpl	$2, %ecx
	je	53f
	movl	$2, %edx
53:	call	okv
	movl	%eax, %esi
	movl	(%rsp), %edx
	movl	%r12d, %edi
	call	omove
	movl	ojH(%rip), %ecx
	cmpl	$2, %ecx
	jb	54f
	movl	(%r14,%r13), %eax		/* and that of the other one, that ended before */
	movl	$1, %edx
	je	541f
	xorl	%edx, %edx
541:	call	okv
	movl	%eax, (%rsp)
	movl	(%r14,%r13), %eax
	movl	$2, %edx
	cmpl	$2, ojH(%rip)
	je	542f
	movl	$3, %edx
542:	call	okv
	movl	%eax, %esi
	movl	(%rsp), %edx
	movl	%r12d, %edi
	call	omove
54:	movl	8(%r14,%r13), %r13d
	jmp	52b
9:	addq	$8, %rsp
	popq	%r14
	popq	%r13
	ret

/* it is done. All of the old loop stays, for the last round when they are not even */
ojdo:
	IN	24
	leaq	oV(%rip), %rbp
	movl	on(%rip), %eax
	movl	%eax, on0(%rip)
	leaq	oMb(%rip), %rax
	movq	%rax, omap(%rip)
	call	omap0
	leaq	oMa(%rip), %rax
	movq	%rax, omap(%rip)
	call	omap0
	movl	$1, ouTm(%rip)
	call	ouguard
	call	ophis
	/* the first round begins, and what the second one needs to do so */
	movl	ouF(%rip), %edi
	movl	ojJ(%rip), %esi
	call	ojsteps
	movl	ojK(%rip), %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	cmpl	ouB(%rip), %ebx
	je	2f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oNe(%rip), %rcx
	cmpb	$1, (%rcx,%rax)
	jne	1b
	movl	%ebx, %edi
	movl	$1, %esi
	call	ocopy
	jmp	1b
2:	movl	ouL(%rip), %ebx
21:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	3f
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oNe(%rip), %rax
	cmpb	$2, (%rax,%rcx)
	jne	21b
	call	ojnextv
	jmp	21b
3:	leaq	oMb(%rip), %rax
	movq	%rax, omap(%rip)
	movl	ouF(%rip), %edi
	movl	ojJ(%rip), %esi
	call	ojsteps
	/* places, and phis for what the loop inside says */
	xorl	%edi, %edi
	call	ojlabel
	movl	%eax, ojC(%rip)
	xorl	%edi, %edi
	call	ojlabel
	movl	%eax, ojPa(%rip)
	xorl	%edi, %edi
	call	ojlabel
	movl	%eax, ojPb(%rip)
	xorl	%edi, %edi
	call	ojlabel
	movl	%eax, ojJJ(%rip)
	movl	ojK(%rip), %ebx
31:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	33f
	xorl	%r12d, %r12d
32:	call	ojphi
	movl	%ebx, %ecx
	shrl	$6, %ecx
	shll	$4, %ecx
	leaq	oKv(%rip), %rdx
	addq	%rcx, %rdx
	movl	%eax, (%rdx,%r12,4)
	incl	%r12d
	cmpl	$4, %r12d
	jb	32b
	jmp	31b
33:	/* the loop of both */
	movl	$1<<24, %edi
	call	ojlabel
	movl	%eax, ojW2(%rip)
	movl	%eax, %r13d
	movl	$O_JMP, %edi
	call	oins0
	movl	%r13d, IM(%rbp,%rax)
	movl	%eax, %r12d
	movl	%r13d, %eax
	call	oins
	movl	$1, EN(%rbp,%r13)
	movl	ojW(%rip), %ebx
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMa(%rip), %rdx
	movl	%r13d, (%rdx,%rcx,4)
	leaq	oMb(%rip), %rdx
	movl	%r13d, (%rdx,%rcx,4)
4:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	5f
	.irp	m, oMa, oMb
	leaq	\m(%rip), %rax
	movq	%rax, omap(%rip)
	movl	ojJ(%rip), %edi
	movl	%ebx, %esi
	call	ogets
	call	omapv
	movl	%eax, %r14d
	call	ojphi
	movl	%eax, %r13d
	call	oins
	movl	$1, EN(%rbp,%r13)
	movl	%ebx, %eax
	movl	%r13d, %edx
	call	omapt
	movl	%r12d, %edi
	movl	%r13d, %esi
	movl	%r14d, %edx
	call	omove
	.endr
	jmp	4b
5:	leaq	ojgoes(%rip), %rax
	movq	%rax, ohook(%rip)
	leaq	oMa(%rip), %rax
	movq	%rax, omap(%rip)
	movl	$0, ojH(%rip)
	movl	ojW(%rip), %edi
	movl	ojE(%rip), %esi
	call	oclone
	movl	ojC(%rip), %eax
	call	oins
	leaq	oMb(%rip), %rax
	movq	%rax, omap(%rip)
	movl	$1, ojH(%rip)
	movl	ojW(%rip), %edi
	movl	ojE(%rip), %esi
	call	oclone
	movl	$O_END, %edi
	call	oins0
	movl	%eax, %esi
	movl	ojW2(%rip), %edi
	call	oloops
	/* the first one ended: the second one alone, from the beginning of this time */
	movl	ojPb(%rip), %edi
	movl	$1, %esi
	call	ojphis
	leaq	oMb(%rip), %rdi
	leaq	oMb(%rip), %rsi
	movl	$2, %edx
	call	ojalone
	/* the second one did: the first one alone, from the next time on */
	movl	ojPa(%rip), %edi
	xorl	%esi, %esi
	call	ojphis
	leaq	oMa(%rip), %rdi
	leaq	oNa(%rip), %rsi
	movl	$3, %edx
	call	ojalone
	/* both did */
	movl	ojJJ(%rip), %edi
	movl	$2, %esi
	call	ojphis
	xorl	%edi, %edi
	movl	$3, %esi
	call	ojphis
	movl	ojK(%rip), %ebx
6:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	7f
	movl	%ebx, %eax
	movl	$2, %edx
	call	okv
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMa(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	movl	%ebx, %eax
	movl	$3, %edx
	call	okv
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMb(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	jmp	6b
7:	/* what is after it, of the first round and of the second one */
	leaq	oMa(%rip), %rax
	movq	%rax, omap(%rip)
	movl	%ebx, %edi
	movl	ouB(%rip), %esi
	movl	%ebx, %r15d
	call	ojsteps
	movl	ouL(%rip), %ebx
71:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	72f
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oNe(%rip), %rax
	cmpb	$2, (%rax,%rcx)
	je	71b
	call	ojnextv
	jmp	71b
72:	leaq	oMb(%rip), %rax
	movq	%rax, omap(%rip)
	movl	%r15d, %edi
	movl	ouB(%rip), %esi
	call	ojsteps
	call	ouend
	OUT	24
/* the phi ebx of the loop outside in the second round is what it gets in the first one */
ojnextv:
	pushq	omap(%rip)
	leaq	oMa(%rip), %rax
	movq	%rax, omap(%rip)
	movl	ouB(%rip), %edi
	movl	%ebx, %esi
	call	ogets
	call	omapv
	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMb(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	popq	omap(%rip)
	ret
/* a new phi like ebx, in no list > eax */
ojphi:	movzbl	TY(%rbp,%rbx), %edi
	shll	$8, %edi
	orl	$O_PHI, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	$0, MV(%rbp,%rax)
	movq	LO(%rbp,%rbx), %rcx
	movq	%rcx, LO(%rbp,%rax)
	movq	HI(%rbp,%rbx), %rcx
	movq	%rcx, HI(%rbp,%rax)
	ret

/* one alone: rdi the map of what is from before, rsi what each phi begins with, edx which copy it is */
ojalone:
	IN
	movq	%rsi, %r15
	movl	%edx, ojH(%rip)
	movq	%rdi, %rsi			/* the same, but what is of the loop inside is new */
	leaq	oMc(%rip), %rdi
	movq	%rdi, omap(%rip)
	movl	$OMAX/2, %ecx
	rep movsq
	movl	ojW(%rip), %ebx
1:	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMc(%rip), %rdx
	movl	$0, (%rdx,%rcx,4)
	cmpl	ojE(%rip), %ebx
	je	2f
	movl	NX(%rbp,%rbx), %ebx
	jmp	1b
2:	movl	$1<<24, %edi
	call	ojlabel
	movl	%eax, ojT(%rip)
	movl	%eax, %r13d
	movl	$O_JMP, %edi
	call	oins0
	movl	%r13d, IM(%rbp,%rax)
	movl	%eax, %r12d
	movl	%r13d, %eax
	call	oins
	movl	$1, EN(%rbp,%r13)
	movl	ojW(%rip), %ebx
	movl	%ebx, %eax
	movl	%r13d, %edx
	call	omapt
3:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	4f
	call	ojphi
	movl	%eax, %r13d
	call	oins
	movl	$1, EN(%rbp,%r13)
	movl	%ebx, %eax
	movl	%r13d, %edx
	call	omapt
	movl	%ebx, %ecx
	shrl	$6, %ecx
	movl	(%r15,%rcx,4), %edx
	movl	%r13d, %esi
	movl	%r12d, %edi
	call	omove
	jmp	3b
4:	movl	ojW(%rip), %edi
	movl	ojE(%rip), %esi
	call	oclone
	movl	$O_END, %edi
	call	oins0
	movl	%eax, %esi
	movl	ojT(%rip), %edi
	call	oloops
	OUT

/* ---- a question whose answer is known by where we come from ----------------------------------------------------------------------------- */

	.pushsection .bss.zz,"aw",@nobits
oBl:	.skip	4*OMAX				/* the label that each step is after, 64 the beginning */
oPh:	.skip	4*OMAX				/* of a label: the last jump that goes to it */
oPn:	.skip	4*OMAX				/* of a jump: another one that goes to the same */
oPv:	.skip	4*OMAX				/* the step before each one */
oKl:	.skip	OMAX				/* of a label: what the question is there, as oknown says it; 4 it does not */
oSd:	.skip	OMAX				/* of a label: 1 only from otT  2 only from otF  3 from others  4 we are looking */
	.balign	8
oz_to:
	.popsection
	.bss
	.balign	4
otK:	.skip	4				/* the label, the question after it, and where it goes: when it is so, when not */
otB:	.skip	4
otT:	.skip	4
otF:	.skip	4
	.text

/* who comes from where */
oways:
	IN
	leaq	oV(%rip), %rbp
	leaq	oPh(%rip), %rdi
	xorl	%eax, %eax
	movl	on(%rip), %ecx			/* as many as there are steps */
	shrl	$7, %ecx
	incl	%ecx
	rep stosq
	leaq	oBl(%rip), %r12
	leaq	oPh(%rip), %r13
	leaq	oPn(%rip), %r14
	leaq	oPv(%rip), %r15
	movl	$64, %ebx
	movl	$64, %edx
1:	movl	%ebx, %esi
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	movl	%ebx, %eax
	shrl	$6, %eax
	movl	%esi, (%r15,%rax,4)
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_LABEL, %ecx
	cmove	%ebx, %edx
	movl	%edx, (%r12,%rax,4)
	subl	$O_BR, %ecx
	cmpl	$1, %ecx
	ja	1b
	movl	IM(%rbp,%rbx), %ecx
	shrl	$6, %ecx
	movl	(%r13,%rcx,4), %esi
	movl	%esi, (%r14,%rax,4)
	movl	%ebx, (%r13,%rcx,4)
	jmp	1b
9:	OUT

/* is the question otB known at the jump edi (that goes from there)? esi how far up > eax 0 no  1 it is so  2 it is not */
oknown:
	IN
	movl	%edi, %ebx
	movl	%esi, %r12d
	leaq	oV(%rip), %rbp
	leaq	oPv(%rip), %r15
	/* the jump itself: by a question, or after one */
	movl	$1, %r13d
	movl	%ebx, %r14d
	cmpb	$O_BR, (%rbp,%rbx)
	je	1f
	movl	$2, %r13d
	movl	%ebx, %eax
	shrl	$6, %eax
	movl	(%r15,%rax,4), %r14d
	cmpb	$O_BR, (%rbp,%r14)
	jne	2f
1:	movl	otB(%rip), %ecx			/* the same one? */
	movl	A(%rbp,%rcx), %eax
	cmpl	%eax, A(%rbp,%r14)
	jne	2f
	movl	B(%rbp,%rcx), %eax
	cmpl	%eax, B(%rbp,%r14)
	jne	2f
	movb	FL(%rbp,%rcx), %al
	xorb	FL(%rbp,%r14), %al
	testb	$F_FLO, %al
	jne	2f
	testb	$F_FLO, FL(%rbp,%rcx)
	jne	2f
	movzbl	CC(%rbp,%rcx), %eax
	movzbl	CC(%rbp,%r14), %edx
	cmpl	%eax, %edx
	jne	11f
	movl	%r13d, %eax
	jmp	9f
11:	xorl	$1, %edx			/* the opposite */
	cmpl	%eax, %edx
	jne	2f
	movl	$3, %eax
	subl	%r13d, %eax
	jmp	9f
2:	decl	%r12d				/* by all the ways that come here */
	js	8f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oBl(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	cmpl	$64, %eax
	je	8f
	cmpb	$0, CC(%rbp,%rax)		/* not a loop */
	jne	8f
	shrl	$6, %eax
	movl	%eax, (%rsp)
	leaq	oKl(%rip), %rcx			/* asked already? */
	movzbl	(%rcx,%rax), %edx
	testl	%edx, %edx
	je	21f
	movl	%edx, %eax
	cmpl	$4, %edx
	je	8f
	jmp	9f
21:	movb	$4, (%rcx,%rax)
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
	xorl	%r13d, %r13d
	testl	%ebx, %ebx
	je	8f
3:	movl	%ebx, %edi
	movl	%r12d, %esi
	call	oknown
	testl	%eax, %eax
	je	9f
	testl	%r13d, %r13d
	je	4f
	cmpl	%eax, %r13d
	jne	8f
4:	movl	%eax, %r13d
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oPn(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
	testl	%ebx, %ebx
	jne	3b
	movl	(%rsp), %eax
	leaq	oKl(%rip), %rcx
	movb	%r13b, (%rcx,%rax)
	movl	%r13d, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	OUT

/* on which side is what comes after the label edi? > eax 1 2, 3 on both or on none, 4 nobody knows yet */
oside:
	IN
	leaq	oSd(%rip), %r15
	movl	$1, %eax
	cmpl	otT(%rip), %edi
	je	9f
	movl	$2, %eax
	cmpl	otF(%rip), %edi
	je	9f
	movl	$3, %eax
	cmpl	$64, %edi
	je	9f
	cmpl	otK(%rip), %edi
	je	9f
	movl	%edi, %r12d
	shrl	$6, %r12d
	movzbl	(%r15,%r12), %eax
	testl	%eax, %eax
	jne	9f
	movb	$4, (%r15,%r12)
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%r12,4), %ebx
	movl	$4, %r13d
1:	testl	%ebx, %ebx
	je	3f
	movl	%ebx, %r14d
	shrl	$6, %r14d
	leaq	oBl(%rip), %rcx
	movl	(%rcx,%r14,4), %edi
	call	oside
	cmpl	$4, %eax
	je	2f
	cmpl	$4, %r13d
	cmove	%eax, %r13d
	cmpl	%eax, %r13d
	je	2f
	movl	$3, %r13d
2:	leaq	oPn(%rip), %rcx
	movl	(%rcx,%r14,4), %ebx
	jmp	1b
3:	movl	%r13d, %eax
	movb	%al, (%r15,%r12)
	cmpl	$4, %eax			/* it was of a ring: ask again another time */
	jne	9f
	movb	$0, (%r15,%r12)
9:	OUT

/* a place where ways meet only to go on together to another one: each way goes there by itself. rbx the label > eax 1 it was so, 2 and what
   oways says is as it is now */
ofwd:
	IN	24
	movl	%ebx, 16(%rsp)
	movl	%ebx, %r12d
	xorl	%r13d, %r13d
1:	movl	NX(%rbp,%r12), %r12d
	incl	%r13d
	cmpb	$O_PHI, (%rbp,%r12)
	je	1b
	cmpl	$1, %r13d			/* without phis olab does it */
	je	8f
	movl	$0, 8(%rsp)			/* one phi, and a number more: each way adds it by itself */
	cmpb	$O_ADD, (%rbp,%r12)
	jne	11f
	cmpl	$2, %r13d
	jne	8f
	cmpl	$0, odeep1(%rip)
	je	8f
	movl	NX(%rbp,%rbx), %eax
	cmpl	%eax, A(%rbp,%r12)
	jne	8f
	movl	B(%rbp,%r12), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	8f
	cmpq	$1000, IM(%rbp,%rax)
	ja	8f
	movl	%r12d, 8(%rsp)
	call	.Lof_ways
	jne	8f
	movl	NX(%rbp,%r12), %r12d
11:	cmpb	$O_JMP, (%rbp,%r12)
	jne	8f
	movl	IM(%rbp,%r12), %eax
	cmpb	$0, CC(%rbp,%rax)
	jne	8f
	cmpl	%eax, %ebx
	je	8f
	movl	%r12d, (%rsp)
	/* its phis are only of that jump: how many read them, and how many times does it */
	movl	%ebx, %r12d
2:	movl	NX(%rbp,%r12), %r12d
	cmpl	8(%rsp), %r12d
	je	21f
	cmpb	$O_PHI, (%rbp,%r12)
	jne	4f
	cmpl	$0, 8(%rsp)
	je	21f
	call	.Lof_only			/* that phi only by what adds */
	jne	8f
	jmp	2b
21:	movl	%r12d, %eax
	shrl	$6, %eax
	leaq	oRd(%rip), %rcx
	cmpb	$0, (%rcx,%rax)
	jne	8f
	leaq	oM(%rip), %r15
	movl	$20, %r13d
33:	cmpl	omn(%rip), %r13d
	jae	2b
	cmpl	%r12d, 4(%r15,%r13)
	jne	34f
	movl	16(%r15,%r13), %eax
	testl	%eax, %eax
	je	34f
	cmpb	$0, (%rbp,%rax)
	je	34f
	cmpl	(%rsp), %eax
	jne	8f
34:	addl	$20, %r13d
	jmp	33b
4:	/* it is so */
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %r13d
	testl	%r13d, %r13d
	je	8f
41:	movl	MV(%rbp,%r13), %r14d		/* what it gave to the phis here */
	movl	%r14d, 4(%rsp)
	movl	$0, MV(%rbp,%r13)
	movl	(%rsp), %eax
	movl	IM(%rbp,%rax), %ecx
	movl	%ecx, IM(%rbp,%r13)
	movl	MV(%rbp,%rax), %r12d
	leaq	oM(%rip), %r15
	cmpl	$0, 8(%rsp)
	je	42f
	call	.Lof_add
42:	testl	%r12d, %r12d
	je	45f
	movl	4(%r15,%r12), %edx		/* a phi of here? Then what this way gave to it */
	cmpl	8(%rsp), %edx
	jne	421f
	testl	%edx, %edx
	je	421f
	movl	12(%rsp), %edx
	jmp	44f
421:	movl	4(%rsp), %ecx
43:	testl	%ecx, %ecx
	je	44f
	cmpl	%edx, (%r15,%rcx)
	jne	431f
	movl	4(%r15,%rcx), %edx
	jmp	44f
431:	movl	8(%r15,%rcx), %ecx
	jmp	43b
44:	movl	(%r15,%r12), %esi
	movl	%r13d, %edi
	call	omove
	movl	8(%r15,%r12), %r12d
	jmp	42b
45:	movl	4(%rsp), %ecx			/* those moves are no more */
46:	testl	%ecx, %ecx
	je	47f
	movl	$0, 16(%r15,%rcx)
	movl	8(%r15,%rcx), %ecx
	jmp	46b
47:	movl	%r13d, %ecx
	shrl	$6, %ecx
	leaq	oPn(%rip), %rdx
	movl	(%rdx,%rcx,4), %r13d
	testl	%r13d, %r13d
	jne	41b
	/* and what the jump gave: out of the lists of those phis too */
	movl	(%rsp), %r12d
	movl	IM(%rbp,%r12), %r13d
5:	movl	NX(%rbp,%r13), %r13d
	cmpb	$O_PHI, (%rbp,%r13)
	jne	6f
	leaq	MV(%rbp,%r13), %rdx
51:	movl	(%rdx), %ecx
	testl	%ecx, %ecx
	je	5b
	cmpl	%r12d, 16(%r15,%rcx)
	je	52f
	leaq	12(%r15,%rcx), %rdx
	jmp	51b
52:	movl	$0, 16(%r15,%rcx)
	movl	12(%r15,%rcx), %ecx
	movl	%ecx, (%rdx)
	jmp	51b
6:	movl	%ebx, %eax			/* it leaves the list */
	shrl	$6, %eax
	leaq	oPv(%rip), %rcx
	movl	(%rcx,%rax,4), %r13d
	movl	NX(%rbp,%r12), %r14d
61:	movb	$0, (%rbp,%rbx)
	cmpl	%r12d, %ebx
	je	62f
	movl	NX(%rbp,%rbx), %ebx
	jmp	61b
62:	movl	%r14d, NX(%rbp,%r13)
	cmpl	%r12d, otail(%rip)
	jne	63f
	movl	%r13d, otail(%rip)
63:	/* who comes from where, as oways says it */
	cmpl	$0, 8(%rsp)			/* there are steps that it has not seen */
	jne	69f
	testl	%r14d, %r14d
	je	64f
	cmpb	$O_LABEL, (%rbp,%r14)
	jne	69f
	movl	%r14d, %eax
	shrl	$6, %eax
	movl	%r13d, (%rcx,%rax,4)
64:	leaq	oPh(%rip), %rsi
	leaq	oPn(%rip), %rdi
	movl	(%rsp), %r12d			/* the jump: out of the list of where it went */
	movl	IM(%rbp,%r12), %ebx
	shrl	$6, %ebx
	leaq	(%rsi,%rbx,4), %rdx
65:	movl	(%rdx), %eax
	testl	%eax, %eax
	je	69f
	movl	%eax, %ecx
	shrl	$6, %ecx
	leaq	(%rdi,%rcx,4), %rcx
	cmpl	%r12d, %eax
	je	66f
	movq	%rcx, %rdx
	jmp	65b
66:	movl	(%rcx), %eax
	movl	%eax, (%rdx)
	movl	16(%rsp), %eax			/* and there those that came here */
	shrl	$6, %eax
	movl	(%rsi,%rax,4), %ecx
	movl	$0, (%rsi,%rax,4)
	movl	(%rsi,%rbx,4), %r8d
	movl	%ecx, (%rsi,%rbx,4)
67:	shrl	$6, %ecx
	leaq	(%rdi,%rcx,4), %rdx
	movl	(%rdx), %ecx
	testl	%ecx, %ecx
	jne	67b
	movl	%r8d, (%rdx)
	movl	$2, %eax
	jmp	9f
69:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	OUT	24
/* ZF: where somebody would have to add in the middle of a question there is none */
.Lof_ways:
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	leaq	oPn(%rip), %rcx
	xorl	%edx, %edx
1:	testl	%eax, %eax
	je	2f
	incl	%edx
	cmpb	$O_JMP, (%rbp,%rax)
	jne	3f
	shrl	$6, %eax
	movl	(%rcx,%rax,4), %eax
	jmp	1b
2:	cmpl	$5, %edx
	jae	3f
	cmpl	%eax, %eax
3:	ret
/* ZF: the phi r12 is read by the step 8(rsp) of who asks, and by nobody else */
.Lof_only:
	movl	$0, orbad(%rip)
	movl	%r12d, %eax
	shrl	$6, %eax
	leaq	oRd(%rip), %rcx
	cmpb	$1, (%rcx,%rax)
	jne	6f
	leaq	oM(%rip), %r15
	movl	$20, %r13d
3:	cmpl	omn(%rip), %r13d
	jae	5f
	cmpl	%r12d, 4(%r15,%r13)
	jne	4f
	movl	16(%r15,%r13), %eax
	testl	%eax, %eax
	je	4f
	cmpb	$0, (%rbp,%rax)
	je	4f
	movl	$1, orbad(%rip)
4:	addl	$20, %r13d
	jmp	3b
5:	cmpl	$0, orbad(%rip)
6:	ret
/* what the way r13 gave to the phi, and the number: in 12(rsp) of who asks */
.Lof_add:
	pushq	%r12
	pushq	%r14
	movl	8+16+8(%rsp), %r12d
	movl	8+16+4(%rsp), %ecx
	movl	4(%r15,%rcx), %r14d
	cmpb	$O_CONST, (%rbp,%r14)
	jne	1f
	movl	B(%rbp,%r12), %eax
	movq	IM(%rbp,%rax), %rdi
	addq	IM(%rbp,%r14), %rdi
	jo	1f
	call	oconst
	jmp	2f
1:	movl	(%rbp,%r12), %edi
	movl	%r14d, %esi
	movl	B(%rbp,%r12), %edx
	call	onew
	movl	%eax, %ecx
	movl	A(%rbp,%rax), %eax
	call	ordone
	movl	B(%rbp,%rcx), %eax
	call	ordone
	movl	%ecx, %eax
	movl	LN(%rbp,%r12), %ecx
	movl	%ecx, LN(%rbp,%rax)
	movl	MV(%rbp,%r12), %ecx
	movl	%ecx, MV(%rbp,%rax)
	movq	LO(%rbp,%r12), %rcx
	movq	%rcx, LO(%rbp,%rax)
	movq	HI(%rbp,%r12), %rcx
	movq	%rcx, HI(%rbp,%rax)
	movl	%r13d, %ecx			/* before the jump */
	shrl	$6, %ecx
	leaq	oPv(%rip), %rdx
	movl	(%rdx,%rcx,4), %esi
	movl	%eax, NX(%rbp,%rsi)
	movl	%r13d, NX(%rbp,%rax)
	movl	%eax, (%rdx,%rcx,4)
2:	movl	%eax, 8+16+12(%rsp)
	popq	%r14
	popq	%r12
	ret

ordone:						/* one more reads eax */
	shrl	$6, %eax
	leaq	oRd(%rip), %rdx
	cmpb	$100, (%rdx,%rax)
	jae	1f
	incb	(%rdx,%rax)
1:	ret
/* how many read each one. Those that are made after this have 2: more than what is looked for */
ordall:
	IN
	leaq	oRd(%rip), %rdi
	movl	on(%rip), %r12d
	shrl	$6, %r12d
	xorl	%eax, %eax
	movl	%r12d, %ecx
	rep stosb
	movl	$OMAX, %ecx
	subl	%r12d, %ecx
	movb	$2, %al
	rep stosb
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	2f
	cmpb	$O_PHI, (%rbp,%rbx)
	je	1b
	movl	%ebx, %edi
	leaq	ordone(%rip), %rsi
	call	oeach
	jmp	1b
2:	OUT

othread:
	IN	24
	leaq	oV(%rip), %rbp
	movl	$200, (%rsp)			/* so many at most */
	movl	$64, 8(%rsp)
	movl	$0, 4(%rsp)
	cmpl	$64*2000, on(%rip)
	ja	.Lth_out
	call	oways				/* a jump to what comes next, where nobody else goes, is nothing */
	movl	$64, %ebx
.Lth_flat:
	movl	NX(%rbp,%rbx), %r12d
	testl	%r12d, %r12d
	je	.Lth_again
	cmpb	$O_JMP, (%rbp,%r12)
	jne	2f
	cmpl	$0, MV(%rbp,%r12)
	jne	2f
	movl	NX(%rbp,%r12), %r13d
	cmpl	%r13d, IM(%rbp,%r12)
	jne	2f
	movl	%r13d, %eax
	call	.Lth_one
	jne	2f
	cmpb	$O_BR, (%rbp,%rbx)		/* a question always has a jump after it */
	je	2f
	cmpl	%r13d, otail(%rip)
	je	2f
	movl	NX(%rbp,%r13), %eax
	cmpb	$O_PHI, (%rbp,%rax)
	je	2f
	movl	%eax, NX(%rbp,%rbx)
	movb	$0, (%rbp,%r12)
	movb	$0, (%rbp,%r13)
	jmp	.Lth_flat
2:	movl	%r12d, %ebx
	jmp	.Lth_flat
.Lth_again:					/* on from what was before the place that changed; from the beginning until there is nothing in a whole round */
	call	oways
	cmpl	$64, 8(%rsp)
	jne	.Lth_on
	call	ordall
.Lth_on:
	movl	8(%rsp), %ebx
.Lth_next:
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lth_end
	cmpb	$O_LABEL, (%rbp,%rbx)
	jne	.Lth_next
	cmpb	$0, CC(%rbp,%rbx)
	jne	.Lth_next
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oPv(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	movl	%eax, 8(%rsp)
	call	ofwd
	testl	%eax, %eax
	je	1f
	movl	$1, 4(%rsp)
	cmpl	$2, %eax
	je	.Lth_on
	jmp	.Lth_again
1:
	movl	%ebx, %r12d			/* phis, and a question about something else */
1:	movl	NX(%rbp,%r12), %r12d
	cmpb	$O_PHI, (%rbp,%r12)
	je	1b
	cmpb	$O_BR, (%rbp,%r12)
	jne	.Lth_next
	testb	$F_FLO, FL(%rbp,%r12)
	jne	.Lth_next
	cmpl	$0, MV(%rbp,%r12)
	jne	.Lth_next
	movl	%ebx, otK(%rip)
	movl	%r12d, otB(%rip)
	movl	IM(%rbp,%r12), %eax
	movl	%eax, otT(%rip)
	movl	NX(%rbp,%r12), %ecx
	cmpb	$O_JMP, (%rbp,%rcx)
	jne	.Lth_next
	cmpl	$0, MV(%rbp,%rcx)
	jne	.Lth_next
	movl	IM(%rbp,%rcx), %ecx
	movl	%ecx, otF(%rip)
	cmpl	%eax, %ecx
	je	.Lth_next
	movl	otT(%rip), %eax
	call	.Lth_one
	jne	.Lth_next
	movl	otF(%rip), %eax
	call	.Lth_one
	jne	.Lth_next
	movl	%ebx, %r13d			/* it does not ask about its own phis */
2:	movl	NX(%rbp,%r13), %r13d
	cmpb	$O_PHI, (%rbp,%r13)
	jne	3f
	cmpl	%r13d, A(%rbp,%r12)
	je	.Lth_next
	cmpl	%r13d, B(%rbp,%r12)
	je	.Lth_next
	jmp	2b
3:	leaq	oKl(%rip), %rdi
	xorl	%eax, %eax
	movl	on(%rip), %ecx
	shrl	$9, %ecx
	incl	%ecx
	rep stosq
	movl	%ebx, %eax			/* does each way know? */
	shrl	$6, %eax
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %r13d
	xorl	%r14d, %r14d
	testl	%r13d, %r13d
	je	.Lth_next
4:	movl	%r13d, %edi
	movl	$60, %esi
	call	oknown
	testl	%eax, %eax
	je	.Lth_next
	btsl	%eax, %r14d
	movl	%r13d, %ecx
	shrl	$6, %ecx
	leaq	oWk(%rip), %rdx
	movl	%eax, (%rdx,%rcx,4)
	leaq	oPn(%rip), %rdx
	movl	(%rdx,%rcx,4), %r13d
	testl	%r13d, %r13d
	jne	4b
	cmpl	$6, %r14d			/* some one, some the other */
	jne	.Lth_next
	call	oreads
	testl	%eax, %eax
	je	.Lth_next
	call	othrow
	decl	(%rsp)
	je	.Lth_out
	movl	$1, 4(%rsp)
	cmpl	$2, %eax
	je	.Lth_on
	jmp	.Lth_again
.Lth_end:
	movl	$64, 8(%rsp)
	movl	4(%rsp), %eax
	movl	$0, 4(%rsp)
	testl	%eax, %eax
	jne	.Lth_again
.Lth_out:
	OUT	24
.Lth_one:					/* ZF only one comes to the label eax, and it is not a loop */
	cmpb	$0, CC(%rbp,%rax)
	jne	1f
	shrl	$6, %eax
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
	shrl	$6, %eax
	leaq	oPn(%rip), %rcx
	cmpl	$0, (%rcx,%rax,4)
1:	ret

/* is each one who reads a phi of otK on one side? > eax. What it is there goes to oMa (when it is so) and oMb (when not): new phis */
	.bss
orbad:	.skip	4
orread:	.skip	4				/* 0 when no step reads the phis of otK */
orsid:	.skip	4
	.text
oreads:
	IN
	leaq	oSd(%rip), %rdi
	xorl	%eax, %eax
	movl	on(%rip), %ecx
	shrl	$9, %ecx
	incl	%ecx
	movl	%ecx, %edx
	rep stosq
	leaq	oIn(%rip), %rdi			/* the phis are marked */
	movl	%edx, %ecx
	rep stosq
	movl	otK(%rip), %ebx
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
1:	movl	NX(%rbp,%rbx), %ebx
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	2f
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oIn(%rip), %rcx
	movb	$1, (%rcx,%rax)
	leaq	oRd(%rip), %rcx
	movzbl	(%rcx,%rax), %eax
	orl	%eax, %r13d
	incl	%r12d
	jmp	1b
2:	movl	$1, %eax
	movl	%r13d, orread(%rip)
	testl	%r12d, %r12d
	je	9f
	movl	$0, orbad(%rip)
	testl	%r13d, %r13d			/* only the moves read them */
	je	4f
	movl	$64, %ebx
3:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	4f
	cmpb	$O_PHI, (%rbp,%rbx)
	je	3b
	movl	%ebx, orsid(%rip)
	movl	%ebx, %edi
	leaq	6f(%rip), %rsi
	call	oeach
	cmpl	$0, orbad(%rip)
	je	3b
	jmp	8f
4:	leaq	oM(%rip), %r12
	movl	$20, %r13d
5:	cmpl	omn(%rip), %r13d
	jae	7f
	movl	16(%r12,%r13), %eax
	cmpb	$0, (%rbp,%rax)			/* the jump is no more */
	je	51f
	movl	%eax, orsid(%rip)
	movl	4(%r12,%r13), %eax
	call	6f
	cmpl	$0, orbad(%rip)
	jne	8f
51:	addl	$20, %r13d
	jmp	5b
6:	movl	%eax, %ecx
	shrl	$6, %ecx
	leaq	oIn(%rip), %rdx
	cmpb	$0, (%rdx,%rcx)
	je	61f
	movl	orsid(%rip), %ecx
	shrl	$6, %ecx
	leaq	oBl(%rip), %rdx
	movl	(%rdx,%rcx,4), %edi
	subq	$8, %rsp
	call	oside
	addq	$8, %rsp
	decl	%eax
	cmpl	$1, %eax
	jbe	61f
	movl	$1, orbad(%rip)
61:	ret
7:	movl	$1, %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	OUT

/* each way goes where it knows, and otK is no more */
othrow:
	IN	24
	leaq	oM(%rip), %r15
	movl	otK(%rip), %ebx
1:	movl	NX(%rbp,%rbx), %ebx		/* each phi: one where it is so, and one where it is not */
	cmpb	$O_PHI, (%rbp,%rbx)
	jne	3f
	call	ojphi
	movl	%eax, (%rsp)
	movl	otT(%rip), %ecx
	movl	NX(%rbp,%rcx), %edx
	movl	%edx, NX(%rbp,%rax)
	movl	%eax, NX(%rbp,%rcx)
	call	ojphi
	movl	%eax, 4(%rsp)
	movl	otF(%rip), %ecx
	movl	NX(%rbp,%rcx), %edx
	movl	%edx, NX(%rbp,%rax)
	movl	%eax, NX(%rbp,%rcx)
	movl	otail(%rip), %edx
	cmpl	%edx, %ecx
	jne	11f
	movl	%eax, otail(%rip)
11:	cmpl	%edx, otT(%rip)
	jne	12f
	movl	(%rsp), %eax
	movl	%eax, otail(%rip)
12:	movl	%ebx, %ecx
	shrl	$6, %ecx
	leaq	oMa(%rip), %rdx
	movl	(%rsp), %eax
	movl	%eax, (%rdx,%rcx,4)
	leaq	oMb(%rip), %rdx
	movl	4(%rsp), %eax
	movl	%eax, (%rdx,%rcx,4)
	jmp	1b
3:	/* who reads them: by side */
	cmpl	$0, orread(%rip)
	je	4f
	movl	$64, %ebx
31:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	4f
	movl	%ebx, orsid(%rip)
	cmpb	$O_PHI, (%rbp,%rbx)
	je	31b
	movl	%ebx, %edi
	leaq	8f(%rip), %rsi
	call	oslots
	jmp	31b
4:	movl	$20, %r13d
41:	cmpl	omn(%rip), %r13d
	jae	5f
	movl	16(%r15,%r13), %eax
	cmpb	$0, (%rbp,%rax)
	je	42f
	movl	%eax, orsid(%rip)
	leaq	4(%r15,%r13), %rdi
	call	8f
42:	addl	$20, %r13d
	jmp	41b
5:	/* the ways, with what they gave to the phis */
	movl	otK(%rip), %eax
	shrl	$6, %eax
	leaq	oPh(%rip), %rcx
	movl	(%rcx,%rax,4), %r12d
51:	testl	%r12d, %r12d
	je	6f
	movl	%r12d, %ecx
	shrl	$6, %ecx
	leaq	oWk(%rip), %rdx
	movl	otT(%rip), %eax
	leaq	oMa(%rip), %r14
	cmpl	$1, (%rdx,%rcx,4)
	je	52f
	movl	otF(%rip), %eax
	leaq	oMb(%rip), %r14
52:	movl	%eax, IM(%rbp,%r12)
	movl	MV(%rbp,%r12), %r13d
	movl	$0, MV(%rbp,%r12)
53:	testl	%r13d, %r13d
	je	54f
	movl	(%r15,%r13), %eax
	shrl	$6, %eax
	movl	(%r14,%rax,4), %esi
	movl	4(%r15,%r13), %edx
	movl	%r12d, %edi
	call	omove
	movl	$0, 16(%r15,%r13)		/* the old one is of nobody */
	movl	8(%r15,%r13), %r13d
	jmp	53b
54:	movl	%r12d, %ecx
	shrl	$6, %ecx
	leaq	oPn(%rip), %rdx
	movl	(%rdx,%rcx,4), %r12d
	jmp	51b
6:	/* the label, its phis, the question and the jump after it leave the list */
	movl	otK(%rip), %ebx
	movl	%ebx, %eax
	shrl	$6, %eax
	leaq	oPv(%rip), %rcx
	movl	(%rcx,%rax,4), %r12d
	movl	otB(%rip), %r13d
	movl	NX(%rbp,%r13), %r13d
	movl	NX(%rbp,%r13), %r14d
61:	movb	$0, (%rbp,%rbx)
	cmpl	%r13d, %ebx
	je	62f
	movl	NX(%rbp,%rbx), %ebx
	jmp	61b
62:	movl	%r14d, NX(%rbp,%r12)
	/* who comes from where, as oways says it > eax 2; 1 it does not know */
	movl	$1, %eax
	testl	%r14d, %r14d
	je	63f
	cmpb	$O_LABEL, (%rbp,%r14)
	jne	69f
	movl	%r14d, %ecx
	shrl	$6, %ecx
	leaq	oPv(%rip), %rdx
	movl	%r12d, (%rdx,%rcx,4)
63:	leaq	oPh(%rip), %rsi
	leaq	oPn(%rip), %rdi
	movl	otK(%rip), %ecx
	shrl	$6, %ecx
	movl	(%rsi,%rcx,4), %r8d
	movl	$0, (%rsi,%rcx,4)
	movl	otT(%rip), %r10d		/* only the question came to these */
	shrl	$6, %r10d
	movl	$0, (%rsi,%r10,4)
	movl	otF(%rip), %r11d
	shrl	$6, %r11d
	movl	$0, (%rsi,%r11,4)
64:	testl	%r8d, %r8d
	je	66f
	movl	%r8d, %ecx
	shrl	$6, %ecx
	movl	(%rdi,%rcx,4), %r9d
	leaq	oWk(%rip), %rdx
	movl	%r11d, %eax
	cmpl	$1, (%rdx,%rcx,4)
	cmove	%r10d, %eax
	movl	(%rsi,%rax,4), %edx
	movl	%edx, (%rdi,%rcx,4)
	movl	%r8d, (%rsi,%rax,4)
	movl	%r9d, %r8d
	jmp	64b
66:	movl	otT(%rip), %edi			/* and the new phis */
	call	67f
	movl	otF(%rip), %edi
	call	67f
	movl	$2, %eax
69:	OUT	24
67:	leaq	oPv(%rip), %rdx
	leaq	oBl(%rip), %rsi
	movl	%edi, %eax
68:	movl	NX(%rbp,%rax), %ecx
	testl	%ecx, %ecx
	je	681f
	movl	%ecx, %r8d
	shrl	$6, %r8d
	movl	%eax, (%rdx,%r8,4)
	cmpb	$O_PHI, (%rbp,%rcx)
	jne	681f
	movl	%edi, (%rsi,%r8,4)
	movl	%ecx, %eax
	jmp	68b
681:	ret
8:	/* the value at rdi */
	movl	(%rdi), %eax
	shrl	$6, %eax
	cmpl	$OMAX, %eax
	jae	81f
	leaq	oIn(%rip), %rdx
	cmpb	$0, (%rdx,%rax)
	je	81f
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%eax, %r12d
	movl	orsid(%rip), %ecx
	shrl	$6, %ecx
	leaq	oBl(%rip), %rdx
	movl	(%rdx,%rcx,4), %edi
	call	oside
	leaq	oMa(%rip), %rcx
	leaq	oMb(%rip), %rdx
	cmpl	$1, %eax
	cmovne	%rdx, %rcx
	movl	(%rcx,%r12,4), %eax
	movl	%eax, (%rbx)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
81:	ret

/* rsi is called with rdi the place of each value that the step edi reads */
oslots:
	IN
	movq	%rsi, %r12
	leaq	oV(%rip), %rbx
	addq	%rdi, %rbx
	movzbl	(%rbx), %ecx
	movl	$1, %r15d
	cmpl	$O_CALL, %ecx
	je	4f
	cmpl	$O_TAIL, %ecx
	je	4f
	movl	$2, %r15d
	cmpl	$O_OUT, %ecx
	je	4f
	leaq	A(%rbx), %rdi
	call	*%r12
	leaq	B(%rbx), %rdi
	call	*%r12
	movzbl	(%rbx), %ecx
	leaq	IM(%rbx), %rdi
	cmpl	$O_FMA, %ecx
	je	1f
	cmpl	$O_STORE, %ecx
	je	1f
	cmpl	$O_SUM, %ecx
	je	1f
	cmpl	$O_PUSH, %ecx
	je	1f
	cmpl	$O_CODE, %ecx
	je	1f
	cmpl	$O_APP, %ecx
	je	11f
	cmpl	$O_SEL, %ecx
	je	2f
	cmpl	$O_MORE, %ecx
	jne	9f
2:	movl	(%rdi), %r13d
	leaq	oV(%rip), %rax
	addq	%rax, %r13
	leaq	A(%r13), %rdi
	call	*%r12
	leaq	B(%r13), %rdi
1:	call	*%r12
	jmp	9f
11:	call	*%r12
	leaq	IM+4(%rbx), %rdi
	jmp	1b
4:	xorl	%r13d, %r13d
5:	cmpl	B(%rbx), %r13d
	jge	9f
	movl	A(%rbx), %eax
	addl	%r13d, %eax
	leaq	oA(%rip), %rdi
	leaq	(%rdi,%rax,4), %rdi
	call	*%r12
	addl	%r15d, %r13d
	jmp	5b
9:	OUT

/* Who starts between -2^62 and 2^62 and only changes by up to 64 at a time does not get out of 63 bits: that takes 2^56 times, more than
 * half a year of doing nothing else. Nobody asks it then. A variable of before the loop is asked once, before it */
	.set	FEW, 64
oforever:
	IN	152				/* 0 those to look at  128 how many  136 the other one of the step */
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	testb	$F_TRAP, FL(%rbp,%rbx)
	je	1b
	cmpb	$0, TY(%rbp,%rbx)
	jne	1b
	movzbl	(%rbp,%rbx), %ecx
	movl	$0, 128(%rsp)
	xorl	%r12d, %r12d
	cmpl	$O_MORE, %ecx
	je	11f
	cmpl	$O_ADD, %ecx
	je	10f
	cmpl	$O_SUB, %ecx
	jne	1b
10:	movl	B(%rbp,%rbx), %eax
	call	7f
11:	movl	A(%rbp,%rbx), %eax
	call	7f
2:	cmpl	128(%rsp), %r12d
	jge	6f
	movl	(%rsp,%r12,4), %eax
	incl	%r12d
	call	ofew
	cmpl	$2, %edx			/* it fits by itself */
	jae	2b
	movzbl	(%rbp,%rax), %edx
	cmpl	$O_PHI, %edx
	je	5f
	cmpl	$O_PARAM, %edx
	je	4f
	movl	A(%rbp,%rax), %r13d
	movl	B(%rbp,%rax), %r14d
	cmpl	$O_MORE, %edx
	je	31f
	cmpl	$O_ADD, %edx
	je	3f
	cmpl	$O_SUB, %edx
	jne	1b
	movl	%r14d, %eax
	call	ofew
	cmpl	$3, %edx
	je	31f
	movl	%r13d, %edi			/* s + x - x/c*c */
	movl	%r14d, %esi
	call	oleft
	testl	%eax, %eax
	je	1b
	movl	%eax, %r13d
	jmp	31f
3:	movl	%r14d, %eax
	call	ofew
	cmpl	$3, %edx
	je	31f
	movl	%r13d, %eax
	call	ofew
	cmpl	$3, %edx
	jne	1b
	movl	%r14d, %r13d
31:	movl	%r13d, %eax
	call	7f
	jc	1b
	jmp	2b
4:	cmpl	$0, oreg(%rip)
	je	1b
	cmpl	$0, IM+4(%rbp,%rax)
	jne	1b
	cmpq	$0, LO(%rbp,%rax)
	js	1b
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
9:	OUT	152
/* how big is eax? > edx 3 up to 64, 2 up to 2^62, 0 nobody knows. eax is kept */
ofew:
	movq	LO(%rbp,%rax), %rcx
	movq	HI(%rbp,%rax), %rsi
	cmpb	$O_CONST, (%rbp,%rax)
	jne	1f
	movq	IM(%rbp,%rax), %rcx
	movq	%rcx, %rsi
1:	movl	$3, %edx
	cmpq	$-FEW, %rcx
	jl	2f
	cmpq	$FEW, %rsi
	jle	3f
2:	movl	$2, %edx
	movq	%rcx, %rdi
	addq	%rdi, %rdi
	jo	4f
	movq	%rsi, %rdi
	addq	%rdi, %rdi
	jno	3f
4:	xorl	%edx, %edx
3:	ret
/* is edi - esi  s + x - x/c*c, c a number up to 64 and x not below 0? > eax s, or 0 */
oleft:
	xorl	%eax, %eax
	cmpb	$O_ADD, (%rbp,%rdi)
	jne	9f
	cmpb	$O_MUL, (%rbp,%rsi)
	jne	9f
	movl	A(%rbp,%rsi), %ecx
	movl	B(%rbp,%rsi), %edx
	cmpb	$O_DIVC, (%rbp,%rcx)
	jne	9f
	cmpl	%edx, B(%rbp,%rcx)
	jne	9f
	cmpq	$FEW, IM(%rbp,%rdx)
	ja	9f
	movl	A(%rbp,%rcx), %ecx
	cmpq	$0, LO(%rbp,%rcx)
	js	9f
	movl	A(%rbp,%rdi), %edx
	cmpl	%ecx, B(%rbp,%rdi)
	je	1f
	cmpl	%ecx, %edx
	jne	9f
	movl	B(%rbp,%rdi), %edx
1:	movl	%edx, %eax
9:	ret

/* x/b and what is left of it, when b is always one of 1 2 4 8.. (it begins as one, and is only made twice as big, or by another one of them): no
 * division, and b is never 0. CC: 2, or 3 when x is not below 0 */
	.set	OTWOS, 16
	.local	otw, otwn
	.comm	otw, 4*OTWOS, 4
	.comm	otwn, 4, 4
otwos:
	IN
	leaq	oV(%rip), %rbp
	movl	$64, %ebx
1:	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	9f
	cmpb	$O_DIV, (%rbp,%rbx)
	je	2f
	cmpb	$O_REM, (%rbp,%rbx)
	jne	1b
2:	movl	$0, otwn(%rip)
	movl	B(%rbp,%rbx), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	je	1b
	call	otwoq
	jc	1b
	andb	$~(F_TRAP|F_NEG1), FL(%rbp,%rbx)
	movl	A(%rbp,%rbx), %eax
	movl	$2, %ecx
	cmpq	$0, LO(%rbp,%rax)
	js	3f
	incl	%ecx
3:	movb	%cl, CC(%rbp,%rbx)
	jmp	1b
9:	OUT
/* is the value eax always one of those? > CF no */
otwoq:
	pushq	%rbx
	pushq	%r12
	movl	%eax, %ebx
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_CONST, %ecx
	jne	1f
	movq	IM(%rbp,%rbx), %rax
	testq	%rax, %rax
	jle	8f
	leaq	-1(%rax), %rcx
	testq	%rcx, %rax
	jne	8f
	jmp	7f
1:	cmpl	$O_ADD, %ecx
	jne	2f
	movl	A(%rbp,%rbx), %eax
	cmpl	%eax, B(%rbp,%rbx)
	jne	8f
	jmp	3f
2:	cmpl	$O_MUL, %ecx
	jne	4f
	movl	A(%rbp,%rbx), %eax
	call	otwoq
	jc	8f
	movl	B(%rbp,%rbx), %eax
3:	call	otwoq
	jmp	9f
4:	cmpl	$O_PHI, %ecx
	jne	8f
	leaq	otw(%rip), %rdx			/* asked for already? Then it is one when the others are */
	movl	otwn(%rip), %ecx
5:	decl	%ecx
	js	51f
	cmpl	%ebx, (%rdx,%rcx,4)
	je	7f
	jmp	5b
51:	movslq	otwn(%rip), %rcx
	cmpl	$OTWOS, %ecx
	jae	8f
	movl	%ebx, (%rdx,%rcx,4)
	incl	otwn(%rip)
	movl	$64, %r12d			/* what each jump gives to it */
6:	movl	NX(%rbp,%r12), %r12d
	testl	%r12d, %r12d
	je	7f
	movzbl	(%rbp,%r12), %ecx
	cmpl	$O_BR, %ecx
	je	61f
	cmpl	$O_JMP, %ecx
	jne	6b
61:	movl	%r12d, %edi
	movl	%ebx, %esi
	call	ogets
	testl	%eax, %eax
	je	6b
	call	otwoq
	jnc	6b
8:	stc
	jmp	9f
7:	clc
9:	popq	%r12
	popq	%rbx
	ret

/* A call that only computes, of what does not change in the loop, that each round makes before anything that can be seen: once, before the loop. The
 * loop has its first round for sure there (it is asked before it) */
oonce:
	IN	24
	leaq	oV(%rip), %rbp
	movl	olsn(%rip), %eax
	movl	%eax, (%rsp)
.Lon_loop:
	decl	(%rsp)
	js	9f
	movslq	(%rsp), %rax
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	(%rcx,%rax), %r12d		/* its label */
	movl	4(%rcx,%rax), %r13d		/* and its last step */
	cmpb	$O_LABEL, (%rbp,%r12)
	jne	.Lon_loop
	movl	$64, %eax			/* one comes to it from above */
	xorl	%r15d, %r15d
1:	movl	%r15d, %r14d			/* r14 the one before r15, that is the jump to it */
	movl	%eax, %r15d
	movl	NX(%rbp,%r15), %eax
	testl	%eax, %eax
	je	.Lon_loop
	cmpl	%r12d, %eax
	jne	1b
	testl	%r14d, %r14d
	je	.Lon_loop
	cmpb	$O_JMP, (%rbp,%r15)
	jne	.Lon_loop
	cmpl	%r12d, IM(%rbp,%r15)
	jne	.Lon_loop
	movl	%r12d, %ebx
2:	movl	%ebx, 4(%rsp)
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lon_loop
	cmpl	%r13d, %ebx
	je	.Lon_loop
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PHI, %ecx
	je	2b
	cmpl	$O_CALL, %ecx
	je	4f
	testb	$F_TRAP, FL(%rbp,%rbx)
	jne	.Lon_loop
	subl	$O_ADD, %ecx
	cmpl	$O_MUL-O_ADD, %ecx
	jbe	2b
	jmp	.Lon_loop
4:	movq	IM(%rbp,%rbx), %rdi
	call	opure
	testl	%eax, %eax
	je	.Lon_loop
	xorl	%ecx, %ecx			/* each argument is from before */
5:	cmpl	B(%rbp,%rbx), %ecx
	jge	6f
	movl	A(%rbp,%rbx), %eax
	addl	%ecx, %eax
	incl	%ecx
	leaq	oA(%rip), %rdx
	movl	(%rdx,%rax,4), %eax
	movl	%r12d, %edx
51:	cmpl	%edx, %eax
	je	.Lon_loop
	cmpl	%r13d, %edx
	je	5b
	movl	NX(%rbp,%rdx), %edx
	testl	%edx, %edx
	jne	51b
	jmp	.Lon_loop
6:	cmpl	$64*(OMAX-400), on(%rip)
	jae	9f
	movl	4(%rsp), %ecx			/* it leaves the loop */
	movl	NX(%rbp,%rbx), %eax
	movl	%eax, NX(%rbp,%rcx)
	movl	LN(%rbp,%r15), %eax
	movl	%eax, 8(%rsp)
	movl	$O_LABEL, %edi			/* jump there; there: the call; jump to the loop, with what the first one took */
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	%eax, %r14d
	movl	$O_JMP, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	onew
	movl	8(%rsp), %ecx
	movl	%ecx, LN(%rbp,%r14)
	movl	%ecx, LN(%rbp,%rax)
	movq	IM(%rbp,%r15), %rcx
	movq	%rcx, IM(%rbp,%rax)
	movq	$0, IM(%rbp,%r15)
	movl	%r14d, IM(%rbp,%r15)
	movl	MV(%rbp,%r15), %ecx
	movl	%ecx, MV(%rbp,%rax)
	movl	$0, MV(%rbp,%r15)
	leaq	oM(%rip), %rdx
7:	testl	%ecx, %ecx
	je	8f
	movl	%eax, 16(%rdx,%rcx)
	movl	8(%rdx,%rcx), %ecx
	jmp	7b
8:	movl	%r14d, NX(%rbp,%r15)
	movl	%ebx, NX(%rbp,%r14)
	movl	%eax, NX(%rbp,%rbx)
	movl	%r12d, NX(%rbp,%rax)
	incl	(%rsp)				/* the same loop may have another one; and the one outside of it this one */
	jmp	.Lon_loop
9:	OUT	24

/* A loop that only gives Floats to itself, and counts: x=x*0.5+1.25. When a round leaves all of them as they were, to the last bit, so will the ones that
 * are left: they are over. That is asked in each round, and nobody waits for the answer */
osettle:
	IN	72				/* 0 which loop  4 how many Floats  8.. them  24 the index  28 it and 1 more  32 the last question  36 the end  40 the step before the question */
	leaq	oV(%rip), %rbp
	movl	olsn(%rip), %eax
	movl	%eax, (%rsp)
.Lse_loop:
	decl	(%rsp)
	js	.Lse_out
	cmpl	$64*(OMAX-400), on(%rip)
	jae	.Lse_out
	movslq	(%rsp), %rax
	shlq	$4, %rax
	leaq	oLs(%rip), %rcx
	movl	(%rcx,%rax), %r12d
	cmpb	$O_LABEL, (%rbp,%r12)
	jne	.Lse_loop
	movl	$0, 4(%rsp)
	movl	$0, 24(%rsp)
	xorl	%r13d, %r13d			/* does it something with them? */
	movl	$40, %r14d
	movl	%r12d, %ebx
1:	movl	%ebx, 40(%rsp)
	movl	NX(%rbp,%rbx), %ebx
	testl	%ebx, %ebx
	je	.Lse_loop
	decl	%r14d
	js	.Lse_loop
	movzbl	(%rbp,%rbx), %ecx
	cmpl	$O_PHI, %ecx
	jne	2f
	cmpb	$0, TY(%rbp,%rbx)
	jne	11f
	cmpl	$0, 24(%rsp)			/* one index */
	jne	.Lse_loop
	movl	%ebx, 24(%rsp)
	jmp	1b
11:	movslq	4(%rsp), %rax
	cmpl	$3, %eax
	jae	.Lse_loop
	movl	%ebx, 8(%rsp,%rax,4)
	incl	4(%rsp)
	jmp	1b
2:	cmpl	$O_ADD, %ecx
	jne	3f
	movl	A(%rbp,%rbx), %eax		/* only that of the index */
	cmpl	24(%rsp), %eax
	jne	.Lse_loop
	movl	B(%rbp,%rbx), %eax
	cmpb	$O_CONST, (%rbp,%rax)
	jne	.Lse_loop
	cmpq	$1, IM(%rbp,%rax)
	jne	.Lse_loop
	movl	%ebx, 28(%rsp)
	jmp	1b
3:	cmpl	$O_FADD, %ecx
	jb	4f
	cmpl	$O_FDIV, %ecx
	jbe	31f
	cmpl	$O_FMA, %ecx
	je	31f
	cmpl	$O_MATH, %ecx
	jne	4f
31:	incl	%r13d
	jmp	1b
4:	cmpl	$O_BR, %ecx			/* i+1 < end: again */
	jne	.Lse_loop
	cmpl	%r12d, IM(%rbp,%rbx)
	jne	.Lse_loop
	cmpb	$12, CC(%rbp,%rbx)
	jne	.Lse_loop
	testl	%r13d, %r13d
	je	.Lse_loop
	cmpl	$0, 4(%rsp)
	je	.Lse_loop
	movl	24(%rsp), %esi
	testl	%esi, %esi
	je	.Lse_loop
	movl	A(%rbp,%rbx), %eax
	cmpl	28(%rsp), %eax
	jne	.Lse_loop
	movl	%ebx, 32(%rsp)
	movl	%ebx, %edi
	call	ogets
	cmpl	28(%rsp), %eax
	jne	.Lse_loop
	movl	B(%rbp,%rbx), %eax
	movl	%eax, 36(%rsp)
	movl	%r12d, %edx			/* that is from before */
5:	cmpl	%edx, %eax
	je	.Lse_loop
	cmpl	%ebx, %edx
	je	51f
	movl	NX(%rbp,%rdx), %edx
	jmp	5b
51:	movl	24(%rsp), %eax			/* nobody else asks for the index, nor in the loop for it and 1 more */
	movl	%eax, osex(%rip)
	movl	28(%rsp), %eax
	movl	%eax, osey(%rip)
	movl	$0, osebad(%rip)
	movl	$0, osein(%rip)
	movl	$64, %r15d
6:	movl	NX(%rbp,%r15), %r15d
	testl	%r15d, %r15d
	je	61f
	cmpl	%r12d, %r15d
	jne	601f
	movl	$1, osein(%rip)
601:	cmpl	%ebx, %r15d
	jne	602f
	movl	$0, osein(%rip)
602:	cmpb	$O_PHI, (%rbp,%r15)
	je	6b
	cmpl	28(%rsp), %r15d
	je	6b
	movl	%r15d, %edi
	leaq	.Lse_who(%rip), %rsi
	call	oslots
	jmp	6b
61:	leaq	oM(%rip), %rdx
	movl	$20, %ecx
62:	cmpl	omn(%rip), %ecx
	jae	63f
	movl	24(%rsp), %eax
	cmpl	%eax, 4(%rdx,%rcx)
	je	.Lse_loop
	addl	$20, %ecx
	jmp	62b
63:	cmpl	$0, osebad(%rip)
	jne	.Lse_loop
	xorl	%r15d, %r15d			/* one that gets a number more each time never stays: then none of it is asked */
64:	cmpl	4(%rsp), %r15d
	jge	65f
	movl	%ebx, %edi
	movl	8(%rsp,%r15,4), %esi
	call	ogets
	incl	%r15d
	testl	%eax, %eax
	je	64b
	movzbl	(%rbp,%rax), %ecx
	subl	$O_FADD, %ecx
	cmpl	$1, %ecx			/* + or - */
	ja	64b
	movl	A(%rbp,%rax), %ecx
	movl	B(%rbp,%rax), %edx
	cmpl	%esi, %ecx
	je	641f
	xchgl	%ecx, %edx
	cmpl	%esi, %ecx
	jne	64b
641:	cmpb	$O_FCONST, (%rbp,%rdx)
	je	.Lse_loop
	jmp	64b
65:
	/* it can be */
	movl	40(%rsp), %r13d			/* the last step so far */
	movl	28(%rsp), %r14d			/* and what the index is */
	xorl	%r15d, %r15d
7:	cmpl	4(%rsp), %r15d
	jge	8f
	movl	32(%rsp), %edi
	movl	8(%rsp,%r15,4), %esi
	call	ogets
	movl	%eax, %esi
	testl	%eax, %eax
	je	79f				/* (it stays as it is) */
	movl	$O_BITS, %edi
	xorl	%edx, %edx
	call	onew
	call	.Lse_put
	movl	%eax, 44(%rsp)
	movl	$O_BITS, %edi
	movl	8(%rsp,%r15,4), %esi
	xorl	%edx, %edx
	call	onew
	call	.Lse_put
	movl	$O_SET|4<<24, %edi		/* the same? In no list */
	movl	44(%rsp), %esi
	movl	%eax, %edx
	call	onew
	movl	%eax, 44(%rsp)
	movl	$O_SEL, %edi			/* then the end; or, when there are more, what they say */
	movl	36(%rsp), %esi
	cmpl	28(%rsp), %r14d
	cmovnel	%r14d, %esi
	movl	28(%rsp), %edx
	call	onew
	movl	44(%rsp), %ecx
	movl	%ecx, IM(%rbp,%rax)
	movl	28(%rsp), %edx
	movq	LO(%rbp,%rdx), %rcx
	movq	%rcx, LO(%rbp,%rax)
	call	.Lse_put
	movl	%eax, %r14d
79:	incl	%r15d
	jmp	7b
8:	movl	32(%rsp), %ecx
	movl	%ecx, NX(%rbp,%r13)
	movl	%r14d, osez(%rip)		/* it takes the place of the index and 1 more */
	movl	$64, %r15d
81:	movl	NX(%rbp,%r15), %r15d
	testl	%r15d, %r15d
	je	82f
	cmpb	$O_SEL, (%rbp,%r15)
	jne	811f
	movl	28(%rsp), %eax
	cmpl	%eax, B(%rbp,%r15)
	je	81b
811:	cmpb	$O_PHI, (%rbp,%r15)
	je	81b
	movl	%r15d, %edi
	leaq	.Lse_new(%rip), %rsi
	call	oslots
	jmp	81b
82:	leaq	oM(%rip), %rdx
	movl	$20, %ecx
83:	cmpl	omn(%rip), %ecx
	jae	.Lse_loop
	movl	28(%rsp), %eax
	cmpl	%eax, 4(%rdx,%rcx)
	jne	84f
	movl	%r14d, 4(%rdx,%rcx)
84:	addl	$20, %ecx
	jmp	83b
.Lse_out:
	OUT	72
.Lse_put:					/* the step eax goes after r13 */
	movl	%eax, NX(%rbp,%r13)
	movl	%eax, %r13d
	ret
.Lse_who:
	movl	(%rdi), %eax
	cmpl	osex(%rip), %eax
	je	1f
	cmpl	osey(%rip), %eax
	jne	2f
	cmpl	$0, osein(%rip)
	je	2f
1:	movl	$1, osebad(%rip)
2:	ret
.Lse_new:
	movl	(%rdi), %eax
	cmpl	osey(%rip), %eax
	jne	1f
	movl	osez(%rip), %eax
	movl	%eax, (%rdi)
1:	ret
	.irp	n, osex, osey, osez, osebad, osein
	.local	\n
	.comm	\n, 4, 4
	.endr

opasses:
	subq	$8, %rsp
	call	othread
	call	oonce
	call	osettle
	call	oforever
	call	ojam
	call	ounroll
	call	ojoinapp
	call	oalive
	call	oascii
	call	onearcall
	call	orems
	call	otwos
	call	osink
	call	ofuse
	call	oplaces
	call	oalloc
	call	oskips
	addq	$8, %rsp
	ret
