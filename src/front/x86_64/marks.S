/* What comes from outside, and where it gets to (#833, docs/MARKS.md): the marks Tn, Inf and V. All of it is worked out before the program runs, and
 * nothing of it is left in what runs.
 *
 * The program is run once here without its values: of each one only its marks are known. A function is looked at once for each different set of marks
 * that gets to its parameters (a row of mk_c), so what one that joins two texts gives to somebody is not what it gives to somebody else. When something changes that
 * was already asked for it is looked at once more, until nothing does: a function that calls itself, or others that call it, by itself; for a variable of a closure, all.
 * Values only get more marks, so it ends.
 *
 * A value has 32 bits. 0: none was seen yet. With bit 31: one thing, whose marks are in bits 0 to 12, and in 13 to 30 where the first one came from (a row of
 * mk_og, only when there is something to say). Any other is a row of mk_v, 16 bytes, and equal ones are the same row:
 *	1 a list: the first thing, all the others	2 a map, Some(x)..: all that it has	3 a record: its number in recs, its fields (4)
 *	4 one of those fields, the next ones		5 a function: which one (6), and more that it may be (5)
 *	6 it: a closure (mk_cl) and the row of mk_c of who made it, or FNV and a function of the program
 *	32 and more: a text that is written and says something in a list that starts a program, clean: L_	64 and more: the others of a list (4), of which one is the
 *	command of a shell (8), and what is known of what comes next: P_
 * What has more than 4 of those one inside of the other is one thing with all the marks.
 *
 * Marks: a bit for each place that hurts. All five is Tn or Inf; when some are missing somebody looked at it for those, V[S,path]. Joining and cutting give the five
 * again. The bits after them are of what goes to ffi: M_ADR nobody knows whose text is at that address; for the name of a C function M_OUT what it gives may be from
 * outside, M_UNK nobody knows what it does, M_FP M_FPB M_FPA its first argument, the second one, or any, is a path, M_FG a program, M_FX a command.
 *
 * A mark goes with what a text, a number or a list is made of. Not with what chose it: a condition, a position, a length, the name in a map.
 */
	.section .note.GNU-stack,"",@progbits
	.set	M_PATH, 1
	.set	M_SQL, 2
	.set	M_SH, 4
	.set	M_PROG, 8
	.set	M_HTML, 16
	.set	M_ALL, 31
	.set	M_ADR, 32
	.set	M_OUT, 64
	.set	M_UNK, 128
	.set	M_FP, 256
	.set	M_FPA, 512
	.set	M_FG, 1024
	.set	M_FX, 2048
	.set	M_FPB, 4096
	.set	CLEAN, 0x80001FE0
	.set	LIT, 32
	.set	L_SH, 1					/* sh, /bin/bash.. */
	.set	L_WIN, 2				/* cmd, powershell.. : all that comes after it is a command */
	.set	L_DASH, 4				/* -x, +x */
	.set	L_OPT, 8				/* -c, -lc: a command comes after it */
	.set	L_FILE, 16				/* by itself -File: no command comes. With L_DASH -o, that has a name after it */
	.set	REST, 64
	.set	P_SH, 1					/* a shell was there, and only options after it */
	.set	P_CMD, 2				/* its -c too */
	.set	P_WIN, 4
	.set	P_NONE, 8				/* the list may be empty: what comes next may be its first thing */
	.set	P_DONE, 16				/* the command was there, or a file: what comes next are its arguments. The only one that has to be sure */
	.set	P_NAME, 32				/* what comes next belongs to an option */
	.set	ORG, 0x7FFFE000
	.set	FNV, 0x40000000
	.set	VH, 4096
	.set	NH, 1024
	.set	MOST, 300				/* the most sets of marks of a function; then what a list or a record has counts as one */

	/* the program, as it is looked at here. Expressions: 0 what it is, 4 how many or its number, and then */
	.set	O_ONE, 1				/* 4 the value */
	.set	O_VAR, 2				/* 4 which one */
	.set	O_FN, 3					/* 4 the function */
	.set	O_ADD, 4				/* 8 16 */
	.set	O_CMP, 5				/* 8 16 */
	.set	O_LIST, 6				/* 8.. */
	.set	O_REC, 7				/* 8 its number, -1 nobody knows  16.. in the order of its fields */
	.set	O_FLD, 8				/* 8 of what  16 the name */
	.set	O_CLO, 9				/* 4 which one */
	.set	O_TRY, 10				/* 8 */
	.set	O_APP, 11				/* 8 the function  24.. */
	.set	O_MET, 12				/* 8 of what  16 the name  24.. */
	.set	O_CALL, 13				/* 8 the function  24.. */
	.set	O_VARI, 14				/* 8.. */
	.set	O_LANG, 15				/* 8 its letter  12 where it hurts  16 its name  24.. */

	/* a function: */
	.set	F_BLOCK, 0
	.set	F_PRE, 8
	.set	F_CAP, 16				/* a byte for each variable: a closure uses it */
	.set	F_NV, 24				/* how many */
	.set	F_NP, 28
	.set	F_RT, 32				/* what its head says that it gives: 0 nothing to do  1 no text  2 Tn, Inf  3 V, for F_RU  4 a number */
	.set	F_RU, 36
	.set	F_PT, 40				/* the same of each parameter, 8 bytes: 2 Tn, Inf  3 V, for.. */
	.set	F_N, 48					/* how many rows of mk_c */
	.set	F_TOP, 52
	.set	F_OWN, 56				/* 1 it is of std or src/lang */
	.set	F_ROOT, 60				/* it is looked at by itself */
	.set	F_POST, 64
	.set	F_RET, 72				/* the variable `ret` of it */
	.set	F_SIZE, 80

	/* a closure: 0 expression 8 block 16 parameters 20 its function 24 rows of mk_c 28 the row of all 32 its variables */
	/* a row of mk_c, 32 bytes: 0 function, or FNV and closure  4 its arguments  8 of whom  12 what it gives  16 when: mk_when, DONE it
	 * stays so, or how deep it is while it is being looked at  20 1 it is being looked at 2 somebody asked meanwhile, and its mk_low from bit 8 on  24 the next one  28 where its variables start in mk_sh */
	/* who is being looked at, on the stack: */
	.set	A_UP, 0
	.set	A_F, 8
	.set	A_LINE, 12
	.set	A_GIVE, 16
	.set	A_SH, 20
	.set	A_CAP, 24
	.set	A_BRK, 32				/* 0, or where the variables of a break go: 0 1 there was one  16.. */
	.set	A_NV, 40
	.set	A_ME, 44
	.set	A_LOW, 48				/* mk_low and mk_chg of who called it */
	.set	A_CHG, 52
	.set	A_SIZE, 64
	.set	DONE, 0x7FFFFFFF

	.pushsection .bss.zz,"aw",@nobits
	.balign	8
mk_vh:	.skip	4*VH
mk_ch:	.skip	4*VH
mk_nh:	.skip	8*NH				/* the names of the language, and those of C */
mk_learnt: .skip 8
	.popsection
	.bss
	.balign	8
mk_vecs:
mk_v:	.skip	24				/* 0 where  8 bytes used  16 bytes there are */
mk_c:	.skip	24
mk_sh:	.skip	24				/* the variables that closures use: 0 the value  4 somebody asked */
mk_og:	.skip	24				/* 0 what  8 function  12 line  16 how: 0 from outside 1 a guess 2 its head says so */
mk_es:	.skip	24				/* functions that went where nobody knows who calls them */
mk_sn:	.skip	24				/* names of the function that is read: 0 hash  4 variable  8 name  16 in how many closures  20 the one before with its place in mk_sx */
mk_cb:	.skip	24				/* its F_CAP */
mk_cl:	.skip	24
mk_vecs_end:
mk_sx:	.skip	4*256				/* the last name with that hash, and one more */
mk_f:	.skip	8				/* each function: 0 not read yet */
mk_piece: .skip	8				/* how big the next piece is */
mk_room: .skip	8				/* memory for what is read: the last piece, where, its end */
mk_at:	.skip	8
mk_end:	.skip	8
mk_me:	.skip	8				/* A_ */
mk_sp:	.skip	8
mk_say:	.skip	4				/* 1 something is wrong: say it */
mk_when: .skip	4
mk_mask: .skip	4				/* how many lists the rows of mk_v and of mk_c are in, less one */
mk_asks: .skip	4				/* how many names were asked for */
mk_dirty: .skip	4				/* a variable of a closure changed, and somebody had it already: all once more */
mk_dep:	.skip	4				/* how many are being looked at, one from the other */
mk_low:	.skip	4				/* the least deep one of those that somebody asked for from here, before it was done. 0 a variable of a closure */
mk_chg:	.skip	4				/* one of them changed after that */
mk_nv:	.skip	4				/* of the function that is read */
mk_deep: .skip	4
mk_looks: .skip	4				/* it looks at something, or works it out */
mk_file: .skip	4				/* the last file that mk_own asked for, and its answer */
mk_fown: .skip	4
	.text

/* ---- memory ---------------------------------------------------------------------------------------------------------------------------------- */

/* esi more bytes, zeros, at the end of rdi > rax how many there were before */
	.type	mk_more, @function
mk_more:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movslq	%esi, %r12
	movq	8(%rbx), %rax
	addq	%r12, %rax
	cmpq	16(%rbx), %rax
	jbe	1f
	leaq	4096(%rax,%rax), %rsi
	movq	%rsi, 16(%rbx)
	movq	(%rbx), %rdi
	call	realloc@PLT
	movq	%rax, (%rbx)
1:	movq	8(%rbx), %r13
	movq	(%rbx), %rdi
	addq	%r13, %rdi
	addq	%r12, 8(%rbx)
	xorl	%eax, %eax
	movq	%r12, %rcx
	testl	$7, %ecx
	jne	3f
2:	subq	$8, %rcx
	js	4f
	movq	%rax, (%rdi,%rcx)
	jmp	2b
3:	rep stosb
4:
	movq	%r13, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* rdi bytes, zeros, that stay where they are > rax */
	.type	mk_new, @function
mk_new:
	addq	$15, %rdi
	andq	$-16, %rdi
	movq	mk_at(%rip), %rax
	leaq	(%rax,%rdi), %rcx
	cmpq	mk_end(%rip), %rcx
	ja	1f
	movq	%rcx, mk_at(%rip)
	ret
1:	pushq	%rbx
	movq	%rdi, %rbx
	movl	mk_piece(%rip), %esi		/* a small program needs little */
	leal	(%rsi,%rsi), %eax
	cmpl	$65536, %eax
	ja	11f
	movl	%eax, mk_piece(%rip)
11:	addq	%rdi, %rsi
	pushq	%rsi
	movl	$1, %edi
	call	calloc@PLT
	popq	%rsi
	movq	mk_room(%rip), %rcx
	movq	%rcx, (%rax)
	movq	%rax, mk_room(%rip)
	leaq	(%rax,%rsi), %rcx
	movq	%rcx, mk_end(%rip)
	addq	$16, %rax
	leaq	(%rax,%rbx), %rcx
	movq	%rcx, mk_at(%rip)
	popq	%rbx
	ret

/* everything goes: an image that is made after this has nothing of it */
	.type	mk_reset, @function
mk_reset:
	pushq	%rbx
	leaq	mk_vecs(%rip), %rbx
	cmpq	$0, mk_f(%rip)
	je	1f
	xorl	%eax, %eax
	leaq	mk_vh(%rip), %rdi
	movl	mk_mask(%rip), %ecx
	incl	%ecx
	rep stosl
	leaq	mk_ch(%rip), %rdi
	movl	mk_mask(%rip), %ecx
	incl	%ecx
	rep stosl
1:	movq	(%rbx), %rdi
	call	free@PLT
	movq	$0, (%rbx)
	movq	$0, 8(%rbx)
	movq	$0, 16(%rbx)
	addq	$24, %rbx
	leaq	mk_vecs_end(%rip), %rax
	cmpq	%rax, %rbx
	jb	1b
	movq	mk_f(%rip), %rdi
	call	free@PLT
	movq	$0, mk_f(%rip)
2:	movq	mk_room(%rip), %rdi
	testq	%rdi, %rdi
	je	3f
	movq	(%rdi), %rax
	movq	%rax, mk_room(%rip)
	call	free@PLT
	jmp	2b
3:	movq	$0, mk_at(%rip)
	movq	$0, mk_end(%rip)
	movq	$0, mk_me(%rip)
	movl	$0, mk_when(%rip)
	movl	$4096, mk_piece(%rip)
	popq	%rbx
	ret

/* ---- values ---------------------------------------------------------------------------------------------------------------------------------- */

/* the row of the value edi > rax. Only rax is lost */
	.macro	ROW	r
	movslq	\r, %rax
	shlq	$4, %rax
	addq	mk_v(%rip), %rax
	.endm

/* how many are one inside of the other in the value edi > eax. Only rax is lost */
mk_in:	xorl	%eax, %eax
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	movzbl	1(%rax), %eax
1:	ret

/* a row: edi what, esi edx its two parts > eax */
	.type	mk_mk, @function
mk_mk:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movl	$1, %ebp
	cmpl	$5, %ebx
	jae	4f
	cmpl	$3, %ebx
	je	3f
	movl	%r12d, %edi			/* its first part */
	call	mk_in
	cmpl	$4, %eax
	jb	1f
	call	mk_flat
	movl	%eax, %r12d
	xorl	%eax, %eax
1:	movl	%eax, %r14d
	movl	%r13d, %edi
	call	mk_in
	cmpl	$1, %ebx
	jne	2f
	cmpl	$4, %eax
	jb	2f
	call	mk_flat
	movl	%eax, %r13d
	xorl	%eax, %eax
2:	cmpl	%r14d, %eax
	cmovb	%r14d, %eax
	leal	1(%rax), %ebp
	cmpl	$4, %ebx			/* the fields of a record are at one height */
	cmove	%eax, %ebp
	jmp	5f
3:	movl	%r13d, %edi
	call	mk_in
	leal	1(%rax), %ebp
	jmp	5f
4:	cmpl	$REST, %ebx			/* as high as what is in it */
	jb	5f
	movl	%r12d, %edi
	call	mk_in
	movl	%eax, %ebp
5:	imull	$0x9E3779B1, %r12d, %r14d
	imull	$0x85EBCA6B, %r13d, %eax
	addl	%eax, %r14d
	leal	(%r14,%rbx,8), %r14d
	imull	$0x9E3779B1, %r14d, %r14d
	shrl	$20, %r14d
	andl	mk_mask(%rip), %r14d
	leaq	mk_vh(%rip), %rcx
	movl	(%rcx,%r14,4), %edi
6:	testl	%edi, %edi
	je	7f
	ROW	%edi
	cmpb	%bl, (%rax)
	jne	61f
	cmpl	4(%rax), %r12d
	jne	61f
	cmpl	8(%rax), %r13d
	je	8f
61:	movl	12(%rax), %edi
	jmp	6b
7:	leaq	mk_v(%rip), %rdi
	movl	$16, %esi
	cmpq	$0, 8(%rdi)			/* there is no row 0 */
	jne	71f
	call	mk_more
	leaq	mk_v(%rip), %rdi
	movl	$16, %esi
71:	call	mk_more
	movq	%rax, %rdi
	shrq	$4, %rdi
	addq	mk_v(%rip), %rax
	shll	$8, %ebp
	orl	%ebp, %ebx
	movl	%ebx, (%rax)
	movl	%r12d, 4(%rax)
	movl	%r13d, 8(%rax)
	leaq	mk_vh(%rip), %rcx
	movl	(%rcx,%r14,4), %edx
	movl	%edx, 12(%rax)
	movl	%edi, (%rcx,%r14,4)
8:	movl	%edi, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the marks of edi and esi, that are one thing each > eax. Of two places where they came from the first one stays */
mk_or:	movl	%edi, %ecx
	movl	%esi, %edx
	andl	$ORG, %ecx
	andl	$ORG, %edx
	movl	%edi, %eax
	orl	%esi, %eax
	andl	$0x80001FFF, %eax
	testl	%ecx, %ecx
	je	1f
	testl	%edx, %edx
	je	2f
	cmpl	%ecx, %edx
	jae	2f
1:	movl	%edx, %ecx
2:	orl	%ecx, %eax
	ret

/* all that is in the value edi, as one thing > eax. Keeps edi. A function that is there may be called by anybody, with anything */
	.type	mk_flat, @function
mk_flat:
	movl	%edi, %eax
	testl	%edi, %edi
	js	9f
	movl	$CLEAN, %eax
	je	9f
	pushq	%rdi
	pushq	%rbx
	pushq	%r12
	movl	%edi, %ebx
	movl	$CLEAN, %r12d
1:	testl	%ebx, %ebx
	je	8f
	js	7f
	ROW	%ebx
	movzbl	(%rax), %ecx
	cmpl	$3, %ecx
	je	3f
	cmpl	$5, %ecx
	je	5f
	movl	4(%rax), %edi
	call	mk_flat
	movl	%eax, %edi
	movl	%r12d, %esi
	call	mk_or
	movl	%eax, %r12d
	ROW	%ebx
	cmpb	$2, (%rax)
	je	8f
3:	movl	8(%rax), %ebx
	jmp	1b
5:	movl	4(%rax), %edx			/* it goes to mk_es, once */
	movl	8(%rax), %ebx
	ROW	%edx
	btsl	$16, (%rax)
	jc	1b
	pushq	%rdx
	leaq	mk_es(%rip), %rdi
	movl	$4, %esi
	call	mk_more
	addq	mk_es(%rip), %rax
	popq	%rdx
	movl	%edx, (%rax)
	jmp	1b
7:	movl	%ebx, %edi
	movl	%r12d, %esi
	call	mk_or
	movl	%eax, %r12d
8:	movl	%r12d, %eax
	popq	%r12
	popq	%rbx
	popq	%rdi
9:	ret

/* what may be edi or esi > eax */
	.type	mk_j, @function
mk_j:
	movl	%edi, %eax
	cmpl	%esi, %edi
	je	9f
	testl	%esi, %esi
	je	9f
	movl	%esi, %eax
	testl	%edi, %edi
	je	9f
	jns	1f
	testl	%esi, %esi
	js	mk_or
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movl	%esi, %r12d
	testl	%ebx, %ebx
	js	7f
	testl	%r12d, %r12d
	js	7f
	ROW	%ebx
	movq	%rax, %rcx
	ROW	%r12d
	movzbl	(%rcx), %r13d
	movzbl	(%rax), %edx
	cmpl	$LIT, %r13d
	jae	6f
	cmpl	$LIT, %edx
	jae	6f
	cmpl	%edx, %r13d
	jne	2f
	cmpl	$5, %r13d
	je	5f
	cmpl	$3, %r13d
	jne	11f
	movl	4(%rax), %edx
	cmpl	4(%rcx), %edx
	jne	3f
	pushq	%rdx
	jmp	12f
11:	movl	4(%rcx), %edi
	movl	4(%rax), %esi
	call	mk_j
	pushq	%rax
12:	ROW	%ebx
	movl	8(%rax), %edi
	ROW	%r12d
	movl	8(%rax), %esi
	call	mk_j
	cmpl	$1, %r13d			/* one of two lists has nothing: what comes next may be the first thing */
	jne	13f
	movl	%eax, %r13d
	movl	%ebx, %edi
	call	mk_empty
	je	14f
	movl	%r12d, %edi
	call	mk_empty
14:	movl	%r13d, %eax
	movl	$1, %r13d
	jne	13f
	movl	%eax, %edi
	movl	$P_NONE, %esi
	call	mk_next
13:	movl	%eax, %edx
	popq	%rsi
	movl	%r13d, %edi
	call	mk_mk
	jmp	8f
7:	testl	%ebx, %ebx			/* one is one thing: it goes to r12 */
	jns	71f
	xchgl	%ebx, %r12d
71:	ROW	%ebx
	movzbl	(%rax), %r13d
	cmpl	$LIT, %r13d
	jb	2f
	cmpl	$REST, %r13d
	jae	63f
	testl	$M_ALL, %r12d			/* a text that is written, or another clean one: it may still be the first */
	movl	%ebx, %eax
	je	8f
	jmp	3f
6:	cmpl	$REST, %r13d
	jae	61f
	cmpl	$REST, %edx
	jae	62f
	cmpl	$LIT, %r13d
	jb	3f
	cmpl	$LIT, %edx
	jb	3f
	orl	%r13d, %edx
	movl	%edx, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	mk_mk
	jmp	8f
61:	cmpl	$REST, %edx
	jb	63f
	movl	%r13d, %edi			/* of both, but P_DONE has to be in each one */
	xorl	%edx, %edi
	andl	$P_DONE, %edi
	orl	%edx, %r13d
	xorl	%edi, %r13d
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	pushq	4(%rcx)
	pushq	4(%rax)
	call	mk_j
	popq	%rsi
	popq	%rdi
	jmp	64f
62:	xchgl	%ebx, %r12d			/* ebx has the row of the others of a list, r12 is more of them */
	movl	%edx, %r13d
63:	andl	$~P_DONE, %r13d
	ROW	%ebx
	movl	4(%rax), %edi
	movl	8(%rax), %eax
	movl	%r12d, %esi
64:	pushq	%rax
	call	mk_j
	movl	%eax, %esi
	popq	%rdx
	movl	%r13d, %edi
	call	mk_mk
	jmp	8f
2:	movl	%ebx, %edi			/* [] and something is that something */
	call	mk_empty
	movl	%r12d, %eax
	je	8f
	movl	%r12d, %edi
	call	mk_empty
	movl	%ebx, %eax
	je	8f
3:	movl	%ebx, %edi
	call	mk_flat
	movl	%eax, %ebx
	movl	%r12d, %edi
	call	mk_flat
	movl	%eax, %esi
	movl	%ebx, %edi
	call	mk_or
	jmp	8f
5:	movl	4(%rcx), %esi			/* functions: the ones of both, the last row first */
	movl	8(%rcx), %edi
	movl	4(%rax), %edx
	cmpl	%edx, %esi
	je	53f
	ja	52f
	movl	%edx, %r13d
	movl	8(%rax), %esi
	movl	%ebx, %edi
	jmp	54f
52:	movl	%esi, %r13d
	movl	%r12d, %esi
	jmp	54f
53:	movl	%esi, %r13d
	movl	8(%rax), %esi
54:	call	mk_j
	movl	%eax, %edx
	movl	%r13d, %esi
	movl	$5, %edi
	call	mk_mk
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
/* is the value edi []? > ZF */
mk_empty:
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	1f
	movl	4(%rax), %ecx
	orl	8(%rax), %ecx
	ret
1:	orl	$1, %eax
	ret

/* the others of a list, edi, and P_ esi is known of what comes next: it may be shorter, and P_DONE is only what is sure > eax */
mk_next:
	xorl	%edx, %edx
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$REST, (%rax)
	jb	1f
	movzbl	(%rax), %ecx
	andl	$~P_DONE, %ecx
	orl	%ecx, %esi
	movl	8(%rax), %edx
	movl	4(%rax), %edi
1:	orl	$REST, %esi
	xchgl	%edi, %esi
	jmp	mk_mk
/* the others of a list, edi, as they are > eax. Only rax is lost */
mk_others:
	movl	%edi, %eax
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$REST, (%rax)
	movl	4(%rax), %eax
	cmovb	%edi, %eax
1:	ret
/* the command of a shell in the list edi, 0 there is none that is known > eax */
mk_cmd:
	xorl	%eax, %eax
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$1, (%rax)
	movl	8(%rax), %ecx
	movl	$0, %eax
	jne	1f
	testl	%ecx, %ecx
	jle	1f
	ROW	%ecx
	cmpb	$REST, (%rax)
	movl	8(%rax), %eax
	movl	$0, %ecx
	cmovb	%ecx, %eax
1:	ret

/* the list edi (1) and esi after it > eax */
	.type	mk_push, @function
mk_push:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%esi, %r12d
	ROW	%edi
	movl	4(%rax), %ebx			/* the first one */
	movl	8(%rax), %edi
	xorl	%r13d, %r13d			/* P_ */
	xorl	%r14d, %r14d			/* the command */
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	movzbl	(%rax), %ecx
	cmpl	$REST, %ecx
	jb	1f
	leal	-REST(%rcx), %r13d
	movl	8(%rax), %r14d
	movl	4(%rax), %edi
1:	testl	%ebx, %ebx
	jne	2f
	movl	%r12d, %ebx
	movl	%r12d, %eax
	jmp	3f
2:	movl	%r12d, %esi
	call	mk_j
	testl	$P_NONE, %r13d
	je	3f
	movl	%eax, %ebp
	movl	%ebx, %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %ebx
	movl	%ebp, %eax
3:	movl	%eax, %ebp			/* the others */
	xorl	%ecx, %ecx			/* L_ */
	testl	%r12d, %r12d
	jle	4f
	ROW	%r12d
	movzbl	(%rax), %eax
	leal	-LIT(%rax), %edx
	cmpl	$REST-LIT, %edx
	cmovb	%edx, %ecx
4:	andl	$~P_NONE, %r13d
	movl	%r13d, %edx			/* what is known after it: edx */
	testl	$P_WIN, %r13d
	je	41f
	movl	%ecx, %eax
	andl	$L_FILE|L_DASH, %eax
	cmpl	$L_FILE, %eax
	jne	6f
	andl	$~P_WIN, %edx
	orl	$P_DONE, %edx
41:	testl	$P_CMD, %r13d
	je	42f
	testl	$L_DASH, %ecx
	jne	42f
	andl	$~P_CMD, %edx
	orl	$P_DONE, %edx
	jmp	6f
42:	testl	$P_SH, %r13d
	je	44f
	testl	$L_DASH, %ecx
	je	43f
	testl	$L_FILE, %ecx
	je	421f
	orl	$P_NAME, %edx
421:	testl	$L_OPT, %ecx
	je	44f
	andl	$~(P_SH|P_NAME), %edx
	orl	$P_CMD, %edx
	jmp	7f
43:	testl	$L_SH, %ecx			/* execl("/bin/sh","sh",..), busybox sh */
	jne	44f
	btrl	$5, %edx			/* P_NAME */
	jc	44f
	andl	$~P_SH, %edx
	orl	$P_DONE, %edx
44:	testl	$P_DONE, %r13d
	jne	7f
	testl	$L_SH, %ecx
	je	45f
	orl	$P_SH, %edx
45:	testl	$L_WIN, %ecx
	je	7f
	orl	$P_WIN, %edx
	jmp	7f
6:	movl	%edx, %r13d			/* r12 is a command, or a part of it */
	movl	%r12d, %edi
	call	mk_flat
	movl	%eax, %edi
	movl	%r14d, %esi
	call	mk_j
	movl	%eax, %r14d
	movl	%r13d, %edx
7:	movl	%edx, %eax
	orl	%r14d, %eax
	movl	%ebp, %eax
	je	8f
	leal	REST(%rdx), %edi
	movl	%ebp, %esi
	movl	%r14d, %edx
	call	mk_mk
8:	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$1, %edi
	call	mk_mk
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* one of the things that are in the value edi > eax */
	.type	mk_elem, @function
mk_elem:
	movl	%edi, %eax
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	movzbl	(%rax), %ecx
	movl	8(%rax), %esi
	movl	4(%rax), %eax
	cmpl	$2, %ecx
	je	9f
	cmpl	$1, %ecx
	jne	1f
	movl	%eax, %ecx
	movl	%esi, %edi
	call	mk_others
	movl	%eax, %esi
	movl	%ecx, %edi
	jmp	mk_j
1:	cmpl	$3, %ecx
	jne	mk_flat
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	movl	%esi, %ebx
	xorl	%r12d, %r12d
2:	testl	%ebx, %ebx
	je	3f
	ROW	%ebx
	movl	8(%rax), %ebx
	movl	4(%rax), %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %r12d
	jmp	2b
3:	movl	%r12d, %eax
	popq	%r12
	popq	%r12
	popq	%rbx
9:	ret

/* what rdi (a name) gives, that comes from outside, esi 0; 1 a guess; 2 its head says so > eax */
	.type	mk_from, @function
mk_from:
	movl	$CLEAN|M_ALL, %eax
	cmpl	$0, mk_say(%rip)
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	mk_me(%rip), %r13
	movl	$24, %eax			/* there is no row 0 */
1:	cmpq	mk_og+8(%rip), %rax
	jae	3f
	movq	mk_og(%rip), %rcx
	addq	%rax, %rcx
	cmpq	(%rcx), %rbx
	jne	2f
	movl	A_F(%r13), %edx
	cmpl	8(%rcx), %edx
	jne	2f
	movl	A_LINE(%r13), %edx
	cmpl	12(%rcx), %edx
	je	8f
2:	addq	$24, %rax
	jmp	1b
3:	leaq	mk_og(%rip), %rdi
	movl	$24, %esi
	cmpq	$0, 8(%rdi)
	jne	4f
	call	mk_more
	leaq	mk_og(%rip), %rdi
	movl	$24, %esi
4:	call	mk_more
	movq	mk_og(%rip), %rcx
	addq	%rax, %rcx
	movq	%rbx, (%rcx)
	movl	A_F(%r13), %edx
	movl	%edx, 8(%rcx)
	movl	A_LINE(%r13), %edx
	movl	%edx, 12(%rcx)
	movl	%r12d, 16(%rcx)
8:	xorl	%edx, %edx
	movl	$24, %ecx
	divq	%rcx
	shll	$13, %eax
	andl	$ORG, %eax
	orl	$CLEAN|M_ALL, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret

/* ---- names of the language ------------------------------------------------------------------------------------------------------------------- */

/* the name rdi; esi 1 of a C function > rax its row in mk_names, 0 none: -2 its letter  -1 where it hurts */
	.type	mk_name, @function
mk_name:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movl	%esi, %r13d
	cmpl	$0, mk_learnt(%rip)
	je	5f
1:	movq	%r12, %rdi
	call	rk_hash
	movl	%eax, %ebx
2:	andl	$NH-1, %ebx
	leaq	mk_nh(%rip), %rax
	movq	(%rax,%rbx,8), %rax
	testq	%rax, %rax
	je	9f
	incl	%ebx
	cmpb	$'A', -2(%rax)			/* those of C have capital letters */
	setae	%cl
	cmpb	$'Z', -2(%rax)
	setbe	%dl
	andb	%dl, %cl
	cmpb	%r13b, %cl
	jne	2b
	movq	%rax, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2b
	decl	%ebx
	andl	$NH-1, %ebx
	leaq	mk_nh(%rip), %rax
	movq	(%rax,%rbx,8), %rax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
5:	incl	mk_asks(%rip)			/* a small program asks for a few: they are looked for one by one */
	cmpl	$6, mk_asks(%rip)
	ja	55f
	leaq	mk_names(%rip), %rbx
	testl	%r13d, %r13d
	je	51f
	leaq	mk_namec(%rip), %rbx
51:	movzbl	(%r12), %ecx
52:	cmpb	$0, (%rbx)
	je	54f
	addq	$2, %rbx
	cmpb	(%rbx), %cl
	je	56f
53:	incq	%rbx
	cmpb	$0, -1(%rbx)
	jne	53b
	jmp	52b
54:	xorl	%eax, %eax
	jmp	9b
56:	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	strcmp@PLT
	movzbl	(%r12), %ecx
	testl	%eax, %eax
	jne	53b
	movq	%rbx, %rax
	jmp	9b
55:	movl	$1, mk_learnt(%rip)
	leaq	mk_names(%rip), %rbx
	call	6f
	leaq	mk_namec(%rip), %rbx
	call	6f
	jmp	1b
6:	cmpb	$0, (%rbx)
	je	8f
	leaq	2(%rbx), %rdi
	call	rk_hash
	leaq	1(%rcx), %r8			/* the next one */
	leaq	mk_nh(%rip), %rcx
7:	andl	$NH-1, %eax
	cmpq	$0, (%rcx,%rax,8)
	leaq	1(%rax), %rax
	jne	7b
	movq	%rdi, -8(%rcx,%rax,8)
	movq	%r8, %rbx
	jmp	6b
8:	ret

/* the text rdi, that is written, in a list that starts a program > eax L_, 0 nothing. Keeps rdi */
	.type	mk_lit, @function
mk_lit:
	movzbl	(%rdi), %eax
	cmpl	$'-', %eax
	je	5f
	cmpl	$'+', %eax
	je	5f
	xorl	%eax, %eax
	movq	%rdi, %rsi			/* after the last / or \ */
	movq	%rdi, %rdx
1:	movzbl	(%rdx), %ecx
	incq	%rdx
	cmpl	$'/', %ecx
	je	11f
	cmpl	$'\\', %ecx
	jne	12f
11:	movq	%rdx, %rsi
12:	testl	%ecx, %ecx
	jne	1b
	leaq	mk_shells(%rip), %r8
2:	cmpb	$0, (%r8)			/* one of them, or with .exe, in small letters or in big ones */
	je	9f
	xorl	%ecx, %ecx
3:	movzbl	(%rsi,%rcx), %edx
	leal	-'A'(%rdx), %r9d
	cmpl	$25, %r9d
	ja	31f
	orl	$32, %edx
31:	movzbl	1(%r8,%rcx), %r9d
	incq	%rcx
	testl	%r9d, %r9d
	je	4f
	cmpl	%r9d, %edx
	je	3b
32:	cmpb	$0, (%r8,%rcx)			/* the next one: rcx may be at any letter of it */
	leaq	1(%rcx), %rcx
	jne	32b
	addq	%rcx, %r8
	jmp	2b
4:	testl	%edx, %edx
	je	41f
	movq	%rcx, %r9
	.irp	x, 46, 101, 120, 101		/* .exe */
	cmpl	$\x, %edx
	jne	32b
	movzbl	(%rsi,%r9), %edx
	incq	%r9
	orl	$32, %edx
	.endr
	cmpl	$32, %edx
	jne	32b
41:	movzbl	(%r8), %eax
	ret
5:	movl	$L_DASH, %eax			/* one dash and up to eight letters, with a c among them: sh takes them one by one */
	movl	$1, %ecx
6:	movzbl	(%rdi,%rcx), %edx
	testl	%edx, %edx
	je	7f
	cmpl	$'c', %edx
	jne	61f
	orl	$L_OPT, %eax
61:	orl	$32, %edx
	subl	$'a', %edx
	cmpl	$25, %edx
	ja	8f
	incl	%ecx
	cmpl	$9, %ecx
	jbe	6b
8:	movl	$L_DASH, %eax
9:	ret
7:	movzbl	-1(%rdi,%rcx), %edx
	orl	$32, %edx
	cmpl	$'o', %edx			/* -o pipefail */
	jne	71f
	orl	$L_FILE, %eax
	ret
71:	cmpl	$5, %ecx
	jne	9b
	movl	1(%rdi), %edx
	orl	$0x20202020, %edx
	cmpl	$'f'|'i'<<8|'l'<<16|'e'<<24, %edx
	jne	9b
	movl	$L_FILE, %eax
	ret

/* the text rdi, that is written > eax its value: what a C function with that name does */
	.type	mk_text, @function
mk_text:
	movzbl	(%rdi), %eax
	leal	-'a'(%rax), %ecx
	cmpl	$25, %ecx
	jbe	1f
	cmpl	$'_', %eax
	jne	8f
1:	movl	$1, %esi
	call	mk_name
	testq	%rax, %rax
	je	8f
	movzbl	-2(%rax), %ecx
	movl	$0x80000000|M_ADR, %eax
	cmpl	$'A', %ecx
	je	9f
	movl	$0x80000000, %eax		/* B what it gives has a text of ours */
	cmpl	$'B', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_OUT, %eax	/* C it reads it from memory */
	cmpl	$'C', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_FP, %eax
	cmpl	$'P', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_FPA, %eax
	cmpl	$'Q', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_FPB, %eax
	cmpl	$'R', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_FG, %eax
	cmpl	$'G', %ecx
	je	9f
	movl	$0x80000000|M_ADR|M_FX, %eax
	ret
8:	movl	$CLEAN, %eax
9:	ret

/* the function that is called rdi there > eax its number, -1 none: one of the language, or nothing */
	.type	mk_who, @function
mk_who:
	pushq	%rbx
	subq	$16, %rsp
	movq	%rdi, %rbx
	call	mk_point
	testq	%rax, %rax
	jne	2f
	movq	%rbx, %rdi
	call	rk_hash
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	8f
	leaq	rk_ch(%rip), %rcx
	btl	%eax, (%rcx)
	jnc	2f
	movq	%rbx, %rdi
	call	cs_core
	testl	%eax, %eax
	jne	8f
2:	movq	%rbx, %rdi
	call	find_fn
	testq	%rax, %rax
	je	8f
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	jmp	9f
8:	movl	$-1, %eax
9:	addq	$16, %rsp
	popq	%rbx
	ret
/* the last point of the name rdi > rax, 0 it has none */
mk_point:
	xorl	%eax, %eax
1:	movzbl	(%rdi), %ecx
	cmpl	$'.', %ecx
	cmove	%rdi, %rax
	incq	%rdi
	testl	%ecx, %ecx
	jne	1b
	ret

/* is rdi a variant of an enum, or Some, Ok, Err? > eax */
	.type	mk_vari, @function
mk_vari:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	leaq	mk_pn(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	jne	9f
	xorl	%r12d, %r12d
1:	cmpl	nenums(%rip), %r12d
	jge	8f
	leaq	(%r12,%r12,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movslq	16(%rax), %r13
2:	decq	%r13
	js	3f
	leaq	(%r12,%r12,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movq	8(%rax), %rax
	movq	(%rax,%r13,8), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	jne	2b
	movl	$1, %eax
	jmp	9f
3:	incq	%r12
	jmp	1b
8:	xorl	%eax, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ---- the program is read: its tree becomes the one of here ------------------------------------------------------------------------------------ */

/* the variable called rdi > eax its number, -1 it is none. In a closure, one that is not of it is marked in mk_cb */
	.type	mk_slot, @function
mk_slot:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	call	rk_hash
	movl	%eax, %r13d
	movzbl	%al, %eax
	leaq	mk_sx(%rip), %rcx
	movl	(%rcx,%rax,4), %ebx
1:	testl	%ebx, %ebx
	je	8f
	leaq	-3(%rbx,%rbx,2), %rbx
	shlq	$3, %rbx
	addq	mk_sn(%rip), %rbx
	cmpl	(%rbx), %r13d
	jne	2f
	movq	8(%rbx), %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	je	3f
2:	movl	20(%rbx), %ebx
	jmp	1b
3:	movl	4(%rbx), %eax
	movl	mk_deep(%rip), %ecx
	cmpl	16(%rbx), %ecx
	je	9f
	movq	mk_cb(%rip), %rcx
	movb	$1, (%rcx,%rax)
	jmp	9f
8:	movl	$-1, %eax
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a variable more, called rdi > eax its number */
	.type	mk_var, @function
mk_var:
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	movq	%rdi, %rbx
	leaq	mk_cb(%rip), %rdi
	movl	$1, %esi
	call	mk_more
	leaq	mk_sn(%rip), %rdi
	movl	$24, %esi
	call	mk_more
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	rk_hash
	addq	mk_sn(%rip), %r12
	movl	%eax, (%r12)
	movq	%rbx, 8(%r12)
	movzbl	%al, %ecx
	leaq	mk_sx(%rip), %rax
	leaq	(%rax,%rcx,4), %rcx
	movl	(%rcx), %eax
	movl	%eax, 20(%r12)
	movq	mk_sn+8(%rip), %rax
	pushq	%rcx
	xorl	%edx, %edx
	movl	$24, %ecx
	divq	%rcx
	popq	%rcx
	movl	%eax, (%rcx)
	movl	mk_deep(%rip), %eax
	movl	%eax, 16(%r12)
	movl	mk_nv(%rip), %eax
	movl	%eax, 4(%r12)
	incl	mk_nv(%rip)
	popq	%r12
	popq	%r12
	popq	%rbx
	ret

/* a value is given to rdi somewhere in the function, 0 to nobody: it is a variable of it, also in what goes before */
	.type	mk_know, @function
mk_know:
	testq	%rdi, %rdi
	je	9f
	cmpw	$'_', (%rdi)
	je	9f
	pushq	%rdi
	call	mk_slot
	popq	%rdi
	testl	%eax, %eax
	js	mk_var
9:	ret

/* the names that get a value in the expression rdi, that is in its closures, in the pattern rdi, and in the esi statements rdi */
	.type	mk_pe, @function
mk_pe:
	testq	%rdi, %rdi
	je	9f
	movl	(%rdi), %eax
	cmpl	$2, %eax
	jbe	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	movq	32(%rbx), %r12
	movl	40(%rbx), %r13d
	cmpl	$3, %eax
	je	3f
	cmpl	$10, %eax
	je	3f
	cmpl	$13, %eax
	je	1f
	cmpl	$7, %eax
	je	4f
	cmpl	$11, %eax
	je	5f
	cmpl	$15, %eax
	je	5f
	cmpl	$12, %eax
	jne	8f
	movq	%r12, %rdi			/* a closure */
	movl	%r13d, %esi
	call	mk_ps
	jmp	5f
1:	movq	48(%rbx), %rdi
	call	mk_pe
	jmp	3f
2:	movq	48(%rbx), %rdi
	call	mk_pe
	movq	56(%rbx), %rdi
	call	mk_pe
	jmp	8f
4:	movq	72(%rbx), %r12
	movl	80(%rbx), %r13d
3:	decl	%r13d
	js	8f
	movq	(%r12), %rdi
	addq	$8, %r12
	call	mk_pe
	jmp	3b
5:	movq	48(%rbx), %rdi
	call	mk_pe
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
	.type	mk_pp, @function
mk_pp:
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	movq	%rdi, %rbx
	movslq	40(%rbx), %r12
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	2f
	cmpl	$15, %eax
	je	1f
	cmpl	$2, %eax
	jne	9f
	movq	16(%rbx), %rdi
	call	mk_know
	jmp	9f
1:	decq	%r12
	js	9f
	movq	24(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	mk_pp
	jmp	1b
2:	decq	%r12
	js	9f
	movq	32(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	cmpb	$'#', (%rdi)
	je	2b
	call	mk_know
	jmp	2b
9:	popq	%r12
	popq	%r12
	popq	%rbx
	ret
	.type	mk_ps, @function
mk_ps:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	testq	%rdi, %rdi
	je	9f
1:	decq	%rbp
	js	9f
	movl	(%rbx), %eax
	decl	%eax
	cmpl	$1, %eax
	ja	2f
	movq	8(%rbx), %rdi
	call	mk_know
2:	movq	112(%rbx), %rdi
	call	mk_know
	movq	16(%rbx), %rdi
	call	mk_pe
	movq	24(%rbx), %rdi
	call	mk_pe
	movq	120(%rbx), %rdi
	call	mk_pe
	movslq	104(%rbx), %r12
3:	decq	%r12
	js	4f
	movq	80(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	call	mk_pp
	movq	88(%rbx), %rax
	movq	(%rax,%r12,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r12,4), %esi
	call	mk_ps
	jmp	3b
4:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	mk_ps
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	mk_ps
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	mk_ps
	subq	$-128, %rbx
	jmp	1b
9:	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* an expression of here: edi what, esi the number at 4, edx bytes more than 8 > rax */
	.type	mk_node, @function
mk_node:
	pushq	%rdi
	pushq	%rsi
	subq	$8, %rsp
	leal	8(%rdx), %edi
	call	mk_new
	addq	$8, %rsp
	popq	%rsi
	popq	%rdi
	movl	%edi, (%rax)
	movl	%esi, 4(%rax)
	ret

/* the edx expressions rsi go to rdi */
	.type	mk_these, @function
mk_these:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	%edx, %r13d
1:	decl	%r13d
	js	2f
	movq	(%r12), %rdi
	call	mk_read
	movq	%rax, (%rbx)
	addq	$8, %r12
	addq	$8, %rbx
	jmp	1b
2:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the expression rdi > rax, 0 of none */
	.type	mk_read, @function
mk_read:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rdi, %rbx
	movl	(%rbx), %eax
	leaq	mk_plain(%rip), %r12
	cmpl	$15, %eax
	ja	.Lmr_out
	leaq	.Lmr_t(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lmr_t:	.long	.Lmr_out-.Lmr_t, .Lmr_text-.Lmr_t, .Lmr_name-.Lmr_t, .Lmr_call-.Lmr_t, .Lmr_two-.Lmr_t, .Lmr_two-.Lmr_t, .Lmr_odd-.Lmr_t, .Lmr_list-.Lmr_t
	.long	.Lmr_out-.Lmr_t, .Lmr_out-.Lmr_t, .Lmr_rec-.Lmr_t, .Lmr_fld-.Lmr_t, .Lmr_clo-.Lmr_t, .Lmr_app-.Lmr_t, .Lmr_odd-.Lmr_t, .Lmr_try-.Lmr_t
	.text
.Lmr_odd:					/* nothing that the language has */
	movl	$O_ONE, %edi
	movl	$CLEAN|M_ALL, %esi
	xorl	%edx, %edx
	call	mk_node
	movq	%rax, %r12
	jmp	.Lmr_out
.Lmr_text:
	movq	16(%rbx), %rdi
	call	mk_lit
	testl	%eax, %eax
	je	11f
	leal	LIT(%rax), %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	mk_mk
	jmp	12f
11:	call	mk_text
	cmpl	$CLEAN, %eax
	je	.Lmr_out
12:	movl	%eax, %esi
	movl	$O_ONE, %edi
1:	xorl	%edx, %edx
	call	mk_node
	movq	%rax, %r12
	jmp	.Lmr_out
.Lmr_name:
	movq	16(%rbx), %rdi
	call	mk_slot
	movl	%eax, %esi
	movl	$O_VAR, %edi
	testl	%eax, %eax
	jns	1b
	movq	16(%rbx), %rdi			/* a function, as a value */
	call	mk_who
	movl	%eax, %esi
	movl	$O_FN, %edi
	testl	%eax, %eax
	jns	1b
	jmp	.Lmr_out			/* None, a variant with nothing */
.Lmr_two:
	movl	$O_ADD, %edi
	cmpl	$4, (%rbx)
	je	2f
	movl	$O_CMP, %edi
	movl	$1, mk_looks(%rip)
2:	movl	$2, %esi
	movl	$16, %edx
	call	mk_node
	movq	%rax, %r12
	leaq	48(%rbx), %rsi
	movl	$2, %edx
	leaq	8(%r12), %rdi
	call	mk_these
	jmp	.Lmr_out
.Lmr_list:
	movl	80(%rbx), %esi
	movl	$O_LIST, %edi
	leal	(,%rsi,8), %edx
	call	mk_node
	movq	%rax, %r12
	leaq	8(%r12), %rdi
	movq	72(%rbx), %rsi
	movl	80(%rbx), %edx
	call	mk_these
	jmp	.Lmr_out
.Lmr_try:
	movl	$O_TRY, %edi
	movl	$1, %esi
	movl	$8, %edx
	call	mk_node
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	call	mk_read
	movq	%rax, 8(%r12)
	jmp	.Lmr_out
.Lmr_fld:
	movl	$O_FLD, %edi
	movl	$1, %esi
	movl	$16, %edx
	call	mk_node
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	call	mk_read
	movq	%rax, 8(%r12)
	movq	16(%rbx), %rax
	movq	%rax, 16(%r12)
	jmp	.Lmr_out
.Lmr_rec:					/* P{a:1 b:2} */
	movl	$O_REC, %edi
	movl	40(%rbx), %esi
	leal	8(,%rsi,8), %edx
	call	mk_node
	movq	%rax, %r12
	leaq	16(%r12), %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	call	mk_these
	movq	$-1, 8(%r12)
	movq	16(%rbx), %rdi
	movq	chk_mod(%rip), %rsi
	call	rk_of
	movl	%eax, %edi
	call	rk_isrec
	jne	.Lmr_out
	movslq	4(%rax), %r13
	movq	%r13, %rax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	movslq	24(%rax), %rcx
	cmpl	40(%rbx), %ecx
	jne	.Lmr_out
	movq	8(%rax), %r14			/* its fields, and here they are as they were written */
	movl	$O_REC, %edi
	movl	40(%rbx), %esi
	leal	8(,%rsi,8), %edx
	call	mk_node
	movq	%rax, %r15
	movq	%r13, 8(%r15)
	xorl	%r13d, %r13d
3:	cmpl	40(%rbx), %r13d
	jge	6f
	movslq	40(%rbx), %rcx
4:	decq	%rcx
	js	.Lmr_out
	pushq	%rcx
	pushq	%rcx
	movq	24(%rbx), %rax
	movq	(%rax,%rcx,8), %rdi
	movq	(%r14,%r13,8), %rsi
	call	qcmp
	popq	%rcx
	popq	%rcx
	testl	%eax, %eax
	jne	4b
	movq	16(%r12,%rcx,8), %rax
	movq	%rax, 16(%r15,%r13,8)
	incq	%r13
	jmp	3b
6:	movq	%r15, %r12
	jmp	.Lmr_out
.Lmr_clo:					/* |a| e */
	movl	8(%rbx), %eax
	leaq	32(,%rax,4), %rdi
	call	mk_new
	movq	%rax, %r13
	movl	8(%rbx), %eax
	movl	%eax, 16(%r13)
	movq	chk_fn(%rip), %rax
	subq	fns(%rip), %rax
	xorl	%edx, %edx
	movl	$96, %ecx
	divq	%rcx
	movl	%eax, 20(%r13)
	leaq	mk_cl(%rip), %rdi
	movl	$8, %esi
	call	mk_more
	movq	mk_cl(%rip), %rcx
	movq	%r13, (%rcx,%rax)
	shrq	$3, %rax
	movl	%eax, %esi
	movl	$O_CLO, %edi
	xorl	%edx, %edx
	call	mk_node
	movq	%rax, %r12
	pushq	mk_sn+8(%rip)
	pushq	mk_sn+8(%rip)
	incl	mk_deep(%rip)
	xorl	%r14d, %r14d
7:	cmpl	16(%r13), %r14d
	jge	8f
	movq	16(%rbx), %rax
	movq	(%rax,%r14,8), %rdi
	call	mk_var
	movl	%eax, 32(%r13,%r14,4)
	incq	%r14
	jmp	7b
8:	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	mk_block
	movq	%rax, 8(%r13)
	movq	48(%rbx), %rdi
	call	mk_read
	movq	%rax, (%r13)
	decl	mk_deep(%rip)
	popq	%rax
	popq	%r14				/* its names go */
81:	movq	mk_sn+8(%rip), %rax
	cmpq	%r14, %rax
	je	.Lmr_out
	subq	$24, %rax
	movq	%rax, mk_sn+8(%rip)
	addq	mk_sn(%rip), %rax
	movzbl	(%rax), %ecx
	movl	20(%rax), %edx
	leaq	mk_sx(%rip), %rax
	movl	%edx, (%rax,%rcx,4)
	jmp	81b
	jmp	.Lmr_out
.Lmr_app:					/* e(a), and e.m(a) */
	movl	$1, mk_looks(%rip)
	movq	48(%rbx), %r14
	movl	$O_APP, %edi
	movl	$O_MET, %eax
	cmpl	$11, (%r14)
	cmove	%eax, %edi
	movl	40(%rbx), %esi
	leal	16(,%rsi,8), %edx
	call	mk_node
	movq	%rax, %r12
	movq	%r14, %rdi
	cmpl	$11, (%r14)
	jne	1f
	movq	16(%r14), %rax
	movq	%rax, 16(%r12)
	movq	48(%r14), %rdi
1:	call	mk_read
	movq	%rax, 8(%r12)
.Lmr_args:
	leaq	24(%r12), %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	call	mk_these
	jmp	.Lmr_out
.Lmr_call:					/* f(a), and v.m(a) */
	movq	24(%rbx), %r13
	movl	$O_LANG, %edi
	movl	40(%rbx), %esi
	leal	16(,%rsi,8), %edx
	call	mk_node
	movq	%rax, %r12
	movq	%r13, 16(%r12)
	leaq	n_asf(%rip), %rax
	movl	$'u', 8(%r12)
	cmpq	%rax, %r13
	je	.Lmr_args
	movq	%r13, %rdi			/* a closure */
	call	mk_slot
	testl	%eax, %eax
	js	2f
	movl	$O_APP, (%r12)
1:	movl	$1, mk_looks(%rip)
	movl	%eax, %esi
	movl	$O_VAR, %edi
	xorl	%edx, %edx
	call	mk_node
	movq	%rax, 8(%r12)
	jmp	.Lmr_args
2:	movq	%r13, %rdi
	call	mk_who
	testl	%eax, %eax
	js	3f
	movl	$1, mk_looks(%rip)
	movl	$O_CALL, (%r12)
	movslq	%eax, %rax
	movq	%rax, 8(%r12)
	jmp	.Lmr_args
3:	movq	%r13, %rdi
	call	mk_point
	movq	%rax, %r14
	testq	%rax, %rax
	je	4f
	movb	$0, (%r14)
	movq	%r13, %rdi
	call	mk_slot
	movb	$'.', (%r14)
	incq	%r14
	movq	%r14, 16(%r12)
	movl	$O_MET, (%r12)
	testl	%eax, %eax
	jns	1b
	movq	%r13, 16(%r12)
	movq	%r14, %rdi
	call	mk_vari
	movl	$'s', 8(%r12)
	jmp	41f
4:	movq	%r13, %rdi
	xorl	%esi, %esi
	call	mk_name
	testq	%rax, %rax
	je	5f
	movzbl	-2(%rax), %ecx
	movl	%ecx, 8(%r12)
	movzbl	-1(%rax), %ecx
	movl	%ecx, 12(%r12)
	movl	$O_LANG, (%r12)
	cmpl	$'j', 8(%r12)			/* joining, and saying, is not looking: E342 */
	jne	6f
	movl	$'u', 8(%r12)
	jmp	.Lmr_args
6:	movl	$1, mk_looks(%rip)
	cmpl	$'g', 8(%r12)			/* get(xs,0): which one it is, is kept */
	jne	.Lmr_args
	leaq	24(%r12), %rdi
	movq	32(%rbx), %rsi
	movl	40(%rbx), %edx
	call	mk_these
	cmpl	$2, 40(%rbx)
	jne	.Lmr_out
	movq	32(%rbx), %rax
	movq	8(%rax), %r13
	cmpl	$0, (%r13)
	jne	.Lmr_out
	movl	$O_ONE, %edi
	movl	$CLEAN, %esi
	movl	$8, %edx
	call	mk_node
	movq	8(%r13), %rcx
	movq	%rcx, 8(%rax)
	movq	%rax, 32(%r12)
	jmp	.Lmr_out
5:	movl	$'s', 8(%r12)			/* one of the language that is not here: what it gives is from anywhere */
	movl	$1, mk_looks(%rip)
	movq	%r13, %rdi
	call	mk_vari
41:	movl	$O_LANG, (%r12)
	testl	%eax, %eax
	je	.Lmr_args
	movl	$O_VARI, (%r12)
	jmp	.Lmr_args
.Lmr_out:
	movq	%r12, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
	.section .rodata
	.balign	8
mk_plain: .long	O_ONE, CLEAN			/* 1, true */
	.text

/* the pattern rdi > rax: 0 of what kind it is (2 a name  14 a record  15 a variant)  4 how many, or the variable, -1 none  8.. */
	.type	mk_patt, @function
mk_patt:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	(%rbx), %edi
	movl	40(%rbx), %esi
	movl	%esi, %edx
	shll	$4, %edx
	call	mk_node
	movq	%rax, %r12
	xorl	%r13d, %r13d
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	3f
	cmpl	$15, %eax
	je	2f
	movl	$-1, 4(%r12)
	cmpl	$2, %eax
	jne	9f
	movq	16(%rbx), %rdi
	cmpw	$'_', (%rdi)
	je	9f
	call	mk_slot
	movl	%eax, 4(%r12)
	jmp	9f
2:	cmpl	40(%rbx), %r13d
	jge	9f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	call	mk_patt
	movq	%rax, 8(%r12,%r13,8)
	incq	%r13
	jmp	2b
3:	cmpl	40(%rbx), %r13d
	jge	9f
	movq	32(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movl	$-1, %eax
	cmpb	$'#', (%rdi)
	je	4f
	call	mk_slot
4:	movq	%r13, %rcx
	shlq	$4, %rcx
	movslq	%eax, %rdx
	movq	%rdx, 16(%r12,%rcx)
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rax
	movq	%rax, 8(%r12,%rcx)
	incq	%r13
	jmp	3b
9:	movq	%r12, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the esi statements rdi > rax: 0 how many  8.. each one, as it was but with what is of here: 8 the variable  16 24 120 expressions  32 48 64 blocks
 * 80 patterns and blocks  112 the variable of a loop. 0 of none */
	.type	mk_block, @function
mk_block:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	testl	%esi, %esi
	jle	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movslq	%esi, %rbp
	leaq	8(,%rbp,8), %rdi
	call	mk_new
	movq	%rax, %r12
	movq	%rbp, (%r12)
	xorl	%r13d, %r13d
1:	cmpq	%rbp, %r13
	jge	8f
	movl	$128, %edi
	call	mk_new
	movq	%rax, %r14
	movq	%r14, 8(%r12,%r13,8)
	incq	%r13
	movq	(%rbx), %rax
	movq	%rax, (%r14)
	subl	$4, %eax			/* ? @ # */
	cmpl	$2, %eax
	ja	2f
	movl	$1, mk_looks(%rip)
2:	movl	$-1, 8(%r14)
	movl	$-1, 112(%r14)
	movl	(%rbx), %ecx
	decl	%ecx
	cmpl	$1, %ecx
	ja	5f
	movq	8(%rbx), %rdi
	call	81f
	movl	%eax, 8(%r14)
5:	movq	112(%rbx), %rdi
	call	81f
	movl	%eax, 112(%r14)
	movq	16(%rbx), %rdi
	call	mk_read
	movq	%rax, 16(%r14)
	movq	24(%rbx), %rdi
	call	mk_read
	movq	%rax, 24(%r14)
	movq	120(%rbx), %rdi
	call	mk_read
	movq	%rax, 120(%r14)
	movq	32(%rbx), %rdi
	movl	40(%rbx), %esi
	call	mk_block
	movq	%rax, 32(%r14)
	movq	48(%rbx), %rdi
	movl	56(%rbx), %esi
	call	mk_block
	movq	%rax, 48(%r14)
	movq	64(%rbx), %rdi
	movl	72(%rbx), %esi
	call	mk_block
	movq	%rax, 64(%r14)
	movslq	104(%rbx), %rdi
	movl	%edi, 104(%r14)
	testl	%edi, %edi
	je	7f
	shlq	$4, %rdi
	call	mk_new
	movq	%rax, 80(%r14)
	pushq	%r13
	pushq	%r13
	xorl	%r13d, %r13d
6:	cmpl	104(%rbx), %r13d
	jge	61f
	movq	80(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	call	mk_patt
	movq	%r13, %rcx
	shlq	$4, %rcx
	addq	80(%r14), %rcx
	movq	%rax, (%rcx)
	movq	88(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	movq	96(%rbx), %rax
	movl	(%rax,%r13,4), %esi
	call	mk_block
	movq	%r13, %rcx
	shlq	$4, %rcx
	addq	80(%r14), %rcx
	movq	%rax, 8(%rcx)
	incq	%r13
	jmp	6b
61:	popq	%r13
	popq	%r13
7:	subq	$-128, %rbx
	jmp	1b
8:	movq	%r12, %rax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret
81:	testq	%rdi, %rdi			/* the variable rdi */
	je	82f
	cmpw	$'_', (%rdi)
	jne	mk_slot
82:	movl	$-1, %eax
	ret

/* the use that the type rdi says in its second part, V[S,path] > eax its bit, 0 it says none */
	.globl	mk_use, mk_nouse
	.type	mk_use, @function
mk_use:
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	xorl	%eax, %eax
	movq	16(%rdi), %rdi
	testq	%rdi, %rdi
	je	9f
	movq	24(%rdi), %rdi
	testq	%rdi, %rdi
	je	9f
	movq	(%rdi), %r12
	testq	%r12, %r12
	je	9f
	movl	$M_PATH, %ebx
1:	movl	%ebx, %edi
	call	mk_word
	movq	%rax, %rdi
	movq	%r12, %rsi
	call	qcmp
	testl	%eax, %eax
	movl	%ebx, %eax
	je	9f
	addl	%ebx, %ebx
	cmpl	$M_HTML, %ebx
	jbe	1b
	xorl	%eax, %eax
9:	popq	%r12
	popq	%r12
	popq	%rbx
	ret
/* the word of the first use of the bits edi > rax */
mk_word:
	leaq	mk_uses(%rip), %rax
1:	shrl	$1, %edi
	jc	9f
2:	incq	%rax
	cmpb	$0, -1(%rax)
	jne	2b
	cmpb	$0, (%rax)
	jne	1b
9:	ret

/* what is to be done with a value whose type is rdi > eax: 0 nothing  1 it has no text  2 it is Tn or Inf  3 a V, for edx  4 it is one thing */
	.type	mk_type, @function
mk_type:
	xorl	%eax, %eax
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	9f
	movq	(%rdi), %rcx
	testq	%rcx, %rcx
	je	9f
	movzwl	(%rcx), %esi
	cmpl	$'V', %esi
	jne	1f
	call	mk_use
	movl	%eax, %edx
	testl	%eax, %eax
	je	9f
	movl	$3, %eax
	ret
1:	movl	$1, %eax
	cmpl	$'U', %esi
	je	9f
	cmpl	$'B', %esi
	je	9f
	movl	$4, %eax
	cmpl	$'I', %esi
	jne	2f
	cmpb	$0, 1(%rcx)
	je	9f
2:	cmpl	$'F', %esi
	je	9f
	movl	$2, %eax
	cmpl	$'T'|'n'<<8, %esi
	jne	3f
	cmpb	$0, 2(%rcx)
	je	9f
3:	cmpl	$'I'|'n'<<8, %esi
	jne	4f
	cmpw	$'f', 2(%rcx)
	je	9f
4:	xorl	%eax, %eax
	cmpl	$'L', %esi			/* L[V[S,path]], L[Tn[S]] */
	jne	9f
	movq	16(%rdi), %rdi
	call	mk_type
	cmpl	$1, %eax
	je	5f
	cmpl	$4, %eax
	jne	9f
5:	xorl	%eax, %eax
9:	ret

/* the function number edi is read, the first time > rax its F_ */
	.type	mk_fn, @function
mk_fn:
	movq	mk_f(%rip), %rax
	movslq	%edi, %rdi
	movq	(%rax,%rdi,8), %rax
	testq	%rax, %rax
	je	1f
	ret
1:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	chk_mod(%rip)
	pushq	chk_fn(%rip)
	subq	$8, %rsp
	movq	%rdi, %rbp
	leaq	(%rdi,%rdi,2), %rbx
	shlq	$5, %rbx
	addq	fns(%rip), %rbx
	movq	%rbx, chk_fn(%rip)
	movq	(%rbx), %rax
	movq	%rax, chk_mod(%rip)
	movslq	32(%rbx), %rdi
	leaq	F_SIZE(,%rdi,8), %rdi
	call	mk_new
	movq	%rax, %r12
	movq	mk_f(%rip), %rcx
	movq	%r12, (%rcx,%rbp,8)
	leaq	F_SIZE(%r12), %rax
	movq	%rax, F_PT(%r12)
	movl	32(%rbx), %eax
	movl	%eax, F_NP(%r12)
	movl	%ebp, %edi
	call	mk_own
	movl	%eax, F_OWN(%r12)
	movq	$0, mk_sn+8(%rip)
	leaq	mk_sx(%rip), %rdi
	movl	$128, %ecx
	xorl	%eax, %eax
	rep stosq
	movq	$0, mk_cb+8(%rip)
	movl	$0, mk_nv(%rip)
	movl	$0, mk_deep(%rip)
	movl	$0, mk_looks(%rip)
	movq	%rbp, %r14			/* its types */
	shlq	$4, %r14
	addq	rk_fn(%rip), %r14
	xorl	%r13d, %r13d
1:	cmpl	32(%rbx), %r13d
	jge	2f
	movq	%r13, %rax
	shlq	$4, %rax
	addq	24(%rbx), %rax
	movq	(%rax), %rdi
	call	mk_var
	movq	%r13, %rax
	shlq	$4, %rax
	addq	(%r14), %rax
	addq	rk_d(%rip), %rax
	movq	(%rax), %rdi
	call	mk_type
	movl	%eax, F_SIZE(%r12,%r13,8)
	movl	%edx, F_SIZE+4(%r12,%r13,8)
	incq	%r13
	jmp	1b
2:	movq	8(%r14), %rdi
	call	mk_type
	cmpl	$3, %eax
	jne	21f
	movq	8(%r14), %rcx			/* a list of V: each one has its own marks */
	movq	(%rcx), %rcx
	cmpb	$'L', (%rcx)
	jne	21f
	xorl	%eax, %eax
21:	movl	%eax, F_RT(%r12)
	movl	%edx, F_RU(%r12)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	mk_ps
	movq	48(%rbx), %rdi
	call	mk_read
	movq	%rax, F_PRE(%r12)
	movq	56(%rbx), %rdi			/* @post{..}, as something that is done before: what the function gives may be anything there */
	testq	%rdi, %rdi
	je	22f
	leaq	mk_ret(%rip), %rdi
	call	mk_know
	leaq	mk_ret(%rip), %rdi
	call	mk_slot
	movl	%eax, F_RET(%r12)
	movq	56(%rbx), %rdi
	call	mk_read
22:	movq	%rax, F_POST(%r12)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	mk_block
	movq	%rax, F_BLOCK(%r12)
	movl	mk_nv(%rip), %eax
	movl	%eax, F_NV(%r12)
	leaq	1(%rax), %rdi
	call	mk_new
	movq	%rax, F_CAP(%r12)
	movq	%rax, %rdi
	movq	mk_cb(%rip), %rsi
	movl	F_NV(%r12), %ecx
	rep movsb
	cmpl	$3, F_RT(%r12)
	jne	9f
	movl	mk_looks(%rip), %eax
	cmpq	$0, 48(%rbx)
	jne	9f
	testl	%eax, %eax
	jne	9f
	movq	rk_fnl(%rip), %rax		/* it says V, and it looks at nothing (E342) */
	shlq	$4, %rbp
	movl	(%rax,%rbp), %eax
	movl	%eax, chk_loc(%rip)
	movq	8(%rbx), %rsi
	movl	F_RU(%r12), %edi
	call	mk_word
	movq	%rax, %rdx
	leaq	mk_blind(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
9:	movq	%r12, %rax
	addq	$8, %rsp
	popq	chk_fn(%rip)
	popq	chk_mod(%rip)
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* is the function number edi of std or of src/lang, and not of the file that is looked at? > eax */
	.type	mk_own, @function
mk_own:
	pushq	%rbx
	movslq	%edi, %rdi
	shlq	$4, %rdi
	addq	rk_fnl(%rip), %rdi
	movl	(%rdi), %ebx
	shrl	$20, %ebx
	cmpl	mk_file(%rip), %ebx
	movl	mk_fown(%rip), %eax
	je	9f
	movl	%ebx, mk_file(%rip)
	xorl	%eax, %eax
	testl	%ebx, %ebx			/* the first one is the program */
	je	1f
	movq	loaded(%rip), %rax
	movq	(%rax,%rbx,8), %rdi
	call	mod_ours
1:	movl	%eax, mk_fown(%rip)
9:	popq	%rbx
	ret

/* ---- it is run -------------------------------------------------------------------------------------------------------------------------------- */

/* the row of mk_c of the function edi with the arguments esi, of edx > eax, 0 there is none */
	.type	mk_row, @function
mk_row:
	call	mk_hash
	leaq	mk_ch(%rip), %rcx
	movl	(%rcx,%rax,4), %eax
1:	testl	%eax, %eax
	je	9f
	movslq	%eax, %rcx
	shlq	$5, %rcx
	addq	mk_c(%rip), %rcx
	cmpl	(%rcx), %edi
	jne	2f
	cmpl	4(%rcx), %esi
	jne	2f
	cmpl	8(%rcx), %edx
	je	9f
2:	movl	24(%rcx), %eax
	jmp	1b
mk_hash:
	imull	$0x9E3779B1, %edi, %eax
	imull	$0x85EBCA6B, %esi, %ecx
	addl	%ecx, %eax
	imull	$0xC2B2AE35, %edx, %ecx
	addl	%ecx, %eax
	imull	$0x9E3779B1, %eax, %eax
	shrl	$20, %eax
	andl	mk_mask(%rip), %eax
9:	ret

/* the same, and it is made when there is none: rcx where its rows are counted, and the row of all after it. When there are too many, of its arguments only
 * all their marks together count, and then all that ever got there */
	.type	mk_rows, @function
mk_rows:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %ebx
	movl	%esi, %r12d
	movl	%edx, %r13d
	movq	%rcx, %rbp
	call	mk_row
	testl	%eax, %eax
	jne	9f
	cmpl	$MOST, (%rbp)
	jl	5f
	movl	%r12d, %edi
	call	mk_flats
	movl	%eax, %r12d
	cmpl	$2*MOST, (%rbp)
	jl	4f
	movl	4(%rbp), %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, 4(%rbp)
	movl	%eax, %r12d
4:	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	mk_row
	testl	%eax, %eax
	jne	9f
5:	incl	(%rbp)
	leaq	mk_c(%rip), %rdi
	movl	$32, %esi
	cmpq	$0, 8(%rdi)
	jne	6f
	call	mk_more
	leaq	mk_c(%rip), %rdi
	movl	$32, %esi
6:	call	mk_more
	movq	%rax, %r14
	addq	mk_c(%rip), %rax
	movl	%ebx, (%rax)
	movl	%r12d, 4(%rax)
	movl	%r13d, 8(%rax)
	movq	%rax, %rbp
	movl	%ebx, %edi
	movl	%r12d, %esi
	movl	%r13d, %edx
	call	mk_hash
	leaq	mk_ch(%rip), %rcx
	movl	(%rcx,%rax,4), %edx
	movl	%edx, 24(%rbp)
	shrq	$5, %r14
	movl	%r14d, (%rcx,%rax,4)
	movl	%r14d, %eax
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the arguments edi, each one as one thing > eax */
mk_flats:
	xorl	%eax, %eax
	testl	%edi, %edi
	je	9f
	pushq	%rbx
	ROW	%edi
	movl	4(%rax), %ebx
	movl	8(%rax), %edi
	call	mk_flats
	movl	%ebx, %edi
	pushq	%rax
	pushq	%rax
	call	mk_flat
	popq	%rdx
	popq	%rdx
	movl	%eax, %esi
	movl	$4, %edi
	call	mk_mk
	popq	%rbx
9:	ret

/* the arguments edi, when who gets them takes esi: no more, and what is missing is nothing of outside > eax */
	.type	mk_fit, @function
mk_fit:
	movl	%edi, %edx			/* nearly always it is right as it is */
	movl	%esi, %ecx
0:	testl	%edx, %edx
	je	1f
	ROW	%edx
	movl	8(%rax), %edx
	decl	%ecx
	jmp	0b
1:	movl	%edi, %eax
	testl	%ecx, %ecx
	jne	mk_fits
	ret
mk_fits:
	xorl	%eax, %eax
	testl	%esi, %esi
	jle	9f
	pushq	%rbx
	movl	$CLEAN, %ebx
	xorl	%ecx, %ecx
	testl	%edi, %edi
	je	1f
	ROW	%edi
	movl	4(%rax), %ebx
	movl	8(%rax), %ecx
1:	movl	%ecx, %edi
	decl	%esi
	pushq	%rax
	pushq	%rax
	call	mk_fits
	popq	%rdx
	popq	%rdx
	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$4, %edi
	call	mk_mk
	popq	%rbx
9:	ret

/* the variable edi gets esi. r15 the variables */
	.type	mk_set, @function
mk_set:
	testl	%edi, %edi
	js	9f
	movq	mk_me(%rip), %rax
	movslq	%edi, %rdi
	movq	A_CAP(%rax), %rcx
	cmpb	$0, (%rcx,%rdi)
	jne	1f
	movl	%esi, (%r15,%rdi,4)
	ret
1:	pushq	%rbx
	movslq	A_SH(%rax), %rbx
	leaq	(%rbx,%rdi,8), %rbx
	movq	mk_sh(%rip), %rcx
	movl	(%rcx,%rbx), %edi
	call	mk_j
	addq	mk_sh(%rip), %rbx
	cmpl	(%rbx), %eax
	je	2f
	movl	%eax, (%rbx)
	movl	4(%rbx), %eax
	orl	%eax, mk_dirty(%rip)
2:	popq	%rbx
9:	ret

/* rdi gets what may be in it or in rsi: the variables of who is looked at > eax something changed */
	.type	mk_mix, @function
mk_mix:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movq	mk_me(%rip), %rax
	movslq	A_NV(%rax), %rbp
	xorl	%r13d, %r13d
	jmp	2f
1:	movdqu	(%rbx,%rbp,4), %xmm0		/* nearly all of them are the same: four at once */
	movdqu	(%r12,%rbp,4), %xmm1
	pcmpeqb	%xmm1, %xmm0
	pmovmskb %xmm0, %eax
	cmpl	$0xFFFF, %eax
	jne	3f
2:	subq	$4, %rbp
	jns	1b
	addq	$4, %rbp
	je	9f
	movl	$1, %r14d			/* the ones that are left */
	jmp	4f
3:	xorl	%r14d, %r14d
	addq	$4, %rbp
4:	leaq	-4(%rbp), %rax			/* one by one, down to rax */
	testl	%r14d, %r14d
	je	5f
	xorl	%eax, %eax
5:	pushq	%rax
	pushq	%rax
6:	decq	%rbp
	movl	(%rbx,%rbp,4), %edi
	movl	(%r12,%rbp,4), %esi
	cmpl	%edi, %esi
	je	7f
	call	mk_j
	cmpl	(%rbx,%rbp,4), %eax
	je	7f
	movl	%eax, (%rbx,%rbp,4)
	movl	$1, %r13d
7:	cmpq	(%rsp), %rbp
	jne	6b
	popq	%rax
	popq	%rax
	testl	%r14d, %r14d
	je	2b
9:	movl	%r13d, %eax
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* rdi gets the variables rsi. rax rcx rdi rsi are lost */
mk_copy:
	movq	mk_me(%rip), %rax
	movl	A_NV(%rax), %ecx		/* there is room for four more */
1:	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, (%rdi)
	leaq	16(%rsi), %rsi
	leaq	16(%rdi), %rdi
	subl	$4, %ecx
	jg	1b
	ret

/* the function edi gets the arguments esi > eax what it gives */
	.type	mk_call, @function
mk_call:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rsp, %rbp
	subq	$A_SIZE+16, %rsp
	movl	%edi, %ebx
	movl	%esi, %r12d
	call	mk_fn
	movq	%rax, %r13
	movl	%r12d, %edi
	movl	F_NP(%r13), %esi
	call	mk_fit
	movl	%eax, %r12d
	movl	%eax, %r14d			/* x:V[S,path] */
	xorl	%r15d, %r15d
1:	cmpl	F_NP(%r13), %r15d
	jge	2f
	ROW	%r14d
	movl	4(%rax), %edi
	movl	8(%rax), %r14d
	cmpl	$3, F_SIZE(%r13,%r15,8)
	jne	11f
	cmpq	$0, mk_me(%rip)
	je	11f
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,2), %rdx
	shlq	$5, %rdx
	addq	fns(%rip), %rdx
	movq	8(%rdx), %rdx
	movl	F_SIZE+4(%r13,%r15,8), %esi
	call	mk_hurt
11:	incq	%r15
	jmp	1b
2:	movl	%ebx, %edi
	movl	%r12d, %esi
	xorl	%edx, %edx
	leaq	F_N(%r13), %rcx
	call	mk_rows
	movl	%eax, -8(%rbp)
	call	mk_asked
	jc	9f
	movl	%ebx, -A_SIZE-16+A_F(%rbp)
	movl	-8(%rbp), %eax
	movl	%eax, -A_SIZE-16+A_ME(%rbp)
	movslq	%ebx, %rax			/* where its head is */
	shlq	$4, %rax
	addq	rk_fnl(%rip), %rax
	movl	(%rax), %eax
	movl	%eax, -A_SIZE-16+A_LINE(%rbp)
	cmpl	$0, 28(%rcx)			/* its variables that closures use */
	jne	3f
	leaq	mk_sh(%rip), %rdi
	movl	F_NV(%r13), %esi
	leal	8(,%rsi,8), %esi
	call	mk_more
	addl	$8, %eax
	movslq	-8(%rbp), %rcx
	shlq	$5, %rcx
	addq	mk_c(%rip), %rcx
	movl	%eax, 28(%rcx)
3:	movl	28(%rcx), %eax
	subl	$8, %eax
	movl	%eax, -A_SIZE-16+A_SH(%rbp)
31:	leaq	-A_SIZE-16(%rbp), %rsp
	call	mk_start
	movslq	-8(%rbp), %rax
	shlq	$5, %rax
	addq	mk_c(%rip), %rax
	movl	4(%rax), %r12d
	xorl	%r14d, %r14d
4:	cmpl	F_NP(%r13), %r14d
	jge	5f
	ROW	%r12d
	movl	4(%rax), %ebx
	movl	8(%rax), %r12d
	cmpl	$2, F_SIZE(%r13,%r14,8)
	jne	41f
	movslq	-A_SIZE-16+A_F(%rbp), %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	24(%rax), %rdi
	movq	%r14, %rax
	shlq	$4, %rax
	movq	(%rdi,%rax), %rdi
	movl	%ebx, %esi
	call	mk_tn
	movl	%eax, %ebx
41:	movl	%r14d, %edi
	movl	%ebx, %esi
	call	mk_set
	incl	%r14d
	jmp	4b
5:	movq	F_PRE(%r13), %rdi
	call	mk_e
	cmpq	$0, F_POST(%r13)
	je	50f
	leaq	mk_ret(%rip), %rdi
	movl	$2, %esi
	call	mk_from
	movl	%eax, %esi
	movl	F_RET(%r13), %edi
	call	mk_set
	movq	F_POST(%r13), %rdi
	call	mk_e
	movl	F_RET(%r13), %edi
	xorl	%esi, %esi
	call	mk_set
50:
	movq	F_BLOCK(%r13), %rdi
	movl	$1, %esi
	call	mk_b
	movl	%edx, %edi
	movl	-A_SIZE-16+A_GIVE(%rbp), %esi
	call	mk_j
	movl	F_RT(%r13), %ecx		/* what its head says */
	cmpl	$1, %ecx
	jne	51f
	movl	$CLEAN, %eax
	jmp	8f
51:	testl	%eax, %eax
	je	8f
	testl	%ecx, %ecx
	je	8f
	movl	%eax, %edi
	cmpl	$2, %ecx
	jne	52f
	movl	%eax, %esi
	movslq	-A_SIZE-16+A_F(%rbp), %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	call	mk_tn
	jmp	8f
52:	call	mk_flat
	cmpl	$3, F_RT(%r13)
	jne	8f
	movl	F_RU(%r13), %ecx
	notl	%ecx
	andl	%ecx, %eax
	testl	$M_ALL, %eax
	jne	8f
	andl	$~ORG, %eax
8:	call	mk_stop
	jc	31b
9:	movq	%rbp, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* esi, that the head calls Tn or Inf: rdi of whom > eax */
	.type	mk_tn, @function
mk_tn:
	pushq	%rbx
	movq	%rdi, %rbx
	movl	%esi, %edi
	call	mk_flat
	testl	$M_ALL, %eax
	jne	1f
	movq	%rbx, %rdi
	movl	$2, %esi
	popq	%rbx
	jmp	mk_from
1:	orl	$M_ALL, %eax
	popq	%rbx
	ret

/* the row of -8(rbp): is there an answer already? > CF, and eax it. rcx the row */
mk_asked:
	movslq	-8(%rbp), %rcx
	shlq	$5, %rcx
	addq	mk_c(%rip), %rcx
	movl	12(%rcx), %eax
	movl	16(%rcx), %edx
	cmpl	$DONE, %edx
	je	3f
	testl	$1, 20(%rcx)
	jne	1f
	cmpl	%edx, mk_when(%rip)
	je	2f
	incl	mk_dep(%rip)
	movl	mk_dep(%rip), %edx
	movl	%edx, 16(%rcx)
	movl	$1, 20(%rcx)
	movl	mk_low(%rip), %edx
	movl	%edx, -A_SIZE-16+A_LOW(%rbp)
	movl	mk_chg(%rip), %edx
	movl	%edx, -A_SIZE-16+A_CHG(%rbp)
	movl	$DONE, mk_low(%rip)
	movl	$0, mk_chg(%rip)
	clc
	ret
1:	orl	$2, 20(%rcx)
	jmp	21f
2:	movl	20(%rcx), %edx
	shrl	$8, %edx
21:	cmpl	mk_low(%rip), %edx
	jae	3f
	movl	%edx, mk_low(%rip)
3:	stc
	ret
/* who is at -A_SIZE-16(rbp), whose function is r13, begins: r15 its variables, below that. A_F, A_LINE and A_SH are there already */
mk_start:
	popq	%rdx
	leaq	-A_SIZE-16(%rbp), %rax
	movq	mk_me(%rip), %rcx
	movq	%rcx, A_UP(%rax)
	movl	$0, A_GIVE(%rax)
	movq	$0, A_BRK(%rax)
	movq	F_CAP(%r13), %rcx
	movq	%rcx, A_CAP(%rax)
	movl	F_NV(%r13), %ecx
	movl	%ecx, A_NV(%rax)
	movq	%rax, mk_me(%rip)
	leaq	31(,%rcx,4), %rax		/* and room for four more: mk_copy */
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %r15
	xorl	%ecx, %ecx
1:	movq	%rcx, -16(%r15,%rax)
	movq	%rcx, -8(%r15,%rax)
	subq	$16, %rax
	jne	1b
	jmp	*%rdx
/* and ends, giving eax > eax what its row gives, CF it has to be looked at once more */
mk_stop:
	movq	mk_me(%rip), %rcx
	movq	A_UP(%rcx), %rcx
	movq	%rcx, mk_me(%rip)
	movslq	-8(%rbp), %rcx
	shlq	$5, %rcx
	addq	mk_c(%rip), %rcx
	movl	12(%rcx), %edi
	movl	%eax, %esi
	call	mk_j
	movslq	-8(%rbp), %rcx
	shlq	$5, %rcx
	addq	mk_c(%rip), %rcx
	cmpl	12(%rcx), %eax
	je	1f
	movl	%eax, 12(%rcx)
	testl	$2, 20(%rcx)
	je	1f
	movl	$1, mk_chg(%rip)
1:	movl	mk_low(%rip), %edx
	cmpl	16(%rcx), %edx
	jb	3f
	cmpl	$0, mk_chg(%rip)		/* it needs nobody that is not done but itself */
	je	2f
	movl	$0, mk_chg(%rip)
	movl	$DONE, mk_low(%rip)
	movl	$1, 20(%rcx)
	incl	mk_when(%rip)
	stc
	ret
2:	movl	$DONE, 16(%rcx)
	movl	$0, 20(%rcx)
	movl	-A_SIZE-16+A_LOW(%rbp), %edx
	movl	%edx, mk_low(%rip)
	jmp	4f
3:	movl	mk_when(%rip), %edi
	movl	%edi, 16(%rcx)
	movl	%edx, %edi
	shll	$8, %edi
	movl	%edi, 20(%rcx)
	cmpl	-A_SIZE-16+A_LOW(%rbp), %edx
	jbe	4f
	movl	-A_SIZE-16+A_LOW(%rbp), %edx
	movl	%edx, mk_low(%rip)
4:	movl	-A_SIZE-16+A_CHG(%rbp), %edx
	orl	%edx, mk_chg(%rip)
	decl	mk_dep(%rip)
	clc
	ret

/* the function that is the row edi (6) of mk_v gets the arguments esi > eax */
	.type	mk_clos, @function
mk_clos:
	ROW	%edi
	movl	4(%rax), %edi
	movl	8(%rax), %edx
	testl	$FNV, %edi
	je	1f
	andl	$~FNV, %edi
	jmp	mk_call
1:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rsp, %rbp
	subq	$A_SIZE+16, %rsp
	movl	%edx, %r12d			/* who made it */
	movl	%edi, %r14d
	movq	mk_cl(%rip), %rax
	movslq	%edi, %rcx
	movq	(%rax,%rcx,8), %rbx
	movl	%esi, %edi
	movl	16(%rbx), %esi
	call	mk_fit
	movl	%eax, %esi
	movl	%r14d, %edi
	orl	$FNV, %edi
	movl	%r12d, %edx
	movl	%eax, %r14d
	leaq	24(%rbx), %rcx
	call	mk_rows
	movl	%eax, -8(%rbp)
	call	mk_asked
	jc	9f
	movl	4(%rcx), %r14d
	movl	%r12d, -A_SIZE-16+A_ME(%rbp)
	movslq	%r12d, %r12
	shlq	$5, %r12
	addq	mk_c(%rip), %r12
	movl	28(%r12), %eax
	subl	$8, %eax
	movl	%eax, -A_SIZE-16+A_SH(%rbp)
	movl	20(%rbx), %edi
	movl	%edi, -A_SIZE-16+A_F(%rbp)
	movq	mk_me(%rip), %rax
	xorl	%ecx, %ecx
	testq	%rax, %rax
	je	2f
	movl	A_LINE(%rax), %ecx
2:	movl	%ecx, -A_SIZE-16+A_LINE(%rbp)
	call	mk_fn
	movq	%rax, %r13
21:	leaq	-A_SIZE-16(%rbp), %rsp
	call	mk_start
	movslq	-8(%rbp), %rax
	shlq	$5, %rax
	addq	mk_c(%rip), %rax
	movl	4(%rax), %r14d
	xorl	%r12d, %r12d
3:	cmpl	16(%rbx), %r12d
	jge	4f
	ROW	%r14d
	movl	4(%rax), %esi
	movl	8(%rax), %r14d
	movl	32(%rbx,%r12,4), %edi
	call	mk_set
	incq	%r12
	jmp	3b
4:	movq	8(%rbx), %rdi
	movl	$1, %esi
	call	mk_b
	movl	%edx, %r12d
	testl	%eax, %eax
	je	5f
	movq	(%rbx), %rdi
	call	mk_e
	movl	%eax, %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %r12d
5:	movl	%r12d, %edi
	movl	-A_SIZE-16+A_GIVE(%rbp), %esi
	call	mk_j
	call	mk_stop
	jc	21b
9:	movq	%rbp, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the value edi, that is a function, gets the arguments esi > eax */
	.type	mk_app, @function
mk_app:
	xorl	%eax, %eax
	testl	%edi, %edi
	je	9f
	js	8f
	ROW	%edi
	cmpb	$5, (%rax)
	jne	8f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movl	%esi, %r12d
	xorl	%r13d, %r13d
1:	testl	%ebx, %ebx
	je	2f
	ROW	%ebx
	movl	4(%rax), %edi
	movl	8(%rax), %ebx
	movl	%r12d, %esi
	call	mk_clos
	movl	%eax, %edi
	movl	%r13d, %esi
	call	mk_j
	movl	%eax, %r13d
	jmp	1b
2:	movl	%r13d, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
8:	movl	%esi, %edi			/* nobody knows which one: neither what it gives, nor what it does with a function that it gets */
	call	mk_flat
	leaq	mk_nobody(%rip), %rdi
	xorl	%esi, %esi
	jmp	mk_from

/* the method rsi of the value edi, that goes first in the arguments edx > eax */
	.type	mk_meth, @function
mk_meth:
	xorl	%eax, %eax
	testl	%edi, %edi
	je	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rsi, %r12
	movl	%edx, %r13d
	xorl	%ebp, %ebp			/* the name of its record */
	testl	%edi, %edi
	js	1f
	ROW	%edi
	cmpb	$3, (%rax)
	jne	1f
	movslq	4(%rax), %rbp
	shlq	$5, %rbp
	addq	recs(%rip), %rbp
	movq	(%rbp), %rbp
1:	xorl	%ebx, %ebx
	xorl	%r14d, %r14d
	xorl	%r15d, %r15d			/* there was one */
2:	cmpl	nfns(%rip), %ebx
	jge	7f
	leaq	(%rbx,%rbx,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	movq	%rdi, (%rsp)
	call	mk_point
	testq	%rax, %rax
	je	3f
	leaq	1(%rax), %rdi
	movq	%rax, %rcx
	subq	(%rsp), %rcx
	movq	(%rsp), %rax
	movq	%rcx, (%rsp)
	pushq	%rax
	pushq	%rax
	movq	%r12, %rsi
	call	qcmp
	popq	%rdi
	popq	%rdi
	testl	%eax, %eax
	jne	3f
	testq	%rbp, %rbp
	je	22f
	movq	%rbp, %rsi
	movq	(%rsp), %rcx
	repe cmpsb
	jne	3f
	cmpb	$0, (%rsi)
	jne	3f
22:	movl	%ebx, %edi
	movl	%r13d, %esi
	call	mk_call
	movl	%eax, %edi
	movl	%r14d, %esi
	call	mk_j
	movl	%eax, %r14d
	incl	%r15d
3:	incq	%rbx
	jmp	2b
7:	movl	%r14d, %eax
	testl	%r15d, %r15d
	jne	8f
	movl	%r13d, %edi
	call	mk_flat
	movq	%r12, %rdi
	xorl	%esi, %esi
	call	mk_from
8:	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret

/* the field rsi of the value edi > eax, edx 1 it is a record that has it */
	.type	mk_fld, @function
mk_fld:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %ebx
	movq	%rsi, %r12
	testl	%edi, %edi
	jle	8f
	ROW	%edi
	cmpb	$3, (%rax)
	jne	8f
	movslq	4(%rax), %rbp
	movl	8(%rax), %r13d
	shlq	$5, %rbp
	addq	recs(%rip), %rbp
	xorl	%r14d, %r14d
1:	cmpl	24(%rbp), %r14d
	jge	8f
	testl	%r13d, %r13d
	je	8f
	movq	8(%rbp), %rax
	movq	(%rax,%r14,8), %rdi
	movq	%r12, %rsi
	call	qcmp
	movl	%eax, %ecx
	ROW	%r13d
	testl	%ecx, %ecx
	je	2f
	movl	8(%rax), %r13d
	incq	%r14
	jmp	1b
2:	movl	4(%rax), %eax
	movl	$1, %edx
	jmp	9f
8:	movl	%ebx, %edi
	call	mk_elem
	xorl	%edx, %edx
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the pattern rdi for the value esi: its variables */
	.type	mk_pat, @function
mk_pat:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movslq	4(%rbx), %r13
	movl	(%rbx), %eax
	cmpl	$14, %eax
	je	2f
	cmpl	$15, %eax
	je	1f
	movl	%r13d, %edi
	call	mk_set
	jmp	9f
1:	movl	%r12d, %edi
	call	mk_elem
	movl	%eax, %r12d
11:	decq	%r13
	js	9f
	movq	8(%rbx,%r13,8), %rdi
	movl	%r12d, %esi
	call	mk_pat
	jmp	11b
2:	decq	%r13
	js	9f
	movq	%r13, %rax
	shlq	$4, %rax
	pushq	16(%rbx,%rax)
	pushq	16(%rbx,%rax)
	movq	8(%rbx,%rax), %rsi
	movl	%r12d, %edi
	call	mk_fld
	movl	%eax, %esi
	popq	%rdi
	popq	%rdi
	call	mk_set
	jmp	2b
9:	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the block rdi; esi 1 what is last in it is what its function gives > eax does it go on after it, edx what is last */
	.type	mk_b, @function
mk_b:
	movl	$1, %eax
	xorl	%edx, %edx
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movq	%rsp, %rbp
	subq	$48, %rsp			/* -8 the block -16 which one -24 is it last -28 what is last -32 it goes on -40 rsp */
	movq	%rdi, -8(%rbp)
	movq	$0, -16(%rbp)
	movl	%esi, -20(%rbp)
	movl	$0, -28(%rbp)
	movl	$1, -32(%rbp)
	movq	%rsp, -40(%rbp)
.Lmb_next:
	movq	-40(%rbp), %rsp
	movq	-8(%rbp), %rcx
	movq	-16(%rbp), %rax
	cmpq	(%rcx), %rax
	jge	.Lmb_end
	cmpl	$0, -32(%rbp)
	je	.Lmb_end
	movq	8(%rcx,%rax,8), %rbx
	incq	%rax
	movq	%rax, -16(%rbp)
	cmpq	(%rcx), %rax
	sete	%al
	movzbl	%al, %eax
	andl	-20(%rbp), %eax
	movl	%eax, -24(%rbp)
	movl	4(%rbx), %eax
	movq	mk_me(%rip), %rcx
	movl	%eax, A_LINE(%rcx)
	movq	16(%rbx), %rdi
	call	mk_e
	movl	%eax, %r12d
	movl	(%rbx), %eax
	cmpl	$0, 112(%rbx)
	jns	.Lmb_loop
	cmpl	$9, %eax
	ja	.Lmb_0
	leaq	.Lmb_t(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lmb_t:	.long	.Lmb_0-.Lmb_t, .Lmb_1-.Lmb_t, .Lmb_1-.Lmb_t, .Lmb_ret-.Lmb_t, .Lmb_if-.Lmb_t, .Lmb_loop-.Lmb_t, .Lmb_case-.Lmb_t, .Lmb_loop-.Lmb_t, .Lmb_out-.Lmb_t, .Lmb_out-.Lmb_t
	.text
.Lmb_0:
	cmpl	$0, -24(%rbp)
	je	.Lmb_next
	movl	%r12d, %edx
.Lmb_last:					/* edx may be what is last */
	movl	-28(%rbp), %edi
	movl	%edx, %esi
	call	mk_j
	movl	%eax, -28(%rbp)
	jmp	.Lmb_next
.Lmb_1:
	movl	8(%rbx), %edi
	movl	%r12d, %esi
	call	mk_set
	jmp	.Lmb_next
.Lmb_ret:
	movl	$0, -32(%rbp)
	movq	mk_me(%rip), %rcx
	movl	A_GIVE(%rcx), %edi
	movl	%r12d, %esi
	cmpq	$0, 16(%rbx)
	movl	$CLEAN, %eax
	cmove	%eax, %esi
	call	mk_j
	movq	mk_me(%rip), %rcx
	movl	%eax, A_GIVE(%rcx)
	jmp	.Lmb_next
.Lmb_out:					/* break, continue */
	movl	$0, -32(%rbp)
	movq	mk_me(%rip), %rcx
	movq	A_BRK(%rcx), %r12
	testq	%r12, %r12
	je	.Lmb_next
	leaq	16(%r12), %rdi
	movq	%r15, %rsi
	cmpl	$0, (%r12)
	jne	1f
	movl	$1, (%r12)
	call	mk_copy
	jmp	.Lmb_next
1:	call	mk_mix
	jmp	.Lmb_next
/* room for the variables > rax */
.Lmb_room:
	popq	%rcx
	movq	mk_me(%rip), %rax
	movslq	A_NV(%rax), %rax
	leaq	31(,%rax,4), %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %rax
	jmp	*%rcx
.Lmb_if:
	movq	24(%rbx), %rdi
	call	mk_e
	call	.Lmb_room
	movq	%rax, %r13			/* as they were */
	movq	%rax, %rdi
	movq	%r15, %rsi
	call	mk_copy
	movq	32(%rbx), %rdi
	movl	-24(%rbp), %esi
	call	mk_b
	movl	%eax, %r14d
	movl	%edx, %r12d
	movl	-28(%rbp), %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, -28(%rbp)
	cmpq	$0, 48(%rbx)
	jne	2f
	movq	%r15, %rdi
	movq	%r13, %rsi
	testl	%r14d, %r14d
	je	1f
	call	mk_mix
	jmp	.Lmb_next
1:	call	mk_copy
	jmp	.Lmb_next
2:	call	.Lmb_room
	movq	%rax, %r12
	movq	%rax, %rdi
	movq	%r15, %rsi
	call	mk_copy
	movq	%r15, %rdi
	movq	%r13, %rsi
	call	mk_copy
	movq	48(%rbx), %rdi
	movl	-24(%rbp), %esi
	call	mk_b
	movl	%eax, -32(%rbp)
	orl	%r14d, -32(%rbp)
	movl	%edx, %r13d
	testl	%r14d, %r14d
	je	4f
	movq	%r15, %rdi
	movq	%r12, %rsi
	testl	%eax, %eax
	je	3f
	call	mk_mix
	jmp	4f
3:	call	mk_copy
4:	movl	%r13d, %edx
	jmp	.Lmb_last
.Lmb_case:
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	1f
	call	mk_e
	movl	%eax, %r12d
1:	call	.Lmb_room
	movq	%rax, %r13			/* as they were */
	movq	%rax, %rdi
	movq	%r15, %rsi
	call	mk_copy
	call	.Lmb_room
	movq	%rax, -48(%rbp)			/* after it */
	movq	%rax, %rdi
	movq	%r15, %rsi
	call	mk_copy
	xorl	%r14d, %r14d
2:	cmpl	104(%rbx), %r14d
	jge	4f
	movq	%r15, %rdi
	movq	%r13, %rsi
	call	mk_copy
	movq	%r14, %rax
	shlq	$4, %rax
	addq	80(%rbx), %rax
	movq	(%rax), %rdi
	movl	%r12d, %esi
	call	mk_pat
	movq	%r14, %rax
	shlq	$4, %rax
	addq	80(%rbx), %rax
	movq	8(%rax), %rdi
	movl	-24(%rbp), %esi
	call	mk_b
	pushq	%rax
	pushq	%rax
	movl	%edx, %esi
	movl	-28(%rbp), %edi
	call	mk_j
	movl	%eax, -28(%rbp)
	popq	%rax
	popq	%rax
	testl	%eax, %eax
	je	3f
	movq	-48(%rbp), %rdi
	movq	%r15, %rsi
	call	mk_mix
3:	incq	%r14
	jmp	2b
4:	movq	%r15, %rdi
	movq	-48(%rbp), %rsi
	call	mk_copy
	jmp	.Lmb_next
.Lmb_loop:
	movq	120(%rbx), %rdi
	call	mk_e
	movl	%eax, %edi
	call	mk_elem
	movl	%eax, %r12d
	call	.Lmb_room
	movq	%rax, %r13			/* before each round */
	movq	%rax, %rdi
	movq	%r15, %rsi
	call	mk_copy
	call	.Lmb_room
	subq	$16, %rsp
	movq	%rsp, %r14
	movl	$0, (%r14)
	movq	mk_me(%rip), %rcx
	movq	A_BRK(%rcx), %rax
	movq	%rax, 8(%r14)
	movq	%r14, A_BRK(%rcx)
1:	movq	%r15, %rdi
	movq	%r13, %rsi
	call	mk_copy
	movl	4(%rbx), %eax
	movq	mk_me(%rip), %rcx
	movl	%eax, A_LINE(%rcx)
	movq	24(%rbx), %rdi
	call	mk_e
	movl	112(%rbx), %edi
	movl	%r12d, %esi
	call	mk_set
	movq	32(%rbx), %rdi
	call	2f
	movq	48(%rbx), %rdi
	call	2f
	movq	64(%rbx), %rdi
	call	2f
	xorl	%eax, %eax
	jmp	3f
2:	xorl	%esi, %esi			/* a block of it; when it does not go on, what is after it neither */
	subq	$8, %rsp
	call	mk_b
	addq	$8, %rsp
	testl	%eax, %eax
	je	21f
	ret
21:	addq	$8, %rsp
	movl	$1, %eax
3:	pushq	$0
	pushq	$0
	testl	%eax, %eax
	jne	4f
	movq	%r13, %rdi
	movq	%r15, %rsi
	call	mk_mix
	movl	%eax, (%rsp)
4:	cmpl	$0, (%r14)
	je	5f
	movq	%r13, %rdi
	leaq	16(%r14), %rsi
	call	mk_mix
	orl	%eax, (%rsp)
5:	popq	%rax
	popq	%rcx
	testl	%eax, %eax
	jne	1b
	movq	%r15, %rdi
	movq	%r13, %rsi
	call	mk_copy
	movq	mk_me(%rip), %rcx
	movq	8(%r14), %rax
	movq	%rax, A_BRK(%rcx)
	jmp	.Lmb_next
.Lmb_end:
	movl	-32(%rbp), %eax
	movl	-28(%rbp), %edx
	movq	%rbp, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret

/* the marks of the esi values rdi together, of what is made of them > eax: somebody looked at one of them, and nobody at what comes out */
	.type	mk_made, @function
mk_made:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movslq	%esi, %r12
	movl	$CLEAN, %r13d
1:	decq	%r12
	js	2f
	movl	(%rbx,%r12,4), %edi
	call	mk_flat
	movl	%eax, %edi
	movl	%r13d, %esi
	call	mk_or
	movl	%eax, %r13d
	jmp	1b
2:	movl	%r13d, %eax
	orl	$CLEAN, %eax
	movl	%eax, %ecx
	orl	$M_ALL, %ecx
	testl	$M_ALL, %eax
	cmovne	%ecx, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* a list with edi in it > eax */
mk_all:	movl	%edi, %esi
	movl	%edi, %edx
	movl	$1, %edi
	jmp	mk_mk

/* the expression rdi, 0 it is none > eax */
	.type	mk_e, @function
mk_e:
	xorl	%eax, %eax
	testq	%rdi, %rdi
	je	9f
	movl	(%rdi), %ecx
	cmpl	$O_ONE, %ecx
	jne	1f
	movl	4(%rdi), %eax
9:	ret
1:	cmpl	$O_VAR, %ecx
	jne	2f
	movslq	4(%rdi), %rcx
	movq	mk_me(%rip), %rdx
	movq	A_CAP(%rdx), %rax
	cmpb	$0, (%rax,%rcx)
	movl	(%r15,%rcx,4), %eax
	je	9b
	movslq	A_SH(%rdx), %rax		/* a closure uses it: all that it ever has */
	movl	$0, mk_low(%rip)
	leaq	(%rax,%rcx,8), %rax
	addq	mk_sh(%rip), %rax
	movl	$1, 4(%rax)
	movl	(%rax), %eax
	ret
2:	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rsp, %rbp
	movq	%rdi, %rbx
	leaq	.Lme_t(%rip), %rax
	movslq	(%rax,%rcx,4), %rcx
	addq	%rcx, %rax
	movslq	4(%rbx), %r12
	jmp	*%rax
	.section .rodata
	.balign	4
.Lme_t:	.long	0, 0, 0, .Lme_fn-.Lme_t, .Lme_add-.Lme_t, .Lme_cmp-.Lme_t, .Lme_list-.Lme_t, .Lme_rec-.Lme_t, .Lme_fld-.Lme_t, .Lme_clo-.Lme_t, .Lme_try-.Lme_t
	.long	.Lme_app-.Lme_t, .Lme_met-.Lme_t, .Lme_call-.Lme_t, .Lme_vari-.Lme_t, .Lme_lang-.Lme_t
	.text
/* the r12 expressions rdi > r13 where their values are, on the stack */
.Lme_these:
	popq	%rdx
	leaq	31(,%r12,4), %rax		/* and three that are none */
	andq	$-16, %rax
	subq	%rax, %rsp
	movq	%rsp, %r13
	movq	%rdi, %rsi
	xorl	%ecx, %ecx
0:	movq	%rcx, -16(%r13,%rax)
	movq	%rcx, -8(%r13,%rax)
	subq	$16, %rax
	jne	0b
	subq	$16, %rsp
	movq	%rdx, (%rsp)
	movq	%rsi, 8(%rsp)
	xorl	%r14d, %r14d
1:	cmpq	%r12, %r14
	jge	2f
	movq	8(%rsp), %rax
	movq	(%rax,%r14,8), %rdi
	call	mk_e
	movl	%eax, (%r13,%r14,4)
	incq	%r14
	jmp	1b
2:	movq	(%rsp), %rdx
	addq	$16, %rsp
	jmp	*%rdx
/* those r12 values at r13 as the arguments of somebody > eax */
.Lme_as:
	pushq	%r12
	xorl	%edx, %edx
1:	decq	%r12
	js	2f
	movl	(%r13,%r12,4), %esi
	movl	$4, %edi
	call	mk_mk
	movl	%eax, %edx
	jmp	1b
2:	movl	%edx, %eax
	popq	%r12
	ret
.Lme_fn:
	movl	%r12d, %esi
	orl	$FNV, %esi
	xorl	%edx, %edx
1:	movl	$6, %edi
	call	mk_mk
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$5, %edi
	call	mk_mk
	jmp	.Lme_out
.Lme_clo:
	movl	%r12d, %esi
	movq	mk_me(%rip), %rax
	movl	A_ME(%rax), %edx
	jmp	1b
.Lme_add:
	leaq	8(%rbx), %rdi
	call	.Lme_these
	movq	%r13, %rdi
	movl	%r12d, %esi
	call	mk_made
	jmp	.Lme_out
.Lme_cmp:
	leaq	8(%rbx), %rdi
	call	.Lme_these
	movl	$CLEAN, %eax
	jmp	.Lme_out
.Lme_list:
	leaq	8(%rbx), %rdi
	call	.Lme_these
	movq	%r12, %rcx			/* one with a shell in it: thing by thing */
0:	decq	%rcx
	js	4f
	movl	(%r13,%rcx,4), %edx
	testl	%edx, %edx
	jle	0b
	ROW	%edx
	movzbl	(%rax), %eax
	leal	-LIT(%rax), %edx
	cmpl	$REST-LIT, %edx
	jae	0b
	testl	$L_SH|L_WIN, %edx
	je	0b
	xorl	%esi, %esi
	xorl	%edx, %edx
	movl	$1, %edi
	call	mk_mk
	xorl	%ebx, %ebx
5:	movl	%eax, %edi
	movl	(%r13,%rbx,4), %esi
	call	mk_push
	incq	%rbx
	cmpq	%r12, %rbx
	jl	5b
	jmp	.Lme_out
4:	xorl	%eax, %eax
1:	decq	%r12
	jle	2f
	movl	(%r13,%r12,4), %edi
	movl	%eax, %esi
	call	mk_j
	jmp	1b
2:	movl	%eax, %edx
	xorl	%esi, %esi
	testq	%r12, %r12
	js	3f
	movl	(%r13), %esi
3:	movl	$1, %edi
	call	mk_mk
	jmp	.Lme_out
.Lme_vari:
	leaq	24(%rbx), %rdi
	call	.Lme_these
	xorl	%eax, %eax
1:	decq	%r12
	js	2f
	movl	(%r13,%r12,4), %edi
	movl	%eax, %esi
	call	mk_j
	jmp	1b
2:	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$2, %edi
	call	mk_mk
	jmp	.Lme_out
.Lme_rec:
	leaq	16(%rbx), %rdi
	call	.Lme_these
	call	.Lme_as
	movl	8(%rbx), %esi
	testl	%esi, %esi
	js	1f
	movl	%eax, %edx
	movl	$3, %edi
	call	mk_mk
	jmp	.Lme_out
1:	movl	%eax, %edi
	call	mk_flat
	jmp	.Lme_out
.Lme_fld:
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %edi
	movq	16(%rbx), %rsi
	call	mk_fld
	jmp	.Lme_out
.Lme_try:
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %edi
	call	mk_elem
	jmp	.Lme_out
.Lme_app:
	leaq	24(%rbx), %rdi
	call	.Lme_these
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %ebx
	call	.Lme_as
	movl	%eax, %esi
	movl	%ebx, %edi
	call	mk_app
	jmp	.Lme_out
.Lme_met:					/* v.m(a): m is a field, or a method */
	leaq	24(%rbx), %rdi
	call	.Lme_these
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %r14d
	call	.Lme_as
	movl	%eax, %r12d
	movl	%r14d, %edi
	movq	16(%rbx), %rsi
	call	mk_fld
	testl	%edx, %edx
	je	1f
	movl	%eax, %edi
	movl	%r12d, %esi
	call	mk_app
	jmp	.Lme_out
1:	movl	$4, %edi
	movl	%r14d, %esi
	movl	%r12d, %edx
	call	mk_mk
	movl	%eax, %edx
	movl	%r14d, %edi
	movq	16(%rbx), %rsi
	call	mk_meth
	jmp	.Lme_out
.Lme_call:
	leaq	24(%rbx), %rdi
	call	.Lme_these
	call	.Lme_as
	movl	%eax, %esi
	movl	8(%rbx), %edi
	call	mk_call
	jmp	.Lme_out

.Lme_lang:					/* the language */
	leaq	24(%rbx), %rdi
	call	.Lme_these
	movl	12(%rbx), %eax			/* does it hurt? */
	movl	$M_PATH, %esi
	movl	(%r13), %edi
	cmpl	$'p', %eax
	je	2f
	cmpl	$'P', %eax
	je	1f
	movl	$M_SQL, %esi
	cmpl	$'q', %eax
	je	2f
	movl	$M_SH, %esi
	cmpl	$'x', %eax
	je	2f
	movl	$M_PROG, %esi
	cmpl	$'g', %eax
	je	2f
	cmpl	$'G', %eax			/* the first thing of a list */
	je	3f
	cmpl	$'h', %eax			/* html_write(path, html) */
	jne	4f
	movl	$M_PATH, %esi
	movq	16(%rbx), %rdx
	call	mk_hurt
	movl	$M_HTML, %esi
1:	movl	4(%r13), %edi
2:	movq	16(%rbx), %rdx
	call	mk_hurt
	jmp	4f
3:	call	mk_cmd				/* and what comes after sh -c a command */
	movl	(%r13), %edi
	xchgl	%eax, %edi
	movl	$M_SH, %esi
	movq	16(%rbx), %rdx
	call	mk_hurt
	movl	(%r13), %edi
	call	mk_first
	movl	%eax, %edi
	movl	$M_PROG, %esi
	jmp	2b
4:	movzbl	8(%rbx), %eax
	subl	$'a', %eax
	leaq	.Lml_t(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lml_t:	.long	.Lml_a-.Lml_t, .Lml_b-.Lml_t, .Lml_c-.Lml_t, .Lml_d-.Lml_t, .Lml_e-.Lml_t, .Lml_f-.Lml_t, .Lml_g-.Lml_t, .Lml_h-.Lml_t, .Lml_i-.Lml_t
	.long	.Lml_s-.Lml_t, .Lml_k-.Lml_t, .Lml_l-.Lml_t, .Lml_m-.Lml_t, .Lml_n-.Lml_t, .Lml_o-.Lml_t, .Lml_p-.Lml_t, .Lml_q-.Lml_t, .Lml_r-.Lml_t
	.long	.Lml_s-.Lml_t, .Lml_t0-.Lml_t, .Lml_u-.Lml_t, .Lml_v-.Lml_t, .Lml_s-.Lml_t, .Lml_s-.Lml_t, .Lml_s-.Lml_t, .Lml_s-.Lml_t
	.text
.Lml_b:	movl	$1, %esi			/* it may be called by the language */
	jmp	.Lml_s1
.Lml_s:	xorl	%esi, %esi
.Lml_s1:
	pushq	%rsi				/* s from outside  b a guess */
	pushq	%rsi
	movq	%r13, %rdi
	movl	%r12d, %esi
	call	mk_made
	popq	%rsi
	popq	%rsi
	movq	16(%rbx), %rdi
	call	mk_from
	jmp	.Lme_out
.Lml_c:	movq	%r13, %rdi			/* nothing of its arguments */
	movl	%r12d, %esi
	call	mk_made
	movl	$CLEAN, %eax
	jmp	.Lme_out
.Lml_v:	movl	$1, %esi			/* v made of its first one */
	jmp	1f
.Lml_u:	movl	%r12d, %esi			/* u made of all of them */
1:	movq	%r13, %rdi
	call	mk_made
	jmp	.Lme_out
.Lml_r:	movl	$0, 4(%r13)			/* str_replace(s,old,new) */
	movl	$3, %esi
	jmp	1b
.Lml_a:	movl	$1, %esi			/* a list of parts of its first one */
	movq	%r13, %rdi
	call	mk_made
	movl	%eax, %edi
	call	mk_all
	jmp	.Lme_out
.Lml_d:	xorl	%esi, %esi			/* a list of names from outside */
	movq	16(%rbx), %rdi
	call	mk_from
	movl	%eax, %edi
	call	mk_all
	jmp	.Lme_out
.Lml_g:	movl	(%r13), %edi			/* get(xs,i) */
	testl	%edi, %edi
	jle	2f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	2f
	cmpl	$2, %r12d
	jl	2f
	movq	32(%rbx), %rcx
	cmpq	$0, %rcx
	je	2f
	leaq	mk_plain(%rip), %rdx		/* is it a number that is written there? mk_read says which one */
	cmpl	$O_ONE, (%rcx)
	jne	2f
	cmpl	$0x80001FE0, 4(%rcx)
	jne	2f
	cmpq	%rdx, %rcx
	je	2f
	movl	4(%rax), %ecx
	movl	8(%rax), %edi
	call	mk_others
	movl	%eax, %edx
	movq	32(%rbx), %rax
	cmpl	$0, 8(%rax)
	je	1f
	xchgl	%ecx, %edx
1:	movl	%ecx, %eax
	testl	%ecx, %ecx
	cmove	%edx, %eax
	jmp	.Lme_out
2:	call	mk_elem
	jmp	.Lme_out
.Lml_p:	movl	(%r13), %edi			/* push(xs,x) */
	testl	%edi, %edi
	je	3f
	js	4f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	4f
	movl	4(%r13), %esi
	call	mk_push
	jmp	.Lme_out
3:	xorl	%esi, %esi
	xorl	%edx, %edx
	movl	$1, %edi
	call	mk_mk
	movl	%eax, %edi
	movl	4(%r13), %esi
	call	mk_push
	jmp	.Lme_out
4:	movl	4(%r13), %edi
5:	call	mk_flat
	movl	%eax, %ebx
	movl	(%r13), %edi
	call	mk_flat
	movl	%eax, %edi
	movl	%ebx, %esi
	call	mk_or
	jmp	.Lme_out
.Lml_e:	movl	(%r13), %edi			/* list_set(xs,i,x) */
	testl	%edi, %edi
	jle	6f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	6f
	movl	8(%rax), %ebx
	movl	4(%rax), %edi
	movl	8(%r13), %esi
	call	mk_j
	xchgl	%eax, %ebx
	movl	%eax, %edi
	movl	8(%r13), %esi
	call	mk_j
	movl	%eax, %r14d
	movl	8(%r13), %edi			/* a shell, or its -c, in the place of something: all the others may be its command */
	testl	%edi, %edi
	jle	71f
	ROW	%edi
	movzbl	(%rax), %ecx
	subl	$LIT, %ecx
	cmpl	$REST-LIT, %ecx
	jae	71f
	testl	$L_SH|L_WIN|L_OPT, %ecx
	je	71f
	movl	%r14d, %edi
	call	mk_flat
	pushq	%rax
	pushq	%rax
	movl	%r14d, %edi
	call	mk_others
	movl	%eax, %esi
	popq	%rdx
	popq	%rdx
	movl	$REST|P_SH|P_CMD|P_WIN, %edi
	call	mk_mk
	movl	%eax, %r14d
	jmp	7f
71:	testl	%r14d, %r14d			/* the command of a shell too */
	jle	7f
	ROW	%r14d
	movzbl	(%rax), %r12d
	cmpl	$REST, %r12d
	jb	7f
	movl	8(%rax), %edx
	testl	%edx, %edx
	je	7f
	pushq	4(%rax)
	pushq	%rdx
	movl	8(%r13), %edi
	call	mk_flat
	movl	%eax, %edi
	popq	%rsi
	call	mk_j
	movl	%eax, %edx
	popq	%rsi
	movl	%r12d, %edi
	call	mk_mk
	movl	%eax, %r14d
7:	movl	%r14d, %edx
	movl	%ebx, %esi
	movl	$1, %edi
	call	mk_mk
	jmp	.Lme_out
6:	movl	8(%r13), %edi
	jmp	5b
.Lml_f:	movl	(%r13), %edi			/* list_filter(xs,f) */
	call	mk_elem
	movl	%eax, %esi
	call	.Lme_one
	call	mk_app
.Lml_l:	movl	(%r13), %edi			/* the same things in another order, or some of them */
	movl	%edi, %eax
	testl	%edi, %edi
	jle	.Lme_out
	ROW	%edi
	movzbl	(%rax), %ecx
	movl	8(%rax), %ebx
	movl	%edi, %eax
	cmpl	$1, %ecx
	jne	.Lme_out
	call	mk_elem
	movl	%eax, %r12d
	movl	%ebx, %edi			/* what is known of the command of a shell stays, and there may be nothing */
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %edi
.Lml_l1:
	movl	$P_NONE, %esi
	call	mk_next
	movl	%eax, %edx
	movl	%r12d, %esi
	movl	$1, %edi
	call	mk_mk
	jmp	.Lme_out
.Lml_m:	movl	(%r13), %edi			/* list_map(xs,f) */
	call	mk_elem
	movl	%eax, %esi
	call	.Lme_one
	call	mk_app
1:	movl	%eax, %r12d
	movl	%eax, %edi
	jmp	.Lml_l1
.Lme_one:					/* the second argument, that is a function, and the only thing that it gets, esi > edi esi */
	xorl	%edx, %edx
	movl	$4, %edi
	call	mk_mk
	movl	%eax, %esi
	movl	4(%r13), %edi
	ret
.Lml_n:	movl	$2, %edi			/* map_new() */
	xorl	%esi, %esi
	xorl	%edx, %edx
	call	mk_mk
	jmp	.Lme_out
.Lml_q:	movl	4(%r13), %edi			/* map_set(m,k,x) */
	movl	8(%r13), %esi
	call	mk_j
	movl	%eax, %ebx
	movl	(%r13), %edi
	testl	%edi, %edi
	jle	8f
	ROW	%edi
	cmpb	$2, (%rax)
	jne	8f
	movl	4(%rax), %edi
	movl	%ebx, %esi
	call	mk_j
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$2, %edi
	call	mk_mk
	jmp	.Lme_out
8:	movl	%ebx, %edi
	jmp	5b
.Lml_o:	movl	(%r13), %edi			/* map_get(m,k), map_or(m,k,x) */
	call	mk_elem
	movl	%eax, %edi
	movl	8(%r13), %esi
	call	mk_j
	jmp	.Lme_out
.Lml_k:	movl	(%r13), %edi			/* keys(m) */
	call	mk_flat
	jmp	1b
.Lml_h:	movl	4(%r13), %edi			/* ffi_sym(lib,name) */
	call	mk_flat
	jmp	.Lme_out
.Lml_t0: movl	(%r13), %edi			/* ffi_str(p) */
	call	mk_flat
	testl	$M_ADR, %eax
	jne	.Lml_s
	orl	$CLEAN, %eax
	jmp	.Lme_out
.Lml_i:	movl	(%r13), %edi			/* ffi_call(f,args), ffi_int */
	call	mk_flat
	movl	%eax, %r14d
	leaq	mk_cfn(%rip), %rdx
	testl	$M_UNK, %eax
	je	1f
	movl	4(%r13), %edi
	movl	$M_ALL, %esi
	call	mk_hurt
	jmp	.Lml_s
1:	movl	$M_PATH, %esi
	testl	$M_FPA, %r14d
	je	2f
	movl	4(%r13), %edi
	call	mk_hurt
2:	movl	4(%r13), %edi			/* symlink(what it says, path): what it says is as what is written in a file */
	testl	%edi, %edi
	jle	21f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	21f
	movl	8(%rax), %edi
21:	testl	$M_FPB, %r14d
	call	3f
	movl	4(%r13), %edi
	call	mk_first
	movl	%eax, %edi
	movl	$M_PATH, %esi
	testl	$M_FP, %r14d
	call	3f
	movl	$M_PROG, %esi
	testl	$M_FG, %r14d
	call	3f
	pushq	%rdi				/* execl("/bin/sh","sh","-c",..) */
	pushq	%rdi
	movl	4(%r13), %edi
	call	mk_cmd
	movl	%eax, %edi
	movl	$M_SH, %esi
	testl	$M_FG, %r14d
	call	3f
	popq	%rdi
	popq	%rdi
	movl	$M_SH, %esi
	testl	$M_FX, %r14d
	call	3f
	testl	$M_OUT, %r14d
	jne	.Lml_s
	movl	$CLEAN, %eax
	testl	$M_ADR, %r14d
	jne	.Lme_out
	leaq	4(%r13), %rdi			/* the text that it gives may have what it got */
	leal	-1(%r12), %esi
	call	mk_made
	andl	$~M_ADR, %eax
	jmp	.Lme_out
3:	je	4f
	pushq	%rdi
	leaq	mk_cfn(%rip), %rdx
	call	mk_hurt
	popq	%rdi
4:	ret
.Lme_out:
	movq	%rbp, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* the first thing of the list edi, or all of it when it is no list > eax */
mk_first:
	movl	%edi, %eax
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	mk_flat
	movl	4(%rax), %eax
9:	ret

/* ---- a place that hurts ----------------------------------------------------------------------------------------------------------------------- */

/* the value edi gets to a place of the use esi, rdx its name: nobody looked at it for that > the program ends. The first time only to know it: then all is
 * looked at once more, with where each mark comes from. Keeps edi */
	.type	mk_hurt, @function
mk_hurt:
	pushq	%rdi
	pushq	%rsi
	pushq	%rdx
	call	mk_flat
	popq	%rdx
	popq	%rsi
	popq	%rdi
	testl	%esi, %eax
	jne	1f
	ret
1:	cmpl	$0, mk_say(%rip)
	jne	2f
	movl	$1, mk_say(%rip)
	movq	mk_sp(%rip), %rsp
	jmp	.Lmk_again
2:	andq	$-16, %rsp
	movl	%eax, %ebx
	movl	%esi, %r12d
	movq	%rdx, %r13
	subq	$48, %rsp			/* the last one that is not of std, and what it called: up to six on the way */
	xorl	%r15d, %r15d
	movq	mk_me(%rip), %r14
	movq	%r14, %rcx
3:	movslq	A_F(%rcx), %rax
	movq	mk_f(%rip), %rdx
	movq	(%rdx,%rax,8), %rdx
	cmpl	$0, F_OWN(%rdx)
	je	4f
	leaq	(%rax,%rax,2), %rsi
	shlq	$5, %rsi
	addq	fns(%rip), %rsi
	movq	A_UP(%rcx), %rcx
	testq	%rcx, %rcx
	jne	31f
	movq	%r14, %rcx
	jmp	4f
31:	movq	8(%rsi), %r13
	movq	%r13, (%rsp,%r15,8)
	cmpl	$5, %r15d
	adcl	$0, %r15d
	jmp	3b
4:	movslq	A_F(%rcx), %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	%rax, chk_fn(%rip)
	movl	A_LINE(%rcx), %eax
	movl	%eax, chk_loc(%rip)
	decl	%r15d				/* "open > create > ci" */
	jle	43f
	leaq	mk_way(%rip), %rdi
41:	movq	(%rsp,%r15,8), %rsi
	movl	$60, %ecx
42:	lodsb
	stosb
	testb	%al, %al
	je	44f
	decl	%ecx
	jne	42b
44:
	movl	$' '|'>'<<8|' '<<16, -1(%rdi)
	addq	$2, %rdi
	decl	%r15d
	jns	41b
	movb	$0, -3(%rdi)
	leaq	mk_way(%rip), %r13
43:	movl	%ebx, %eax
	andl	$ORG, %eax
	shrl	$13, %eax
	imulq	$24, %rax, %rbp
	leaq	mk_said(%rip), %r15		/* where it comes from, in words */
	testl	%ebp, %ebp
	je	51f
	addq	mk_og(%rip), %rbp
	movslq	8(%rbp), %rax
	leaq	(%rax,%rax,2), %r15
	shlq	$5, %r15
	addq	fns(%rip), %r15
	movl	12(%rbp), %edi
	call	dbg_unpack
	movl	%edx, %r8d
	leaq	mk_txt(%rip), %rdi
	movl	$512, %esi
	movslq	16(%rbp), %rdx
	leaq	mk_hows(%rip), %rcx
	movslq	(%rcx,%rdx,4), %rdx
	addq	%rcx, %rdx
	movq	(%rbp), %rcx
	subq	$32, %rsp
	movslq	%r8d, %r8
	movq	%r8, 8(%rsp)
	movq	%rax, (%rsp)
	movq	(%r15), %r8
	movq	8(%r15), %r9
	xorl	%eax, %eax
	call	snprintf@PLT
	addq	$32, %rsp
	leaq	mk_txt(%rip), %r15
51:	movl	%r12d, %edi			/* what it takes */
	leaq	mk_wants_c(%rip), %r14
	cmpl	$M_ALL, %r12d
	je	6f
	leaq	mk_wants(%rip), %r14
53:	shrl	$1, %edi
	jc	6f
52:	incq	%r14
	cmpb	$0, -1(%r14)
	jne	52b
	jmp	53b
6:	movl	%ebx, %ecx
	andl	$M_ALL, %ecx
	cmpl	$M_ALL, %ecx
	je	7f
	xorl	$M_ALL, %ecx			/* verified, but for something else (E341) */
	movl	%ecx, %edi
	call	mk_word
	movq	%rax, %rcx
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r15, %r8
	leaq	mk_other(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
7:	movl	%r12d, %edi
	call	mk_word
	movq	%rax, %r8
	movq	%r13, %rsi
	movq	%r14, %rdx
	movq	%r15, %rcx
	leaq	mk_bad(%rip), %rdi
	leaq	mk_badc(%rip), %rax
	cmpl	$M_ALL, %r12d
	cmove	%rax, %rdi
	xorl	%eax, %eax
	call	al_die

/* the function edi by itself: nobody of the program calls it, or it is main. What gets to it is what its head says */
	.type	mk_alone, @function
mk_alone:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	call	mk_fn
	movq	%rax, %r12
	movl	$1, F_ROOT(%r12)
	xorl	%edx, %edx
	movslq	F_NP(%r12), %r13
1:	decq	%r13
	js	2f
	movl	$CLEAN, %esi
	cmpl	$3, F_SIZE(%r12,%r13,8)
	jne	11f
	movl	F_SIZE+4(%r12,%r13,8), %ecx	/* x:V[S,path] is good for that and for nothing else */
	orl	$M_ALL, %esi
	xorl	%ecx, %esi
11:	movl	$4, %edi
	call	mk_mk
	movl	%eax, %edx
	jmp	1b
2:	movl	%ebx, %edi
	movl	%edx, %esi
	call	mk_call
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* all of the program that is loaded, once its types are right (load_pipeline) */
	.globl	mk_run
	.type	mk_run, @function
mk_run:
	cmpq	$0, cmd_path(%rip)		/* our own commands were looked at by the tests, and what --aot builds just before */
	jne	99f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	chk_mod(%rip)
	pushq	chk_fn(%rip)
	pushq	chk_loc(%rip)
	movq	%rsp, mk_sp(%rip)
	movl	$0, mk_say(%rip)
.Lmk_again:
	call	mk_reset
	movl	$-1, mk_file(%rip)
	movslq	nfns(%rip), %rsi
	movl	$255, %eax
	movl	$VH-1, %ecx
	cmpl	$50, %esi
	cmova	%ecx, %eax
	movl	%eax, mk_mask(%rip)
	movl	$8, %edi
	call	calloc@PLT
	movq	%rax, mk_f(%rip)
1:	incl	mk_when(%rip)
	movl	$0, mk_dirty(%rip)
	movl	$0, mk_dep(%rip)
	movl	$0, mk_chg(%rip)
	movl	$DONE, mk_low(%rip)
	xorl	%ebx, %ebx			/* main, and then who is not called by it. Of ours only what is called: the tests look at the rest */
2:	cmpl	nfns(%rip), %ebx
	jge	3f
	leaq	(%rbx,%rbx,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdi
	leaq	mk_main(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	jne	21f
	movl	%ebx, %edi
	call	mk_own
	testl	%eax, %eax
	jne	21f
	movl	%ebx, %edi
	call	mk_alone
21:	incq	%rbx
	jmp	2b
3:	xorl	%ebx, %ebx
4:	cmpl	nfns(%rip), %ebx
	jge	5f
	movq	mk_f(%rip), %rax
	movq	(%rax,%rbx,8), %rax
	testq	%rax, %rax
	je	41f
	cmpl	$0, F_ROOT(%rax)
	jne	42f
	cmpl	$0, F_N(%rax)
	jne	43f
41:	movl	%ebx, %edi
	call	mk_own
	testl	%eax, %eax
	jne	43f
42:	movl	%ebx, %edi
	call	mk_alone
43:	incq	%rbx
	jmp	4b
5:	xorl	%ebx, %ebx			/* and the functions that went where nobody knows who calls them, with anything */
6:	cmpq	mk_es+8(%rip), %rbx
	jae	7f
	xorl	%edx, %edx
	movl	$8, %ebp
61:	movl	$CLEAN|M_ALL, %esi
	movl	$4, %edi
	call	mk_mk
	movl	%eax, %edx
	decl	%ebp
	jne	61b
	movl	%edx, %esi
	movq	mk_es(%rip), %rax
	movl	(%rax,%rbx), %edi
	call	mk_clos
	addq	$4, %rbx
	jmp	6b
7:	movl	mk_chg(%rip), %eax
	orl	%eax, mk_dirty(%rip)
	cmpl	$0, mk_dirty(%rip)
	jne	1b
	cmpl	$0, mk_say(%rip)
	jne	8f
	call	mk_reset
	popq	chk_loc(%rip)
	popq	chk_fn(%rip)
	popq	chk_mod(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
99:	ret
8:	leaq	mk_lost(%rip), %rdi		/* it was wrong, and now it is not: that is ours */
	xorl	%eax, %eax
	call	al_die

	.bss
	.balign	8
mk_txt:	.skip	512
mk_way:	.skip	400
	.section .rodata
mk_main: .string "main"
mk_ret:	.string	"ret"
mk_pn:	.string	"Some", "Ok", "Err", ""
mk_nobody: .string "a function that nobody knows"
mk_cfn:	.string	"ffi_call"
mk_shells:					/* L_ and the name */
	.irp	x, sh, bash, dash, zsh, ksh, ash, mksh
	.byte	L_SH
	.string	"\x"
	.endr
	.irp	x, cmd, powershell, pwsh
	.byte	L_WIN
	.string	"\x"
	.endr
	.byte	0
mk_uses: .string "path", "sql", "shell", "program", "html", ""
mk_wants: .string "a path", "a question of SQL", "a command", "the name of a program", "HTML"
mk_wants_c: .string "a text, for a C function that Lyn does not know,"
	.balign	4
mk_hows: .long	mk_how0-mk_hows, mk_how1-mk_hows, mk_how2-mk_hows
mk_how0: .string "what `%s` brings from outside in %s.%s at %s:%lld"
mk_how1: .string "what `%s` guesses in %s.%s at %s:%lld"
mk_how2: .string "`%s`, that is not verified: the head of %s.%s at %s:%lld says so"
mk_said: .string "the head of the function says so"
mk_bad:	.string	"E340: `%s` takes %s, and here it gets %s: a function that looks at it first, and whose head says >V[S,%s], can let it in"
mk_badc: .string "E340: `%s` takes %s and here it gets %s"
mk_other: .string "E341: `%s` takes %s, and what it gets here was only verified as V[S,%s]: %s"
mk_lost: .string "what comes from outside gets to a place that hurts, and nobody knows from where"
mk_nouse: .string "E343: V[T,%s] says no use: there are V[T,path], V[T,sql], V[T,shell], V[T,program] and V[T,html]"
mk_blind: .string "E342: `%s` says >V[S,%s], and it looks at nothing: it has no condition, and works nothing out"
/* What the functions of the language do with marks: a letter, where it hurts, and the name.
 *	c nothing of its arguments is in what it gives	u it is made of all of them	v of the first one	j as u, and that is no way to look at it
 *	s it comes from outside		b a guess	a a list of parts of the first one	d a list from outside
 *	the others are one or two functions each: see .Lml_
 *	p q x g the first argument is a path, SQL, a command, a program  P the second one is a path  G the first thing of a list is a program  h a path and HTML
 * One that is not here gives what comes from outside. And C functions, in capital letters:
 *	A it gives a number, or an address	B an address with a text of ours	C a number that it reads in memory	P its first argument is a path
 *	Q all of them are	R the second one is	G it is a program	X a command */
mk_names:
	.macro	MK	c, n:vararg
	.irp	x, \n
	.string	"\c\x"
	.endr
	.endm
	MK	c-, len, str_len, str_find, str_count, str_contains, json_ok, file_exists, is_tainted, is_foreign, exit, now_ms, assert, range, args, env_get, random_int, random_seed
	MK	c-, ffi_free, ffi_mem, ffi_put, ffi_putf, mem_same, mem_rev, mem_xor, mem_aes, mem_sha, mem_chacha, mem_stretch, mem_unb64, mem_poly, mem_ghash, mem_slh, mem_sponge
	MK	c-, mem_unpack, mem_count, mem_put, mem_lex, mem_has, mem_match, mem_ring, mem_msgpack, big_less, big_swap, big_add, big_sub, big_mont, big_ninv, big_prog
	MK	c-, px_box, px_glyph, px_text, px_free, px_clip, px_ring, px_new, px_data, px_sync, px_scale, px_image, px_line, px_copy, px_fade, ol_line, ol_quad, ol_new, ol_mask
	MK	u-, name_id, name_of
	MK	c-, io_copy, io_cmp, io_sort, io_count, io_lines, io_last, io_uniq, io_number, io_grep, label_flows, label_ok, provenance_ok, h, x, y, z, s, t
	MK	c-, clock_tick, clock_now, happens_before, qalloc, cx, cz, rx, ry, rz, swap, measure, measure_shots, sample_bernoulli, sample_uniform, recursion_limit, gc_sweep
	MK	c-, dict_set, dedup_put, world_has_stash, txt_len, sleep_ms
	MK	cp, write_file, px_load
	MK	cP, px_save, io_walk
	MK	ch, html_write, css_write
	MK	cg, ffi_lib
	MK	j-, str_concat, str_join, print, join3
	MK	u-, str_trim, str_upper, str_lower, json_stringify, json_parse, to_float, to_int, str_int, str_float, str_chr, F_of, str_format, abs, clamp, fma, pow, sqrt
	MK	u-, sin, cos, tan, asin, acos, atan, atan2, exp, ln, floor, ceil, epi_unwrap, epi_tag, verify_gate, verified, list_sum, provenance, label, label_unwrap, label_of
	MK	u-, provenance_wire, provenance_hash, provenance_extend, provenance_parse, intent_k, scar_share, wrapping_add, wrapping_sub, wrapping_mul, canon_eq, wire_out
	MK	v-, str_slice, txt_slice, str_code, str_hex
	MK	a-, str_split, txt_list
	MK	r-, str_replace
	MK	g-, get
	MK	p-, push
	MK	e-, list_set
	MK	l-, list_slice, list_rev, list_sort
	MK	f-, list_filter
	MK	m-, list_map
	MK	n-, map_new
	MK	q-, map_set
	MK	o-, map_get, map_or
	MK	k-, keys
	MK	h-, ffi_sym
	MK	i-, ffi_call, ffi_int, ffi_callf
	MK	t-, ffi_str
	MK	dp, list_dir
	MK	sp, read_file, read_file_soft
	MK	sx, sh_eval, js_eval, py_call, c_eval, asm_eval, lua_eval, perl_eval, deno_eval, browser_eval
	MK	sq, sql_eval, pg_eval, sql_ask, pg_ask
	MK	sG, proc_run
	MK	s-, taint, foreign, boundary_admit
	MK	b-, assume, infer, infer_p, measure_inferred
	.byte	0
mk_namec:
	MK	A-, memcpy, strdup, close, dup2, read, memset, setenv, _exit, fork, kill, memmove, write, getpid, waitpid, access, socket, prctl, poll, mmap, memmem, signal, munmap
	MK	A-, getrandom, connect, calloc, malloc, realloc, usleep, nanosleep, unsetenv, lseek, explicit_bzero, __errno_location, setsid, pipe, getppid, fcntl, time, memfd_create
	MK	A-, memchr, ioctl, htonl, strndup, snprintf, send, isatty, uname, umask, strlen, shutdown, setsockopt, memcmp, listen, getuid, getgid, clock_gettime, bind, accept
	MK	A-, wait, unshare, unlockpt, strncmp, strncasecmp, strcspn, strstr, strchrnul, strftime, statx, stat, socketpair, setrlimit, getrlimit, recv, pow, posix_openpt
	MK	A-, pipe2, mprotect, madvise, localtime_r, grantpt, getsockopt, getsockname, getpeername, getentropy, futimens, free, fchmod, environ, cos, alarm, readlink
	MK	A-, win_proc, win_dll, win_call, win_window, win_events
	MK	B-, strerror, getenv, ptsname, realpath
	MK	C-, strtoull, atoll, strtod
	MK	P-, open, fopen, unlink, rmdir, mkdir, chdir, chmod, chown, opendir, truncate, creat, remove, mkfifo, mount, umount
	MK	Q-, rename, link
	MK	R-, symlink
	MK	G-, execv, execvp, execve, execl, posix_spawn, posix_spawnp, dlopen
	MK	X-, system, popen
	.byte	0
	.section	.note.GNU-stack,"",@progbits
