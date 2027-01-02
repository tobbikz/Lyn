/* What comes from outside, and where it gets to (#833, docs/MARKS.md): the marks Tn, Inf and V. All of it is worked out before the program runs, and
 * nothing of it is left in what runs.
 *
 * The program is run once here without its values: of each one only its marks are known. A function is looked at once for each different set of marks
 * that gets to its parameters (a row of mk_c), so what one that joins two texts gives to somebody is not what it gives to somebody else. When something changes that
 * was already asked for it is looked at once more, until nothing does: a function that calls itself, or others that call it, by itself; for a variable of a closure, all.
 * Values only get more marks, so it ends.
 *
 * A value has 32 bits. 0: none was seen yet. With bit 31: one thing, whose marks are in bits 0 to 13, and in 14 to 30 where the first one came from (a row of
 * mk_og, only when there is something to say). Any other is a row of mk_v, 16 bytes, and equal ones are the same row:
 *	1 a list: the first thing, all the others	2 a map, Some(x), Ok(x), one of an enum: all that it has, what Err has	3 a record: its number in recs, its fields (4)
 *	4 one of those fields, the next ones		5 a function: which one (6), and more that it may be (5)
 *	6 it: a closure (mk_cl) and the row of mk_c of who made it, or FNV and a function of the program
 *	32 a text that is written there and says something: L_, what a C function, a program or an option with that name does; its marks (8), 0 none: it is clean. Digits, and
 *	   what begins with an option that is written, are one too, with marks
 *	33 the others of a list, and what is known of what comes next in it (34): P_, and what starts of it (35): the commands of a shell, and (36) programs and SQL
 * What has more than 4 of those one inside of the other is one thing with all the marks.
 *
 * Marks: a bit for each use. All six is Tn or Inf; when some are missing somebody looked at it for those, V[S,path]. Joining and cutting give the six
 * again. The bits after them: M_ADR nobody knows whose text is at that address; M_PTR it is an address, or it is made of one: what is there may be from outside;
 * M_MADE it was not written like that in the program; and of the others of a list M_LAST its last thing may be a -c, M_AFTER
 * something from outside came just after such a one. M_DIG digits of a number from outside are in it, M_NEG after a -, M_SAFE it does not end in -.
 *
 * A mark goes with what a text, a number or a list is made of; the digits of a number (str_int, str_float) have none, as nothing can be written with them, and the
 * number keeps its own, for str_chr and ffi_put. Not with what chose it: a condition, a position, a length, the name in a map.
 */
	.section .note.GNU-stack,"",@progbits
	.set	M_PATH, 1
	.set	M_SQL, 2
	.set	M_SH, 4
	.set	M_PROG, 8
	.set	M_HTML, 16
	.set	M_URL, 32
	.set	M_ALL, 63
	.set	M_ADR, 64
	.set	M_PTR, 128
	.set	M_MADE, 256
	.set	M_LAST, 512
	.set	M_AFTER, 1024
	.set	WRITTEN, 0x80000000|M_ADR
	.set	CLEAN, WRITTEN|M_MADE
	.set	M_DIG, 2048				/* the digits of a number from outside are in it */
	.set	M_NEG, 4096				/* and they come right after a -, or nobody knows after what: with a number below 0 that is --, a comment of SQL */
	.set	M_SAFE, 8192				/* a text that does not end in - */
	.set	ORGS, 14
	.set	ORG, 0x7FFFC000
	.set	EMPTY, WRITTEN|M_SAFE			/* 8 of the row of "", and what WRITTEN alone and 0 there are too */
	.set	LIT, 32
	.set	REST, 33
	.set	NEXT, 34
	.set	USES, 35
	.set	USES2, 36
	/* a C function */
	.set	L_OURS, 1				/* it gives an address with a text of ours */
	.set	L_OUT, 2				/* what it gives may be from outside */
	.set	L_UNK, 4				/* there is none that is known */
	.set	L_P1, 8					/* its first argument is a path, any, the second one */
	.set	L_PALL, 16
	.set	L_P2, 32
	.set	L_G1, 64				/* a program */
	.set	L_G2, 128
	.set	L_X, 256				/* a command */
	.set	L_W, 512				/* it writes the others where the first one says */
	.set	L_RD, 1024				/* and what comes from outside where the second one says */
	.set	L_ENV, 2048				/* setenv */
	/* a program, in a list that starts one (mk_progs) */
	.set	L_SH, 1<<12				/* sh, /bin/bash.. */
	.set	L_WIN, 1<<13				/* cmd, powershell.. : all that comes after it is a command */
	.set	L_IN, 1<<14				/* python3.. : -c, -e */
	.set	L_AWK, 1<<15				/* the first thing that is no option is a program of its own */
	.set	L_WRAP, 1<<16				/* env, sudo.. : it starts another one */
	.set	L_SSH, 1<<17				/* after the first thing that is no option all is a command */
	.set	L_LITE, 1<<18				/* sqlite3: a file, and then SQL */
	.set	L_SQL, 1<<19				/* psql, mysql: -c, -e */
	/* an option */
	.set	L_DASH, 1<<20				/* -x, +x */
	.set	L_C, 1<<21				/* -c, -lc: a shell takes a command after it */
	.set	L_E, 1<<22				/* -c, -e, --command..: the others too */
	.set	L_E2, 1<<23				/* -p, --eval..: only of a program that is known: lyn --eval takes a file */
	.set	L_F, 1<<24				/* -f, -File: a file with it */
	.set	L_O, 1<<25				/* -o: a name after it, for a shell, */
	.set	L_OS, 1<<26				/* for ssh, */
	.set	L_OW, 1<<27				/* for those of L_WRAP */
	.set	L_EXEC, 1<<28				/* find -exec */
	.set	L_VAL, 1<<29				/* A=b, 5 */
	.set	L_KEY, 1<<30				/* PATH=, LD_PRELOAD: what a program that starts looks at */
	.set	L_MADE, 1<<31				/* or it is another one, that is not written */
	.set	L_LETE, L_P1				/* of one with L_DASH: an e among its letters, perl -ne */
	.set	L_BARE, L_P2				/* it is - or -- */
	.set	L_OA, L_PALL				/* for awk: a name after it */
	.set	L_NOIN, L_G1				/* for ssh, -N -n -f: it does not read its input */
	/* what is known of what comes next in a list */
	.set	P_SH, 1					/* a shell was there, and only options after it */
	.set	P_CMD, 2				/* its -c too */
	.set	P_WIN, 4
	.set	P_NONE, 8				/* the list may be empty: what comes next may be its first thing */
	.set	P_DONE, 16				/* the command was there, or a file: what comes next are its arguments. The only one that has to be sure */
	.set	P_NAME, 32				/* what comes next belongs to an option */
	.set	P_IN, 64
	.set	P_AWK, 128
	.set	P_WRAP, 256
	.set	P_SSH, 512
	.set	P_LITE, 1024
	.set	P_LITE2, 2048
	.set	P_SQL, 4096
	.set	P_SQLA, 8192				/* a question */
	.set	P_ANY, 16384				/* a program that is not known */
	.set	P_READ, 32768				/* one of those that is known reads its input: cmd, ssh h, psql without a -c */
	.set	P_HOST, 65536				/* ssh h: all that comes is a command, but options before it */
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
	.set	O_TRY, 10				/* 8  16 or_else: what it is when there is nothing in it */
	.set	O_APP, 11				/* 8 the function  24.. */
	.set	O_MET, 12				/* 8 of what  16 the name  24.. */
	.set	O_CALL, 13				/* 8 the function  24.. */
	.set	O_VARI, 14				/* 8 1 it is Err  16 the types of what it carries, when one of them has a mark  24.. */
	.set	O_AS, 16				/* 8 the value  16 the type written after it */
	.set	O_LANG, 15				/* 8 its letter  12 where it hurts  16 its name  24.. */

	/* a function: */
	.set	F_BLOCK, 0
	.set	F_PRE, 8
	.set	F_CAP, 16				/* a byte for each variable: a closure uses it */
	.set	F_NV, 24				/* how many */
	.set	F_NP, 28
	.set	F_RT, 32				/* what its head says that it gives: 0 nothing to do  1 no text  2 Tn, Inf  3 V, for F_RU  4 a number  5 an Option or a Result with one of those in it  6 a map  7 a record */
	.set	F_RU, 36
	.set	F_PT, 40				/* the same of each parameter, 8 bytes: 2 Tn, Inf  3 V, for.. */
	.set	F_N, 48					/* how many rows of mk_c */
	.set	F_TOP, 52
	.set	F_OWN, 56				/* 1 it is of std or src/lang */
	.set	F_ROOT, 60				/* it is looked at by itself */
	.set	F_POST, 64
	.set	F_RET, 72				/* the variable `ret` of it */
	.set	F_LOOKS, 76				/* 1 it looks at something  2 that is being asked */
	.set	F_LESS, 80				/* a condition p<N on one of its parameters, N from 0 to 9: 1 + which one, and N at 84. Who calls it with a number that is written says if it is so */
	.set	F_VAL, 88				/* the first value of what a module remembers (values.S): what is in it, and 1 somebody had it */
	.set	F_HAD, 92
	.set	F_SIZE, 96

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
mk_reads: .skip 8				/* the function that is read: F_ */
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
mk_sv:	.skip	24				/* the functions that are called by the one that is read, while it looked at nothing */
mk_vecs_end:
mk_sx:	.skip	4*256				/* the last name with that hash, and one more */
mk_f:	.skip	8				/* each function: 0 not read yet */
mk_piece: .skip	8				/* how big the next piece is */
mk_room: .skip	8				/* memory for what is read: the last piece, where, its end */
mk_at:	.skip	8
mk_end:	.skip	8
mk_boxes: .skip	F_SIZE				/* all the boxes: only its F_VAL and F_HAD */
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
mk_madeof: .skip 4				/* the marks that mk_made looked at */
mk_looks: .skip	4				/* it looks at something, or works it out */
mk_file: .skip	4				/* the last file that mk_own asked for, and its answer */
mk_fown: .skip	4
mk_rdeep: .skip	4				/* in how many records mk_head, mk_demand and mk_any are */
mk_how: .skip	4				/* 3 the head that mk_tn is for says Inf */
mk_asking: .skip	4				/* it is asked if one that is called looks at something */
mk_as: .skip	4				/* 1 a type written after a value has a mark */
mk_ev: .skip	4				/* 1 an enum carries a mark */
	.balign	8
mk_recs: .skip	8				/* each record, 8 bytes: 1 it has a mark in it, 2 a Tn or an Inf; the uses of its V. 0 when no record has one */
mk_mod: .skip	8				/* the module of the types that are looked at */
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
	movq	$0, mk_recs(%rip)
	movq	$0, F_VAL+mk_boxes(%rip)
	movl	$0, mk_rdeep(%rip)
	movl	$0, mk_ev(%rip)
	movl	$0, mk_as(%rip)
	movl	$0, mk_asking(%rip)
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
	jne	5f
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
	andl	$~ORG, %eax
	testl	$M_SAFE, %eax			/* both have to be */
	jne	4f
3:	testl	%ecx, %ecx
	je	1f
	testl	%edx, %edx
	je	2f
	testl	$M_ALL, %edi			/* the one with marks says where it is from, and not the digits */
	je	5f
	testl	$M_ALL, %esi
	je	2f
	cmpl	%ecx, %edx
	jae	2f
1:	movl	%edx, %ecx
2:	orl	%ecx, %eax
	ret
4:	testl	$M_SAFE, %edi
	je	41f
	testl	$M_SAFE, %esi
	jne	3b
41:	andl	$~M_SAFE, %eax
	jmp	3b
5:	testl	$M_ALL, %esi
	jne	1b
	jmp	2b

/* mk_tail, of one that may be another one too: "" and "b" at the end of something say nothing of how it ends */
mk_tailj:
	call	mk_tail
	testl	%edi, %edi
	jle	1f
	cmpl	$EMPTY, %eax
	jne	1f
	ROW	%edi
	cmpl	$EMPTY, 8(%rax)
	movl	$EMPTY, %eax
	jne	1f
	movl	$CLEAN, %eax
1:	ret

/* the text edi, one thing or the row of one that is written, as one thing that has M_SAFE when it does not end in - > eax. rcx is lost */
mk_tail:
	movl	%edi, %eax
	testl	%edi, %edi
	js	1f
	je	2f
	ROW	%edi
	cmpb	$LIT, (%rax)
	movl	8(%rax), %eax
	jne	3f
	testl	%eax, %eax
	je	2f
	ret
1:	cmpl	$WRITTEN, %eax
	jne	4f
2:	movl	$EMPTY, %eax
4:	ret
3:	movl	$CLEAN, %eax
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
	movl	$WRITTEN, %r12d
1:	testl	%ebx, %ebx
	je	8f
	js	7f
	ROW	%ebx
	movzbl	(%rax), %ecx
	cmpl	$LIT, %ecx
	jae	6f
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
6:	jne	62f				/* a text that is written */
	movl	8(%rax), %edi
	testl	%edi, %edi
	jne	61f
	movl	4(%rax), %ebx
	movl	$WRITTEN, %edi
	testl	%ebx, %ebx
	jns	61f
	orl	$M_MADE, %edi
61:	cmpl	$WRITTEN, %edi			/* it ends in - */
	jne	63f
	movl	$CLEAN, %edi
63:	movl	%r12d, %esi
	call	mk_or
	movl	%eax, %r12d
	jmp	8f
62:	movl	4(%rax), %ebx			/* the others of a list: what is known of them is there too */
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

/* what is known of two lists, NEXT: P_ of both, but P_DONE has to be in each one. esi may be 0: nothing is known of that one > eax */
	.type	mk_jn, @function
mk_jn:
	pushq	%rbx
	ROW	%edi
	movl	4(%rax), %ebx
	movl	8(%rax), %edi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	testl	%esi, %esi
	je	1f
	ROW	%esi
	movl	4(%rax), %edx
	movl	8(%rax), %ecx
1:	movl	%ebx, %eax
	xorl	%edx, %eax
	andl	$P_DONE, %eax
	orl	%edx, %ebx
	xorl	%eax, %ebx
	movl	%ecx, %esi
	call	mk_ju
	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$NEXT, %edi
	popq	%rbx
	jmp	mk_mk
/* what starts of two lists, USES > eax */
	.type	mk_ju, @function
mk_ju:
	movl	%edi, %eax
	testl	%esi, %esi
	je	9f
	movl	%esi, %eax
	testl	%edi, %edi
	je	9f
	cmpl	%esi, %edi
	je	9f
	ROW	%edi
	movq	%rax, %rcx
	ROW	%esi
	pushq	%rbx
	movzbl	(%rax), %ebx
	pushq	4(%rcx)
	pushq	4(%rax)
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	cmpl	$USES2, %ebx
	je	1f
	call	mk_ju
	jmp	2f
1:	call	mk_j
2:	popq	%rsi
	popq	%rdi
	pushq	%rax
	pushq	%rax
	call	mk_j
	popq	%rdx
	popq	%rdx
	movl	%eax, %esi
	movl	%ebx, %edi
	popq	%rbx
	jmp	mk_mk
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
	je	63f
	testl	$M_ALL|M_PTR, %r12d		/* a text that is written, or another clean one: it may still be the first */
	jne	3f
	movl	4(%rax), %esi
	orl	$L_UNK, %esi
	testl	$M_MADE, %r12d
	je	72f
	orl	$L_MADE, %esi
72:	pushq	%rsi
	movl	%ebx, %edi
	call	mk_tailj
	pushq	%rax
	movl	%r12d, %edi
	call	mk_tailj
	movl	%eax, %edi
	popq	%rsi
	call	mk_or
	movl	%eax, %edx
	andl	$~M_MADE, %eax
	cmpl	$EMPTY, %eax
	movl	$0, %eax
	cmove	%eax, %edx
	popq	%rsi
	movl	$LIT, %edi
	call	mk_mk
	jmp	8f
6:	cmpl	$REST, %r13d
	je	61f
	cmpl	$REST, %edx
	je	62f
	cmpl	%r13d, %edx
	jne	3f
	movl	4(%rcx), %esi			/* two texts */
	orl	4(%rax), %esi
	jmp	72b
61:	cmpl	$REST, %edx
	jne	63f
	movl	8(%rcx), %edi
	movl	8(%rax), %esi
	pushq	4(%rcx)
	pushq	4(%rax)
	call	mk_jn
	popq	%rsi
	popq	%rdi
	jmp	64f
62:	xchgl	%ebx, %r12d			/* ebx has the row of the others of a list, r12 is more of them */
63:	ROW	%ebx
	pushq	4(%rax)
	movl	8(%rax), %edi
	xorl	%esi, %esi
	call	mk_jn
	popq	%rdi
	movl	%r12d, %esi
64:	pushq	%rax
	call	mk_j
	movl	%eax, %esi
	popq	%rdx
	movl	$REST, %edi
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
	jne	1f
	movl	8(%rax), %edx
	movl	4(%rax), %edi
	ROW	%edx
	movl	4(%rax), %ecx
	movl	8(%rax), %edx
	andl	$~P_DONE, %ecx
	orl	%ecx, %esi
1:	pushq	%rdi
	movl	$NEXT, %edi
	call	mk_mk
	movl	%eax, %edx
	popq	%rsi
	movl	$REST, %edi
	jmp	mk_mk
/* the others of a list, edi, as they are > eax. Only rax is lost */
mk_others:
	movl	%edi, %eax
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$REST, (%rax)
	movl	4(%rax), %eax
	cmovne	%edi, %eax
	testl	%eax, %eax
	jns	1f
	andl	$~(M_LAST|M_AFTER), %eax
1:	ret
/* what is known of the list edi > eax P_, ecx its row USES, edx its others as one thing. 0 nothing */
mk_known:
	xorl	%ecx, %ecx
	xorl	%edx, %edx
	xorl	%eax, %eax
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	cmpb	$1, (%rax)
	movl	8(%rax), %edx
	movl	$0, %eax
	jne	9f
	testl	%edx, %edx
	jle	9f
	ROW	%edx
	cmpb	$REST, (%rax)
	movl	$0, %ecx
	jne	8f
	movl	4(%rax), %edx
	movl	8(%rax), %ecx
	ROW	%ecx
	movl	8(%rax), %ecx
	movl	4(%rax), %eax
	jmp	9f
8:	xorl	%eax, %eax
9:	ret

/* what does the thing esi say in a list? > ecx L_, edx its marks. rsi rdi are kept */
mk_says:
	xorl	%ecx, %ecx
	movl	$CLEAN, %edx
	testl	%esi, %esi
	je	9f
	js	1f
	ROW	%esi
	cmpb	$LIT, (%rax)
	jne	2f
	movl	4(%rax), %ecx
	movl	8(%rax), %edx
	testl	%edx, %edx
	jne	3f
	movl	$WRITTEN, %edx
3:	testl	%ecx, %ecx
	jns	9f
	orl	$M_MADE, %edx
9:	ret
1:	movl	%esi, %edx
	ret
2:	pushq	%rdi
	movl	%esi, %edi
	call	mk_flat
	movl	%eax, %edx
	xorl	%ecx, %ecx
	popq	%rdi
	ret

/* the others of a list eax, and esi comes after them: M_LAST and M_AFTER of them > eax. What a program that is not known takes for a command is known by them */
mk_after:
	testl	%eax, %eax
	je	9f
	js	3f
	movl	%eax, %edi			/* only texts that are written, until now */
	ROW	%edi
	cmpb	$LIT, (%rax)
	movl	4(%rax), %ecx
	movl	%edi, %eax
	jne	9f
	testl	$L_C|L_E, %ecx
	je	9f
	call	mk_says
	movl	%edi, %eax
	testl	$M_SH, %edx
	je	9f
	call	mk_flat
	orl	$M_AFTER, %eax
	ret
3:	movl	%eax, %edi
	call	mk_says
	movl	%edi, %eax
	testl	$M_LAST, %eax
	je	1f
	testl	$M_SH, %edx
	je	1f
	orl	$M_AFTER, %eax
1:	andl	$~M_LAST, %eax
	testl	$L_C|L_E, %ecx
	je	9f
	orl	$M_LAST, %eax
9:	ret

/* esi starts in some way, or a part of it, with the use r8d (M_SH, M_PROG, M_SQL): to the row USES edi > eax */
	.type	mk_use1, @function
mk_use1:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movl	%r8d, %r12d
	movl	%esi, %edi
	call	mk_flat
	andl	$~(M_LAST|M_AFTER), %eax
	movl	%eax, %r13d
	cmpl	$M_SH, %r12d
	jne	1f
	movl	%eax, %esi
	xorl	%edx, %edx
	jmp	3f
1:	movl	$USES2, %edi
	xorl	%esi, %esi
	xorl	%edx, %edx
	cmpl	$M_PROG, %r12d
	cmove	%r13d, %esi
	cmovne	%r13d, %edx
	call	mk_mk
	movl	%eax, %edx
	xorl	%esi, %esi
3:	movl	$USES, %edi
	call	mk_mk
	movl	%eax, %edi
	movl	%ebx, %esi
	popq	%r13
	popq	%r12
	popq	%rbx
	jmp	mk_ju

/* the list edi (1) and esi after it > eax */
	.type	mk_push, @function
mk_push:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp			/* 0 P_ after it  4 L_  8 its marks  12 1 it is the first one */
	movl	%esi, %r12d
	ROW	%edi
	movl	4(%rax), %ebx			/* the first one */
	movl	8(%rax), %edi
	xorl	%r13d, %r13d			/* P_ */
	xorl	%r14d, %r14d			/* USES */
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$REST, (%rax)
	jne	1f
	movl	4(%rax), %edi
	movl	8(%rax), %ecx
	ROW	%ecx
	movl	4(%rax), %r13d
	movl	8(%rax), %r14d
1:	movl	%edi, %ebp			/* the others */
	movl	%r12d, %esi
	call	mk_says
	movl	%ecx, 4(%rsp)
	movl	%edx, 8(%rsp)
	xorl	%eax, %eax
	testl	%ebx, %ebx
	sete	%al
	movl	%eax, 12(%rsp)
	jne	2f
	movl	%r12d, %ebx
	movl	%r12d, %ebp
	jmp	3f
2:	movl	%ebp, %eax
	movl	%r12d, %esi
	call	mk_after
	movl	%eax, %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %ebp
	testl	$P_NONE, %r13d
	je	3f
	movl	$1, 12(%rsp)
	movl	%ebx, %edi
	movl	%r12d, %esi
	call	mk_j
	movl	%eax, %ebx
3:	andl	$~P_NONE, %r13d
	movl	%r13d, (%rsp)
	movl	4(%rsp), %r15d
	testl	%r13d, %r13d
	je	.Lmp_head
	/* what each thing that is known makes of it: r13 as it was, (rsp) as it is after it */
	testl	$P_WIN, %r13d
	je	1f
	testl	$L_F, %r15d
	je	11f
	andl	$~(P_WIN|P_READ), (%rsp)
	orl	$P_DONE, (%rsp)
	jmp	1f
11:	testl	$L_C, %r15d			/* cmd /c dir, but powershell -Command - */
	je	12f
	andl	$~P_READ, (%rsp)
12:	testl	$L_BARE, %r15d
	je	13f
	testl	$L_DASH, %r15d
	je	13f
	orl	$P_READ, (%rsp)
13:	movl	$M_SH, %r8d
	call	.Lmp_use
1:	testl	$P_HOST, %r13d
	je	1f
	testl	$P_READ, %r13d
	je	13f
	testl	$P_NAME, %r13d
	je	11f
	andl	$~P_NAME, (%rsp)
	jmp	1f
11:	testl	$L_DASH, %r15d
	je	12f
	testl	$L_NOIN, %r15d
	je	14f
	andl	$~P_READ, (%rsp)
14:	testl	$L_OS, %r15d
	je	15f
	orl	$P_NAME, (%rsp)
15:	testl	$L_MADE, %r15d
	jns	1f
	jmp	13f
12:	andl	$~P_READ, (%rsp)
13:	movl	$M_SH, %r8d
	call	.Lmp_use
1:	testl	$P_CMD, %r13d
	je	1f
	testl	$L_DASH, %r15d
	jne	1f
	andl	$~P_CMD, (%rsp)
	testl	$P_ANY, %r13d
	jne	11f
	orl	$P_DONE, (%rsp)
11:	movl	$M_SH, %r8d
	call	.Lmp_use
1:	testl	$P_SQLA, %r13d
	je	1f
	andl	$~P_SQLA, (%rsp)
	orl	$P_DONE, (%rsp)
	testl	$P_LITE|P_LITE2, %r13d		/* sqlite3 -cmd reads what comes after it */
	jne	11f
	andl	$~P_READ, (%rsp)
11:
	movl	$M_SQL, %r8d
	call	.Lmp_use
1:	testl	$P_ANY, %r13d
	je	1f
	testl	$L_C|L_E, %r15d
	je	1f
	orl	$P_CMD, (%rsp)
1:	testl	$P_SH|P_IN|P_AWK|P_SSH|P_LITE|P_LITE2|P_SQL|P_WRAP, %r13d
	je	.Lmp_head
	testl	$L_DASH, %r15d
	jne	.Lmp_option
	testl	$P_NAME, %r13d			/* it belongs to the option before it. sudo -n is not nice -n */
	je	1f
	andl	$~P_NAME, (%rsp)
	testl	$P_WRAP, %r13d
	je	.Lmp_head
	testl	$M_PROG, 8(%rsp)
	je	.Lmp_first
	movl	$M_PROG, %r8d
	call	.Lmp_use
	jmp	.Lmp_head
1:	movl	%r15d, %eax			/* a number that is worked out: when it is less than 0 the options go on */
	andl	$L_VAL|L_MADE, %eax
	cmpl	$L_VAL|L_MADE, %eax
	je	15f
	testl	$P_SH, %r13d
	je	1f
	testl	$L_SH, %r15d			/* execl("/bin/sh","sh",..), busybox sh */
	jne	1f
	andl	$~P_SH, (%rsp)
	testl	$M_SH, 8(%rsp)			/* what comes from outside may be a -c */
	jne	11f
	orl	$P_DONE, (%rsp)
	jmp	1f
11:	orl	$P_CMD, (%rsp)
1:	testl	$P_IN|P_SQL, %r13d
	je	1f
	testl	$P_IN, %r13d
	je	12f
	andl	$~P_IN, (%rsp)
	testl	$M_SH, 8(%rsp)
	jne	11f
	orl	$P_DONE, (%rsp)
	jmp	1f
11:	orl	$P_CMD, (%rsp)
	jmp	1f
12:	testl	$M_SQL, 8(%rsp)
	je	1f
	orl	$P_SQLA, (%rsp)
1:
15:	testl	$P_AWK, %r13d
	je	1f
	andl	$~P_AWK, (%rsp)
	orl	$P_DONE, (%rsp)
	movl	$M_SH, %r8d
	call	.Lmp_use
1:	testl	$P_SSH, %r13d
	je	1f
	movl	$M_SH, %r8d			/* the host: from outside it may be -oProxyCommand=.. */
	call	.Lmp_use
	andl	$~P_SSH, (%rsp)
	orl	$P_HOST, (%rsp)
1:	testl	$P_LITE2, %r13d
	je	1f
	testl	$P_SQLA, %r13d
	jne	11f
	andl	$~P_READ, (%rsp)
11:
	movl	$M_SQL, %r8d
	call	.Lmp_use
1:	testl	$P_LITE, %r13d
	je	1f
	andl	$~P_LITE, (%rsp)
	orl	$P_LITE2, (%rsp)
1:	testl	$P_WRAP, %r13d
	je	.Lmp_head
	testl	$L_VAL, %r15d			/* A=b, 5 */
	jne	.Lmp_head
	andl	$~P_WRAP, (%rsp)
	movl	$M_PROG, %r8d
	call	.Lmp_use
	jmp	.Lmp_first
.Lmp_option:
	testl	$L_MADE, %r15d			/* str_concat("-c",x): with what goes after its letter, or another option, nobody knows which */
	jns	1f
	testl	$P_SH|P_IN, %r13d
	je	11f
	movl	$M_SH, %r8d
	call	.Lmp_use
	orl	$P_CMD, (%rsp)
11:	testl	$P_SQL|P_LITE|P_LITE2, %r13d
	je	1f
	testl	$L_E|L_E2, %r15d
	je	1f
	movl	$M_SQL, %r8d
	call	.Lmp_use
1:	testl	$P_SH, %r13d
	je	1f
	testl	$L_O, %r15d
	je	11f
	orl	$P_NAME, (%rsp)
11:	testl	$L_C, %r15d
	je	1f
	andl	$~(P_SH|P_NAME), (%rsp)
	orl	$P_CMD, (%rsp)
1:	testl	$P_IN, %r13d
	je	1f
	testl	$L_E|L_E2|L_C|L_LETE, %r15d
	je	1f
	andl	$~P_IN, (%rsp)
	orl	$P_CMD, (%rsp)
1:	testl	$P_AWK, %r13d
	je	1f
	testl	$L_F, %r15d
	je	11f
	andl	$~P_AWK, (%rsp)
	orl	$P_DONE, (%rsp)
11:	testl	$L_OA, %r15d
	je	1f
	orl	$P_NAME, (%rsp)
1:	testl	$P_SQL, %r13d
	je	1f
	testl	$L_F, %r15d
	je	11f
	andl	$~(P_SQL|P_READ), (%rsp)
	orl	$P_DONE, (%rsp)
11:	testl	$L_E|L_E2, %r15d
	je	1f
	orl	$P_SQLA, (%rsp)
1:	testl	$P_LITE|P_LITE2, %r13d
	je	1f
	testl	$L_E|L_E2, %r15d
	je	1f
	orl	$P_SQLA, (%rsp)
1:	testl	$P_SSH, %r13d
	je	1f
	testl	$L_NOIN, %r15d
	je	11f
	andl	$~P_READ, (%rsp)
11:	testl	$L_OS, %r15d
	je	1f
	orl	$P_NAME, (%rsp)
1:	testl	$P_WRAP, %r13d
	je	.Lmp_head
	testl	$L_OW, %r15d
	je	.Lmp_head
	orl	$P_NAME, (%rsp)
.Lmp_head:					/* is it a program? A shell is one in any place of the list */
	testl	$P_DONE, %r13d
	jne	.Lmp_end
	testl	$L_SH, %r15d
	je	1f
	orl	$P_SH, (%rsp)
1:	testl	$L_WIN, %r15d
	je	1f
	orl	$P_WIN|P_READ, (%rsp)
1:	testl	$L_EXEC, %r15d
	je	1f
	orl	$P_WRAP, (%rsp)
1:	cmpl	$0, 12(%rsp)			/* the others at its beginning */
	je	.Lmp_end
.Lmp_first:
	.irp	x, SH, WIN, IN, AWK, WRAP, SSH, LITE, SQL
	testl	$L_\x, %r15d
	je	1f
	orl	$P_\x, (%rsp)
1:
	.endr
	testl	$L_SSH|L_WIN|L_LITE|L_SQL, %r15d
	je	1f
	orl	$P_READ, (%rsp)
1:	testl	$L_IN|L_AWK|L_WRAP|L_SSH|L_LITE|L_SQL|L_SH|L_WIN, %r15d
	jne	.Lmp_end
	cmpl	$0, 12(%rsp)			/* of a list whose program is not known only M_AFTER is kept */
	jne	.Lmp_end
	testl	$M_ALL|M_MADE, 8(%rsp)
	je	.Lmp_end
	orl	$P_ANY, (%rsp)
.Lmp_end:
	movl	(%rsp), %esi
	movl	%ebp, %eax
	movl	%esi, %ecx
	orl	%r14d, %ecx
	je	1f
	movl	$NEXT, %edi
	movl	%r14d, %edx
	call	mk_mk
	movl	%eax, %edx
	movl	%ebp, %esi
	movl	$REST, %edi
	call	mk_mk
1:	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$1, %edi
	call	mk_mk
	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
.Lmp_use:					/* r12 starts as r8 says */
	subq	$8, %rsp
	movl	%r14d, %edi
	movl	%r12d, %esi
	call	mk_use1
	movl	%eax, %r14d
	addq	$8, %rsp
	ret

/* the list edi starts a program, and its input is esi (0 nobody says it): rdx the name of who does it. Keeps nothing */
	.type	mk_starts, @function
mk_starts:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	movl	%edi, %ebx
	movl	%esi, %r12d
	movq	%rdx, %r13
	call	mk_known
	movl	%eax, %r14d
	movl	%edx, %r15d
	testl	%ebx, %ebx
	jle	11f
	ROW	%ebx
	cmpb	$1, (%rax)
	je	12f
11:	movl	$1, %r15d			/* no list that is known: not one with one thing */
12:	testl	%ecx, %ecx
	je	1f
	ROW	%ecx
	pushq	8(%rax)
	pushq	8(%rax)
	movl	4(%rax), %edi
	movl	$M_SH, %esi
	movq	%r13, %rdx
	call	mk_hurt
	popq	%rcx
	popq	%rcx
	testl	%ecx, %ecx
	je	1f
	ROW	%ecx
	pushq	8(%rax)
	pushq	8(%rax)
	movl	4(%rax), %edi
	movl	$M_PROG, %esi
	movq	%r13, %rdx
	call	mk_hurt
	popq	%rdi
	popq	%rdi
	movl	$M_SQL, %esi
	movq	%r13, %rdx
	call	mk_hurt
1:	movl	%ebx, %edi
	call	mk_first
	movl	%eax, %ebx
	movl	%eax, %edi
	movl	$M_PROG, %esi
	movq	%r13, %rdx
	call	mk_hurt
	movl	%ebx, %esi			/* a program that is not known, and something from outside after its -c */
	call	mk_says
	testl	$M_ALL|M_MADE, %edx
	je	2f
	testl	%r15d, %r15d
	jns	2f
	testl	$M_AFTER, %r15d
	je	2f
	movl	%r15d, %edi
	movl	$M_SH, %esi
	movq	%r13, %rdx
	call	mk_hurt
2:	testl	$M_ALL|M_MADE, %edx		/* nobody knows which program, alone: $SHELL reads it */
	je	22f
	testl	%r15d, %r15d
	jne	22f
	movl	%r12d, %edi
	movl	$M_SH, %esi
	movq	%r13, %rdx
	call	mk_hurt
22:	movl	%r12d, %edi			/* what reads its input as a program */
	movl	$M_SH, %esi
	testl	$P_SH|P_IN, %r14d
	jne	23f
	testl	$P_READ, %r14d
	je	4f
	testl	$P_WIN|P_SSH|P_HOST, %r14d
	je	3f
23:
	movq	%r13, %rdx
	call	mk_hurt
3:	testl	$P_READ, %r14d
	je	4f
	movl	%r12d, %edi
	movl	$M_SQL, %esi
	testl	$P_LITE|P_LITE2|P_SQL, %r14d
	je	4f
	movq	%r13, %rdx
	call	mk_hurt
4:	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* one of the things that are in the value edi > eax */
	.type	mk_elem, @function
mk_elem:
	movl	%edi, %eax
	movl	%edi, %edx
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	movzbl	(%rax), %ecx
	movl	8(%rax), %esi
	movl	4(%rax), %eax
	movl	%eax, %edi
	cmpl	$2, %ecx
	je	mk_j
	cmpl	$1, %ecx
	jne	1f
	movl	%eax, %ecx
	movl	%esi, %edi
	call	mk_others
	movl	%eax, %esi
	movl	%ecx, %edi
	jmp	mk_j
1:	cmpl	$3, %ecx
	je	4f
	movl	%edx, %edi
	jmp	mk_flat
4:	pushq	%rbx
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

/* what Ok, Some or one of an enum has, of the value edi > eax. mk_err: what its Err has */
mk_ok:	movl	$4, %ecx
	jmp	1f
mk_err:	movl	$8, %ecx
1:	testl	%edi, %edi
	jle	mk_elem
	ROW	%edi
	cmpb	$2, (%rax)
	jne	mk_elem
	movl	(%rax,%rcx), %eax
	ret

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
	shll	$ORGS, %eax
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

/* the text rdi, that is written > eax L_: what a C function, a program, an option of that name does. L_UNK it says nothing. Keeps rdi */
	.type	mk_lit, @function
mk_lit:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %r12
	movl	$L_UNK, %ebx
	movzbl	(%rdi), %eax
	cmpl	$'-', %eax
	je	.Lmi_option
	cmpl	$'+', %eax
	je	.Lmi_option
	leal	-'a'(%rax), %ecx
	cmpl	$25, %ecx
	jbe	1f
	cmpl	$'_', %eax
	jne	2f
1:	movl	$1, %esi
	call	mk_name
	testq	%rax, %rax
	je	2f
	movzbl	-2(%rax), %ecx
	xorl	%ebx, %ebx
	leaq	mk_cway(%rip), %rax
	movl	-4*'A'(%rax,%rcx,4), %ebx
2:	movzwl	(%r12), %eax			/* /c, /k: cmd by a name that is not known */
	orl	$0x2000, %eax
	cmpl	$'/'|'c'<<8, %eax
	je	21f
	cmpl	$'/'|'k'<<8, %eax
	jne	22f
21:	cmpb	$0, 2(%r12)
	jne	22f
	orl	$L_E, %ebx
	cmpl	$'/'|'k'<<8, %eax		/* it reads its input after that */
	je	22f
	orl	$L_C, %ebx
22:	movq	%r12, %rsi			/* after the last / or \\ */
	movq	%r12, %rdx
	xorl	%r8d, %r8d
3:	movzbl	(%rdx), %ecx
	incq	%rdx
	cmpl	$'/', %ecx
	je	31f
	cmpl	$'\\', %ecx
	jne	32f
31:	movq	%rdx, %rsi
32:	cmpl	$'=', %ecx
	jne	33f
	orl	$L_VAL, %ebx
33:	testl	%ecx, %ecx
	jne	3b
	movzbl	(%r12), %eax
	subl	$'0', %eax
	cmpl	$9, %eax
	ja	4f
	orl	$L_VAL, %ebx
4:	movzbl	(%rsi), %ecx
	orl	$32, %ecx
	leaq	mk_progs(%rip), %r8
	jmp	5f
41:	cmpb	%cl, 4(%r8)			/* nearly always the first letter tells */
	je	6f
42:	addq	$16, %r8
5:	cmpl	$0, (%r8)
	jne	41b
	/* PATH, PATH=.., LD_PRELOAD */
	movzbl	(%r12), %ecx
	subl	$'A', %ecx
	cmpl	$25, %ecx
	ja	.Lmi_out
.Lmi_keys:
	leaq	mk_keys(%rip), %r8
51:	cmpb	$0, (%r8)
	je	.Lmi_out
	xorl	%ecx, %ecx
52:	movzbl	(%r8,%rcx), %eax
	movzbl	(%r12,%rcx), %edx
	testl	%eax, %eax
	je	54f
	incq	%rcx
	cmpl	%eax, %edx
	je	52b
53:	incq	%r8
	cmpb	$0, -1(%r8)
	jne	53b
	jmp	51b
54:	testl	%edx, %edx
	je	55f
	cmpl	$'=', %edx
	jne	53b
55:	orl	$L_KEY, %ebx
.Lmi_out:
	movl	%ebx, %eax
	movq	%r12, %rdi
	popq	%r12
	popq	%rbx
	ret
6:	movl	$1, %eax			/* it, in small letters or in big ones, or with .exe or with a number: python3.12 */
61:	movzbl	(%rsi,%rax), %edx
	movzbl	4(%r8,%rax), %r9d
	testl	%r9d, %r9d
	je	62f
	cmpl	$11, %eax
	ja	62f
	orl	$32, %edx
	cmpl	%r9d, %edx
	jne	42b
	incl	%eax
	jmp	61b
62:	leal	-'0'(%rdx), %r9d
	cmpl	$9, %r9d
	jbe	63f
	cmpl	$'.', %edx
	jne	65f
	movl	1(%rsi,%rax), %r9d
	testb	%r9b, %r9b
	je	42b
	movzbl	%r9b, %r10d
	subl	$'0', %r10d
	cmpl	$9, %r10d
	jbe	63f
	movzbl	%r9b, %r9d			/* .exe */
	orl	$32, %r9d
	cmpl	$'e', %r9d
	jne	42b
	movzbl	2(%rsi,%rax), %r9d
	orl	$32, %r9d
	cmpl	$'x', %r9d
	jne	42b
	movzbl	3(%rsi,%rax), %r9d
	orl	$32, %r9d
	cmpl	$'e', %r9d
	jne	42b
	movzbl	4(%rsi,%rax), %edx
	jmp	65f
63:	incl	%eax
	movzbl	(%rsi,%rax), %edx
	jmp	62b
65:	testl	%edx, %edx
	jne	42b
	orl	(%r8), %ebx
	jmp	.Lmi_out
.Lmi_option:					/* one dash and up to eight letters, with a c among them: a shell takes them one by one */
	orl	$L_DASH, %ebx
	movl	$1, %ecx
	cmpw	$'-', (%rdi)
	je	11f
	cmpw	$'-', 1(%rdi)
	jne	1f
11:	orl	$L_BARE, %ebx
1:	movzbl	(%rdi,%rcx), %edx
	testl	%edx, %edx
	je	3f
	cmpl	$'e', %edx
	jne	12f
	orl	$L_LETE, %ebx
12:	cmpl	$'c', %edx
	jne	2f
	orl	$L_C, %ebx
2:	orl	$32, %edx
	subl	$'a', %edx
	cmpl	$25, %edx
	ja	21f
	incl	%ecx
	cmpl	$9, %ecx
	jbe	1b
21:	andl	$~(L_C|L_LETE), %ebx
	jmp	5f
3:	pushq	%rcx				/* -fN; not -in, where n is the name of a file */
	movl	$1, %ecx
34:	movzbl	(%rdi,%rcx), %edx
	testl	%edx, %edx
	je	35f
	leaq	mk_ossh(%rip), %rax
	call	4f
	je	35f
	incl	%ecx
	cmpl	$'N', %edx
	je	36f
	cmpl	$'n', %edx
	je	36f
	cmpl	$'f', %edx
	jne	34b
36:	orl	$L_NOIN, %ebx
35:	popq	%rcx
	movzbl	-1(%rdi,%rcx), %edx
	orl	$32, %edx
	cmpl	$'o', %edx			/* -o pipefail */
	jne	31f
	orl	$L_O, %ebx
31:	cmpl	$2, %ecx			/* -p 22 */
	jne	5f
	movzbl	1(%rdi), %edx
	leaq	mk_ossh(%rip), %rax
	call	4f
	jne	32f
	orl	$L_OS, %ebx
32:	leaq	mk_oawk(%rip), %rax
	call	4f
	jne	33f
	orl	$L_OA, %ebx
33:	leaq	mk_owrap(%rip), %rax
	call	4f
	jne	5f
	orl	$L_OW, %ebx
	jmp	5f
4:	cmpb	$0, (%rax)			/* is the letter dl one of those at rax? > ZF */
	je	41f
	cmpb	%dl, (%rax)
	je	42f
	incq	%rax
	jmp	4b
41:	incq	%rax
	testq	%rax, %rax
42:	ret
5:	leaq	mk_opts(%rip), %r8		/* whole ones */
6:	cmpl	$0, (%r8)
	je	.Lmi_keys
	xorl	%ecx, %ecx
62:	movzbl	4(%r8,%rcx), %eax
	movzbl	(%r12,%rcx), %edx
	incl	%ecx
	testl	%eax, %eax
	je	63f
	cmpl	%eax, %edx
	je	62b
61:	addq	$16, %r8
	jmp	6b
63:	testl	%edx, %edx
	je	64f
	cmpl	$'=', %edx			/* --eval=, and more comes */
	jne	61b
	cmpb	$0, (%r12,%rcx)
	jne	61b
64:	orl	(%r8), %ebx
	jmp	61b

/* its value > eax */
	.type	mk_text, @function
mk_text:
	subq	$8, %rsp
	call	mk_lit
	addq	$8, %rsp
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$EMPTY, %eax
	cmpb	$0, (%rdi)
	cmove	%eax, %edx
	je	3f
	movq	%rdi, %rcx			/* how does it end? */
2:	incq	%rcx
	cmpb	$0, (%rcx)
	jne	2b
	movl	$WRITTEN, %eax
	cmpb	$'-', -1(%rcx)
	cmove	%eax, %edx
3:	testl	%edx, %edx
	jne	4f
	cmpl	$L_UNK, %esi
	je	1f
4:	movl	$LIT, %edi
	jmp	mk_mk
1:	ret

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
	je	2f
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
	call	mk_text
	movl	%eax, %esi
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
	js	.Lmr_out
	call	mk_seen
	movl	%eax, %esi
	jmp	1b
	jmp	.Lmr_out			/* None, a variant with nothing */
.Lmr_two:
	movl	$O_ADD, %edi
	cmpl	$4, (%rbx)
	je	2f
	movl	$O_CMP, %edi
	movl	$1, mk_looks(%rip)
2:	movl	$2, %esi
	movl	$24, %edx
	call	mk_node
	movq	%rax, %r12
	leaq	48(%rbx), %rsi
	movl	$2, %edx
	leaq	8(%r12), %rdi
	call	mk_these
	movl	$0, 24(%r12)
	cmpl	$O_CMP, (%r12)			/* p<2 */
	jne	.Lmr_out
	cmpb	$'<', 64(%rbx)
	jne	.Lmr_out
	movq	56(%rbx), %rax
	cmpl	$0, (%rax)
	jne	.Lmr_out
	movq	8(%rax), %rcx
	cmpq	$9, %rcx
	ja	.Lmr_out
	movq	8(%r12), %rax
	testq	%rax, %rax
	je	.Lmr_out
	cmpl	$O_VAR, (%rax)
	jne	.Lmr_out
	movl	4(%rax), %eax
	movq	mk_reads(%rip), %rdx
	testq	%rdx, %rdx
	je	.Lmr_out
	cmpl	F_NP(%rdx), %eax
	jge	.Lmr_out
	incl	%eax
	cmpl	$0, F_LESS(%rdx)
	jne	21f
	movl	%eax, F_LESS(%rdx)
	movl	%ecx, F_LESS+4(%rdx)
21:	cmpl	F_LESS(%rdx), %eax
	jne	.Lmr_out
	cmpl	F_LESS+4(%rdx), %ecx
	jne	.Lmr_out
	movl	%eax, 24(%r12)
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
	movl	$16, %edx
	call	mk_node
	movq	%rax, %r12
	movq	48(%rbx), %rdi
	call	mk_read
	movq	%rax, 8(%r12)
	movq	56(%rbx), %rdi			/* or_else(x,other), 0 of x? */
	call	mk_read
	movq	%rax, 16(%r12)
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
	cmpl	$O_CALL, (%r12)			/* which numbers are written there: F_LESS */
	jne	.Lmr_out
	movq	32(%rbx), %rsi
	movslq	40(%rbx), %rcx
1:	decq	%rcx
	js	.Lmr_out
	movq	(%rsi,%rcx,8), %rax
	testq	%rax, %rax
	je	1b
	cmpl	$0, (%rax)
	jne	1b
	movq	8(%rax), %rax
	cmpq	$9, %rax
	ja	1b
	shlq	$4, %rax
	leaq	mk_nums(%rip), %rdx
	addq	%rdx, %rax
	movq	%rax, 24(%r12,%rcx,8)
	jmp	1b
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
	call	mk_seen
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
	je	.Lmr_args
6:	cmpl	$0, mk_looks(%rip)
	jne	61f
	movq	%r13, %rdi
	leaq	mk_idle(%rip), %rsi
	call	rk_in
	testl	%eax, %eax
	jne	61f
	movl	$1, mk_looks(%rip)
61:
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
	movl	$WRITTEN, %esi
	movl	$8, %edx
	call	mk_node
	movq	8(%r13), %rcx
	movq	%rcx, 8(%rax)
	movq	%rax, 32(%r12)
	jmp	.Lmr_out
5:	movl	$'s', 8(%r12)			/* one of the language that is not here: what it gives is from anywhere */
	movq	%r13, %rdi
	call	mk_vari
	testl	%eax, %eax
	jne	41f
	movl	$1, mk_looks(%rip)
41:	movl	$O_LANG, (%r12)
	testl	%eax, %eax
	je	.Lmr_args
	movl	$O_VARI, (%r12)
	movq	%r13, %rdi
	call	mk_iserr
	movl	%eax, 8(%r12)
	movq	$0, 16(%r12)
	cmpl	$0, mk_ev(%rip)
	je	.Lmr_args
	movq	%r13, %rdi
	call	mk_point
	leaq	1(%rax), %rdi
	testq	%rax, %rax
	cmove	%r13, %rdi
	call	mk_carries
	movq	%rax, 16(%r12)
	jmp	.Lmr_args
.Lmr_out:
	cmpl	$0, mk_as(%rip)
	je	2f
	xorl	%r13d, %r13d
1:	cmpq	rk_asx+8(%rip), %r13
	jae	2f
	movq	rk_asx(%rip), %rax
	cmpq	(%rax,%r13), %rbx
	jne	3f
	movq	rk_asc(%rip), %rax
	movq	(%rax,%r13), %r14
	movq	%r14, %rdi
	call	mk_sum
	testl	%eax, %eax
	je	3f
	movl	$O_AS, %edi
	movl	$1, %esi
	movl	$16, %edx
	call	mk_node
	movq	%r12, 8(%rax)
	movq	%r14, 16(%rax)
	movq	%rax, %r12
3:	addq	$16, %r13
	jmp	1b
2:	movq	%r12, %rax
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
	.section .rodata
	.balign	8
mk_plain: .long	O_ONE, WRITTEN			/* 1, true */
	.balign	16
mk_nums:					/* 0 to 9 as arguments */
	.irp	n, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9
	.long	O_ONE, WRITTEN, \n, 0
	.endr
	.text

/* is the name rdi Err? > eax */
mk_iserr:
	xorl	%eax, %eax
	cmpl	$'E'|'r'<<8|'r'<<16, (%rdi)
	sete	%al
	ret

/* the pattern rdi > rax: 0 of what kind it is (2 a name  14 a record  15 a variant  16 Err)  4 how many, or the variable, -1 none  8.. */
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
2:	movq	16(%rbx), %rdi
	call	mk_iserr
	addl	%eax, (%r12)
21:	cmpl	40(%rbx), %r13d
	jge	9f
	movq	24(%rbx), %rax
	movq	(%rax,%r13,8), %rdi
	call	mk_patt
	movq	%rax, 8(%r12,%r13,8)
	incq	%r13
	jmp	21b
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
	.globl	mk_use, mk_nouse, mk_nofor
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
	cmpl	$M_URL, %ebx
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

/* what is to be done with a value whose type is rdi > eax: 0 nothing  1 it has no text  2 it is Tn or Inf  3 a V, for edx  4 it is one thing
 * 5 an Option or a Result that has Tn, Inf, V or no text in it; edx the use of a V in it, 0 none */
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
	cmpl	$'M', %esi			/* M[S,V[S,path]] */
	je	mk_mtype
	cmpl	$'L', %esi			/* L[V[S,path]], L[Tn[S]] */
	jne	mk_types
	xorl	%edx, %edx
	movq	16(%rdi), %rdi
	call	mk_type
	cmpl	$1, %eax
	je	5f
	cmpl	$4, %eax
	jne	9f
5:	xorl	%eax, %eax
9:	ret
/* the same of a type rdi with others in it: Option[V[S,path]], Result[V[S,path],Tn[S]] */
mk_types:
	xorl	%edx, %edx
	cmpl	$'O'|'p'<<8, %esi
	je	1f
	cmpl	$'R'|'e'<<8, %esi
	jne	7f
1:	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	call	mk_opens
	movl	$0, %eax
	jne	8f
	movq	16(%rbx), %rbx
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
2:	testq	%rbx, %rbx
	je	3f
	movq	%rbx, %rdi
	call	mk_type
	testl	%r13d, %r13d
	cmove	%edx, %r13d
	leal	-1(%rax), %ecx			/* 1, 2, 3, 5, 6 or 7 */
	cmpl	$6, %ecx
	ja	21f
	cmpl	$4, %eax
	je	21f
	movl	$5, %r12d
21:	movq	24(%rbx), %rbx
	jmp	2b
3:	movl	%r12d, %eax
	movl	%r13d, %edx
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
7:	cmpq	$0, mk_recs(%rip)
	jne	mk_rtype
	ret

/* M[K,X]: 6 when one of them has a mark; edx the use of a V in it */
mk_mtype:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	16(%rdi), %rbx
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	xorl	%edx, %edx
1:	testq	%rbx, %rbx
	je	3f
	movq	%rbx, %rdi
	call	mk_type
	testl	%r13d, %r13d
	cmove	%edx, %r13d
	leal	-2(%rax), %ecx			/* 2, 3, 5, 6 or 7 */
	cmpl	$5, %ecx
	ja	2f
	cmpl	$4, %eax
	je	2f
	movl	$6, %r12d
2:	movq	24(%rbx), %rbx
	jmp	1b
3:	movl	%r12d, %eax
	movl	%r13d, %edx
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the record that the type rdi names > eax its number, -1 none */
mk_which:
	subq	$8, %rsp
	movq	(%rdi), %rdi
	movq	mk_mod(%rip), %rsi
	call	rk_of
	movl	%eax, %edi
	call	rk_isrec
	jne	1f
	movl	4(%rax), %eax
	addq	$8, %rsp
	ret
1:	movl	$-1, %eax
	addq	$8, %rsp
	ret
/* a record with a mark in one of its fields: 7, and edx 0 */
mk_rtype:
	subq	$8, %rsp
	call	mk_which
	addq	$8, %rsp
	xorl	%edx, %edx
	testl	%eax, %eax
	js	1f
	movq	mk_recs(%rip), %rcx
	movl	(%rcx,%rax,8), %ecx
	xorl	%eax, %eax
	testl	%ecx, %ecx
	je	2f
	movl	$7, %eax
2:	ret
1:	xorl	%eax, %eax
	ret
/* the type of the field esi of the record edi > rax. rcx rdx are lost */
mk_ftype:
	movslq	%edi, %rax
	movslq	%esi, %rcx
	shlq	$4, %rax
	addq	rk_rec(%rip), %rax
	movq	8(%rax), %rdx
	movq	%rdx, mk_mod(%rip)
	shlq	$4, %rcx
	addq	(%rax), %rcx
	addq	rk_d(%rip), %rcx
	movq	(%rcx), %rax
	ret
/* how many fields the record edi has > eax. rcx is lost */
mk_fcount:
	movslq	%edi, %rcx
	shlq	$5, %rcx
	addq	recs(%rip), %rcx
	movl	24(%rcx), %eax
	ret
/* the name of the record edi > rax */
mk_rname:
	movslq	%edi, %rax
	shlq	$5, %rax
	addq	recs(%rip), %rax
	movq	(%rax), %rax
	ret

/* all the marks in the type rdi > eax 1 there is one, 2 a Tn or an Inf; edx the uses of its V */
mk_sum:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	xorl	%r12d, %r12d
	xorl	%r13d, %r13d
	movq	%rdi, %rbx
	testq	%rbx, %rbx
	je	8f
	movq	(%rbx), %rcx
	testq	%rcx, %rcx
	je	8f
	call	mk_type
	cmpl	$2, %eax
	je	2f
	cmpl	$3, %eax
	je	3f
	cmpl	$5, %eax
	jb	8f
	movq	(%rbx), %rcx
	cmpw	$'L', (%rcx)
	je	4f
	cmpl	$7, %eax
	je	7f
4:
	movq	16(%rbx), %rbx
1:	testq	%rbx, %rbx
	je	8f
	movq	%rbx, %rdi
	call	mk_sum
	orl	%eax, %r12d
	orl	%edx, %r13d
	movq	24(%rbx), %rbx
	jmp	1b
2:	movl	$3, %r12d
	jmp	8f
3:	movl	$1, %r12d
	movl	%edx, %r13d
	jmp	8f
7:	movq	%rbx, %rdi
	call	mk_which
	movq	mk_recs(%rip), %rcx
	movl	(%rcx,%rax,8), %r12d
	movl	4(%rcx,%rax,8), %r13d
8:	movl	%r12d, %eax
	movl	%r13d, %edx
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* which records and enums have marks in them: mk_recs and mk_ev */
	.type	mk_learn, @function
mk_learn:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	xorl	%ebx, %ebx
1:	cmpq	rk_pay+8(%rip), %rbx
	jae	2f
	movq	rk_pay(%rip), %rax
	movq	(%rax,%rbx), %r12
	cmpl	$0, 8(%rax,%rbx)
	jle	12f
11:	testq	%r12, %r12
	je	12f
	movq	%r12, %rdi
	call	mk_sum
	testl	%eax, %eax
	je	13f
	movl	$1, mk_ev(%rip)
13:	movq	24(%r12), %r12
	jmp	11b
12:	addq	$16, %rbx
	jmp	1b
2:	movslq	nrecs(%rip), %rax
	shlq	$4, %rax
	testq	%rax, %rax
	je	9f
	cmpq	%rax, rk_rec+8(%rip)
	jne	9f
	leaq	(,%rax), %rdi
	shrq	$1, %rdi
	call	mk_new
	movq	%rax, mk_recs(%rip)
	xorl	%r14d, %r14d			/* one has marks */
3:	xorl	%ebp, %ebp			/* something changed */
	xorl	%ebx, %ebx
4:	cmpl	nrecs(%rip), %ebx
	jge	7f
	movl	%ebx, %edi
	call	mk_fcount
	movl	%eax, %r13d
5:	decl	%r13d
	js	6f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	mk_ftype
	movq	%rax, %rdi
	call	mk_sum
	testl	%eax, %eax
	je	5b
	movl	$1, %r14d
	movq	mk_recs(%rip), %rcx
	orl	(%rcx,%rbx,8), %eax
	orl	4(%rcx,%rbx,8), %edx
	cmpl	(%rcx,%rbx,8), %eax
	jne	51f
	cmpl	4(%rcx,%rbx,8), %edx
	je	5b
51:	movl	%eax, (%rcx,%rbx,8)
	movl	%edx, 4(%rcx,%rbx,8)
	movl	$1, %ebp
	jmp	5b
6:	incl	%ebx
	jmp	4b
7:	testl	%ebp, %ebp
	jne	3b
	testl	%r14d, %r14d
	jne	9f
	movq	$0, mk_recs(%rip)
9:	xorl	%ebx, %ebx
91:	cmpq	rk_asc+8(%rip), %rbx
	jae	92f
	movq	rk_asc(%rip), %rax
	movq	8(%rax,%rbx), %rcx
	movq	%rcx, mk_mod(%rip)
	movq	(%rax,%rbx), %rdi
	call	mk_sum
	addq	$16, %rbx
	testl	%eax, %eax
	je	91b
	movl	$1, mk_as(%rip)
92:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* the types of what the case rdi of an enum carries, when one has a mark > rax, 0 none */
mk_carries:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
1:	cmpl	nenums(%rip), %ebp
	jge	8f
	leaq	(%rbp,%rbp,2), %rax
	shlq	$3, %rax
	addq	enums(%rip), %rax
	movslq	16(%rax), %r13
	testq	%r13, %r13
	je	5f
	movq	8(%rax), %r12
	incq	%r14
2:	movq	(%r12), %rdi
	movq	%rbx, %rsi
	call	qcmp
	testl	%eax, %eax
	je	3f
	addq	$8, %r12
	incq	%r14
	decq	%r13
	jne	2b
5:	incq	%rbp
	jmp	1b
3:	shlq	$4, %r14
	cmpq	rk_pay+8(%rip), %r14
	jae	8f
	addq	rk_pay(%rip), %r14
	cmpl	$0, 8(%r14)
	jle	8f
	movq	(%r14), %r12
	movq	%r12, %r13
4:	testq	%r12, %r12
	je	8f
	movq	%r12, %rdi
	call	mk_sum
	testl	%eax, %eax
	movl	$0, %eax
	movq	%r13, %rax
	jne	9f
	movq	24(%r12), %r12
	jmp	4b
8:	xorl	%eax, %eax
9:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* does the type rdi say Inf, or L[Inf]? > mk_how */
mk_says_inf:
	xorl	%eax, %eax
	movl	%eax, mk_how(%rip)
1:	testq	%rdi, %rdi
	je	9f
	movq	(%rdi), %rcx
	testq	%rcx, %rcx
	je	9f
	cmpw	$'L', (%rcx)
	jne	2f
	movq	16(%rdi), %rdi
	jmp	1b
2:	cmpw	$'I'|'n'<<8, (%rcx)
	jne	9f
	cmpw	$'f', 2(%rcx)
	jne	9f
	movl	$3, mk_how(%rip)
9:	ret

/* the function eax is called, or given, by the one that is read. Keeps eax edi */
mk_seen:
	cmpl	$0, mk_looks(%rip)
	jne	9f
	pushq	%rax
	pushq	%rdi
	subq	$8, %rsp
	leaq	mk_sv(%rip), %rdi
	movl	$4, %esi
	call	mk_more
	addq	mk_sv(%rip), %rax
	movq	16(%rsp), %rcx
	movl	%ecx, (%rax)
	addq	$8, %rsp
	popq	%rdi
	popq	%rax
9:	ret
/* is the type rdi an Option or a Result? > ZF */
mk_opens:
	pushq	%rdi
	movq	(%rdi), %rdi
	leaq	mk_optn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
	je	1f
	movq	(%rsp), %rdi
	movq	(%rdi), %rdi
	leaq	mk_resn(%rip), %rsi
	call	qcmp
	testl	%eax, %eax
1:	popq	%rdi
	ret

/* the two parts of the value edi, of an Option or a Result whose type is rsi > eax what is in it, edx what its Err has; rdi rsi the types of both, 0 none. What nobody
 * knows may be any of them */
mk_parts:
	movl	%edi, %eax
	movl	%edi, %edx
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$2, (%rax)
	movl	8(%rax), %edx
	movl	4(%rax), %eax
	je	1f
	pushq	%rsi
	call	mk_flat
	movl	%eax, %edx
	popq	%rsi
1:	movq	16(%rsi), %rdi
	xorl	%esi, %esi
	testq	%rdi, %rdi
	je	2f
	movq	24(%rdi), %rsi
2:	ret

/* the value edi has the type rsi that a head says, of who is called rdx: V is good for its use, Tn and Inf come from outside > eax */
	.type	mk_head, @function
mk_head:
	movl	%edi, %eax
	testl	%edi, %edi
	je	9f
	testq	%rsi, %rsi
	je	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %rbp
	movq	%rsi, %rdi
	call	mk_type
	cmpl	$1, %eax
	jb	7f
	je	1f
	cmpl	$3, %eax
	jb	2f
	je	3f
	cmpl	$5, %eax
	jb	6f
	movq	(%r12), %rcx
	cmpw	$'L', (%rcx)
	je	.Lmh_list
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	.Lmh_map
	cmpl	$7, %eax
	je	.Lmh_rec
6:
	movl	%ebx, %edi
	call	mk_flat
	jmp	8f
.Lmh_same:
7:	movl	%ebx, %eax
	jmp	8f
1:	movl	$CLEAN, %eax
	jmp	8f
2:	movq	%r12, %rdi
	call	mk_says_inf
	movq	%rbp, %rdi
	movl	%ebx, %esi
	call	mk_tn
	jmp	8f
3:	movq	(%r12), %rax			/* a list of V: each one is one */
	cmpb	$'L', (%rax)
	je	.Lmh_list
	movl	%edx, %r13d
	movl	%ebx, %edi
	call	mk_flat
	movl	%r13d, %ecx
	call	mk_good
	jmp	8f
5:	movq	(%r12), %rax
	cmpw	$'L', (%rax)
	je	.Lmh_list
	movl	%ebx, %edi
	movq	%r12, %rsi
	call	mk_parts
	movl	%edx, %r13d
	movq	%rsi, %r14
	movl	%eax, %ecx
	movq	%rdi, %rsi
	movl	%ecx, %edi
	movq	%rbp, %rdx
	call	mk_head
	movl	%eax, %ebx
	movl	%r13d, %edi
	movq	%r14, %rsi
	movq	%rbp, %rdx
	call	mk_head
	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$2, %edi
	call	mk_mk
.Lmh_out:
8:	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret
.Lmh_list:
	movq	16(%r12), %r12
	testl	%ebx, %ebx
	js	1f
	ROW	%ebx
	cmpb	$1, (%rax)
	je	2f
1:	movl	%ebx, %edi
	call	mk_flat
	movl	%eax, %edi
	movq	%r12, %rsi
	movq	%rbp, %rdx
	call	mk_head
	jmp	8b
2:	movl	8(%rax), %r13d
	movl	4(%rax), %edi
	movq	%r12, %rsi
	movq	%rbp, %rdx
	call	mk_item
	movl	%eax, %ebx
	movl	%r13d, %edi
	call	mk_others
	movl	%eax, %edi
	movq	%r12, %rsi
	movq	%rbp, %rdx
	call	mk_item
	movl	%eax, %edx
	testl	%r13d, %r13d
	jle	3f
	movl	%eax, %esi
	ROW	%r13d
	cmpb	$REST, (%rax)
	jne	3f
	movl	8(%rax), %edx			/* what is known of the list stays */
	movl	$REST, %edi
	call	mk_mk
	movl	%eax, %edx
3:	movl	%ebx, %esi
	movl	$1, %edi
	call	mk_mk
	jmp	8b
.Lmh_map:					/* names and values share their marks: first what marks them, then what lets them in */
	movl	%ebx, %edi
	call	mk_elem
	testl	%eax, %eax
	je	7b
	movl	%eax, %ebx
	movq	16(%r12), %r13
	movq	24(%r13), %r14
	movq	%r14, %rdi
	call	mk_sum
	testl	$2, %eax
	je	1f
	xchgq	%r13, %r14
1:	movl	%ebx, %edi
	movq	%r13, %rsi
	movq	%rbp, %rdx
	call	mk_item
	movl	%eax, %edi
	movq	%r14, %rsi
	movq	%rbp, %rdx
	call	mk_item
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$2, %edi
	call	mk_mk
	jmp	8b
.Lmh_rec:
	movq	%r12, %rdi
	call	mk_which
	movl	%eax, %r12d
	cmpl	$3, mk_rdeep(%rip)
	jb	1f
	movq	mk_recs(%rip), %rcx		/* too deep: all of it is one thing */
	testl	$2, (%rcx,%r12,8)
	je	.Lmh_same
	movq	%rbp, %rdi
	movl	%ebx, %esi
	call	mk_tn
	jmp	.Lmh_out
1:	pushq	mk_mod(%rip)
	pushq	%r15
	movq	%rsp, %r15
	incl	mk_rdeep(%rip)
	xorl	%r13d, %r13d			/* its fields, 0 it is one thing */
	testl	%ebx, %ebx
	js	2f
	ROW	%ebx
	cmpb	$3, (%rax)
	jne	2f
	cmpl	4(%rax), %r12d
	jne	2f
	movl	8(%rax), %r13d
	jmp	3f
2:	movl	%ebx, %edi
	call	mk_flat
	movl	%eax, %ebx
3:	movl	%r12d, %edi
	call	mk_fcount
	movslq	%eax, %r14
	leaq	31(,%r14,4), %rax
	andq	$-16, %rax
	subq	%rax, %rsp
	xorl	%ecx, %ecx
4:	cmpq	%r14, %rcx
	jge	6f
	movl	%ebx, %eax
	testl	%r13d, %r13d
	je	5f
	ROW	%r13d
	movl	8(%rax), %r13d
	movl	4(%rax), %eax
5:	movl	%eax, (%rsp,%rcx,4)
	incq	%rcx
	jmp	4b
6:	xorl	%r13d, %r13d
7:	decq	%r14
	js	8f
	movl	%r12d, %edi
	movl	%r14d, %esi
	call	mk_ftype
	movq	%rax, %rsi
	movl	(%rsp,%r14,4), %edi
	movq	%rbp, %rdx
	call	mk_item
	movl	%eax, %esi
	movl	%r13d, %edx
	movl	$4, %edi
	call	mk_mk
	movl	%eax, %r13d
	jmp	7b
8:	movl	%r12d, %esi
	movl	%r13d, %edx
	movl	$3, %edi
	call	mk_mk
	decl	mk_rdeep(%rip)
	movq	%r15, %rsp
	popq	%r15
	popq	mk_mod(%rip)
	jmp	.Lmh_out

/* the same of a part of something: a number, and what has no text, stay as they are. A V that is good already stays too */
mk_item:
	movl	%edi, %eax
	testl	%edi, %edi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %r13
	movq	%rsi, %rdi
	call	mk_type
	cmpl	$3, %eax
	je	1f
	cmpl	$2, %eax
	je	2f
	cmpl	$5, %eax
	jae	2f
	movl	%ebx, %eax
	jmp	8f
1:	movl	%ebx, %edi
	call	mk_flat
	testl	%edx, %eax
	jne	2f
	cmpl	$M_SQL, %edx
	jne	3f
	testl	$M_NEG, %eax
	jne	2f
3:	movl	%ebx, %eax
	jmp	8f
2:	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	mk_head
8:	popq	%r13
	popq	%r12
	popq	%rbx
9:	ret
/* the marks eax without those of the use ecx > eax */
mk_good:
	testl	$M_SQL, %ecx
	je	1f
	andl	$~M_NEG, %eax
1:	notl	%ecx
	andl	%ecx, %eax
	testl	$M_ALL|M_DIG, %eax
	jne	2f
	andl	$~ORG, %eax
2:	ret

/* the value edi goes to who asks for the type rsi, of the function called rdx: each V in it was looked at (E340, E341) */
	.type	mk_demand, @function
mk_demand:
	testq	%rsi, %rsi
	je	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %rbp
	movq	%rsi, %rdi
	call	mk_type
	movl	%ebx, %edi
	cmpl	$5, %eax
	jb	3f
	movq	(%r12), %rcx
	cmpw	$'L', (%rcx)
	je	4f
	cmpl	$5, %eax
	je	5f
	cmpl	$6, %eax
	je	6f
	cmpl	$7, %eax
	je	7f
3:
	cmpl	$3, %eax
	jne	8f
	movl	%edx, %esi
	movq	%rbp, %rdx
	call	mk_hurt
	jmp	8f
5:	movq	(%r12), %rax
	cmpw	$'L', (%rax)
	je	4f
	movq	%r12, %rsi
	call	mk_parts
	movl	%edx, %ebx
	movq	%rsi, %r12
	movq	%rdi, %rsi
	movl	%eax, %edi
	movq	%rbp, %rdx
	call	mk_demand
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%rbp, %rdx
	call	mk_demand
8:	popq	%r12
	popq	%rbp
	popq	%rbx
9:	ret
4:	call	mk_elem
	movl	%eax, %edi
	movq	16(%r12), %rsi
	movq	%rbp, %rdx
	call	mk_demand
	jmp	8b
6:	call	mk_elem
	movl	%eax, %ebx
	movq	16(%r12), %r12
61:	testq	%r12, %r12
	je	8b
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%rbp, %rdx
	call	mk_demand
	movq	24(%r12), %r12
	jmp	61b
7:	testl	%ebx, %ebx
	je	8b
	movq	%r12, %rdi
	call	mk_which
	movl	%eax, %r12d
	pushq	%r13
	pushq	%r14
	pushq	mk_mod(%rip)
	pushq	mk_mod(%rip)
	cmpl	$3, mk_rdeep(%rip)
	jb	71f
	movl	$1, %r13d
70:	movq	mk_recs(%rip), %rcx
	testl	%r13d, 4(%rcx,%r12,8)
	je	79f
	movl	%ebx, %edi
	movl	%r13d, %esi
	movq	%rbp, %rdx
	call	mk_hurt
79:	addl	%r13d, %r13d
	cmpl	$M_URL, %r13d
	jbe	70b
	jmp	78f
71:	incl	mk_rdeep(%rip)
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	testl	%ebx, %ebx
	js	72f
	ROW	%ebx
	cmpb	$3, (%rax)
	jne	72f
	cmpl	4(%rax), %r12d
	jne	72f
	movl	8(%rax), %r13d
	jmp	73f
72:	movl	%ebx, %edi
	call	mk_flat
	movl	%eax, %ebx
73:	movl	%r12d, %edi
	call	mk_fcount
	cmpl	%eax, %r14d
	jge	77f
	movl	%r12d, %edi
	movl	%r14d, %esi
	call	mk_ftype
	movq	%rax, %rsi
	movl	%ebx, %edi
	testl	%r13d, %r13d
	je	74f
	ROW	%r13d
	movl	4(%rax), %edi
	movl	8(%rax), %r13d
74:	movq	%rbp, %rdx
	call	mk_demand
	incl	%r14d
	jmp	73b
77:	decl	mk_rdeep(%rip)
78:	popq	mk_mod(%rip)
	popq	mk_mod(%rip)
	popq	%r14
	popq	%r13
	jmp	8b

/* what a value of the type rdi has when nobody says who gives it: a V[S,path] is good for that and for nothing else > eax */
	.type	mk_any, @function
mk_any:
	movl	$CLEAN, %eax
	testq	%rdi, %rdi
	je	9f
	pushq	%rbx
	pushq	%r12
	pushq	%r12
	movq	%rdi, %r12
	call	mk_type
	movl	%eax, %ecx
	movl	$CLEAN, %eax
	cmpl	$5, %ecx
	jb	3f
	movq	(%r12), %rsi
	cmpw	$'L', (%rsi)
	je	4f
	cmpl	$5, %ecx
	je	5f
	cmpl	$6, %ecx
	je	6f
	cmpl	$7, %ecx
	je	7f
3:
	cmpl	$3, %ecx
	jne	8f
	orl	$M_ALL, %eax
	xorl	%edx, %eax
	jmp	8f
5:	movq	(%r12), %rcx
	cmpw	$'L', (%rcx)
	je	4f
	movq	16(%r12), %r12
	movq	%r12, %rdi
	call	mk_any
	movl	%eax, %ebx
	movq	24(%r12), %rdi
	call	mk_any
	movl	%eax, %edx
	movl	%ebx, %esi
	movl	$2, %edi
	call	mk_mk
8:	popq	%r12
	popq	%r12
	popq	%rbx
9:	ret
4:	movq	16(%r12), %rdi
	call	mk_any
	movl	%eax, %edi
	call	mk_all
	jmp	8b
6:	movq	16(%r12), %r12
	movq	%r12, %rdi
	call	mk_any
	movl	%eax, %ebx
	movq	24(%r12), %rdi
	call	mk_any
	movl	%eax, %esi
	movl	%ebx, %edi
	call	mk_j
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$2, %edi
	call	mk_mk
	jmp	8b
7:	cmpl	$3, mk_rdeep(%rip)
	jae	8b
	incl	mk_rdeep(%rip)
	pushq	%r13
	pushq	mk_mod(%rip)
	movq	%r12, %rdi
	call	mk_which
	movl	%eax, %r12d
	movl	%eax, %edi
	call	mk_fcount
	movl	%eax, %r13d
	xorl	%ebx, %ebx
71:	decl	%r13d
	js	72f
	movl	%r12d, %edi
	movl	%r13d, %esi
	call	mk_ftype
	movq	%rax, %rdi
	call	mk_any
	movl	%eax, %esi
	movl	%ebx, %edx
	movl	$4, %edi
	call	mk_mk
	movl	%eax, %ebx
	jmp	71b
72:	movl	%r12d, %esi
	movl	%ebx, %edx
	movl	$3, %edi
	call	mk_mk
	popq	mk_mod(%rip)
	popq	%r13
	decl	mk_rdeep(%rip)
	jmp	8b

/* the value edi goes into a field, or into a case of an enum, whose type is rsi and that is called rdx > eax */
mk_put:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movl	%edi, %ebx
	movq	%rsi, %r12
	movq	%rdx, %r13
	call	mk_demand
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	mk_item
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
/* the module of the function edi is that of the types that are looked at. rax is lost */
mk_inmod:
	movslq	%edi, %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	(%rax), %rax
	movq	%rax, mk_mod(%rip)
	ret

/* the type of the parameter esi of the function number edi > rax. mk_gtype: of what it gives */
mk_ptype:
	movslq	%edi, %rdi
	movslq	%esi, %rsi
	shlq	$4, %rdi
	addq	rk_fn(%rip), %rdi
	shlq	$4, %rsi
	addq	(%rdi), %rsi
	addq	rk_d(%rip), %rsi
	movq	(%rsi), %rax
	ret
mk_gtype:
	movslq	%edi, %rdi
	shlq	$4, %rdi
	addq	rk_fn(%rip), %rdi
	movq	8(%rdi), %rax
	ret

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
	movq	%rax, mk_mod(%rip)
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
	movq	$0, mk_sv+8(%rip)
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
	movl	%eax, F_RT(%r12)
	movl	%edx, F_RU(%r12)
	movq	80(%rbx), %rdi
	movl	88(%rbx), %esi
	call	mk_ps
	pushq	mk_reads(%rip)
	pushq	mk_reads(%rip)
	movq	%r12, mk_reads(%rip)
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
	popq	mk_reads(%rip)
	popq	mk_reads(%rip)
	movl	mk_nv(%rip), %eax
	movl	%eax, F_NV(%r12)
	leaq	1(%rax), %rdi
	call	mk_new
	movq	%rax, F_CAP(%r12)
	movq	%rax, %rdi
	movq	mk_cb(%rip), %rsi
	movl	F_NV(%r12), %ecx
	rep movsb
	movl	mk_looks(%rip), %eax
	cmpq	$0, 48(%rbx)
	je	24f
	movl	$1, %eax
24:	movl	%eax, F_LOOKS(%r12)
	testl	%eax, %eax
	jne	9f
	cmpl	$0, F_RU(%r12)			/* who it calls may look: that is asked only when it is needed */
	jne	25f
	cmpl	$0, mk_asking(%rip)
	je	9f
25:	movq	mk_sv+8(%rip), %r14
	testq	%r14, %r14
	je	23f
	movl	$2, F_LOOKS(%r12)
	movq	%r14, %rdi
	call	mk_new
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	mk_sv(%rip), %rsi
	movq	%r14, %rcx
	rep	movsb
	incl	mk_asking(%rip)
26:	subq	$4, %r14
	js	27f
	movl	(%r13,%r14), %edi
	call	mk_fn
	cmpl	$1, F_LOOKS(%rax)
	jne	26b
	movl	$1, F_LOOKS(%r12)
	decl	mk_asking(%rip)
	jmp	9f
27:	decl	mk_asking(%rip)
	movl	$0, F_LOOKS(%r12)
23:	cmpl	$0, F_RU(%r12)
	je	9f
	cmpl	$3, F_RT(%r12)
	je	28f
	cmpl	$5, F_RT(%r12)
	je	28f
	cmpl	$6, F_RT(%r12)
	jne	9f
28:	cmpl	$0, F_NP(%r12)			/* all that it gets is good for that use already: it only puts it together */
	je	30f
	xorl	%r13d, %r13d
29:	cmpl	F_NP(%r12), %r13d
	jge	9f
	cmpl	$3, F_SIZE(%r12,%r13,8)
	jne	30f
	movl	F_SIZE+4(%r12,%r13,8), %eax
	cmpl	F_RU(%r12), %eax
	jne	30f
	incq	%r13
	jmp	29b
30:
	movq	rk_fnl(%rip), %rax		/* it says V, and it looks at nothing (E342) */
	shlq	$4, %rbp
	movl	(%rax,%rbp), %eax
	movl	%eax, chk_loc(%rip)
	movq	8(%rbx), %rsi
	movl	F_RU(%r12), %edi
	call	mk_word
	movq	%rax, %rdx
	leaq	mk_blind(%rip), %rdi
	movq	%rdx, %rcx
	movq	%rsi, %rdx
	movq	%rdi, %rsi
	leaq	mk_blind1(%rip), %rdi
	call	mk_blind1t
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

mk_blind1t:
	cmpl	$0, mist_on(%rip)
	jne	mist_try
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %rdx
mk_blind1:
	xorl	%eax, %eax
	call	al_die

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
	cmpl	$5, F_SIZE(%r13,%r15,8)
	jae	12f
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
12:	cmpq	$0, mk_me(%rip)
	je	11b
	pushq	%rdi
	pushq	%rdi
	movl	%ebx, %edi
	call	mk_inmod
	movl	%r15d, %esi
	call	mk_ptype
	popq	%rdi
	popq	%rdi
	movq	%rax, %rsi
	movslq	%ebx, %rdx
	leaq	(%rdx,%rdx,2), %rdx
	shlq	$5, %rdx
	addq	fns(%rip), %rdx
	movq	8(%rdx), %rdx
	call	mk_demand
	jmp	11b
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
	movl	F_SIZE(%r13,%r14,8), %ecx
	cmpl	$5, %ecx
	jae	42f
	cmpl	$2, %ecx
	jne	41f
42:	pushq	%rcx
	pushq	%rcx
	movslq	-A_SIZE-16+A_F(%rbp), %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	24(%rax), %rdi
	movq	%r14, %rax
	shlq	$4, %rax
	movq	(%rdi,%rax), %rdi
	popq	%rcx
	popq	%rcx
	cmpl	$5, %ecx
	jae	43f
	pushq	%rdi
	pushq	%rdi
	movl	-A_SIZE-16+A_F(%rbp), %edi
	movl	%r14d, %esi
	call	mk_ptype
	movq	%rax, %rdi
	call	mk_says_inf
	popq	%rdi
	popq	%rdi
	movl	%ebx, %esi
	call	mk_tn
	movl	%eax, %ebx
	jmp	41f
43:	pushq	%rdi
	pushq	%rdi
	movl	-A_SIZE-16+A_F(%rbp), %edi
	call	mk_inmod
	movl	%r14d, %esi
	call	mk_ptype
	popq	%rdx
	popq	%rdx
	movq	%rax, %rsi
	movl	%ebx, %edi
	call	mk_head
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
	movl	%eax, %ebx
	movl	-A_SIZE-16+A_F(%rbp), %edi
	call	mk_inmod
	call	mk_gtype
	movq	%rax, %rsi
	movslq	-A_SIZE-16+A_F(%rbp), %rax
	leaq	(%rax,%rax,2), %rax
	shlq	$5, %rax
	addq	fns(%rip), %rax
	movq	8(%rax), %rdx
	movl	%ebx, %edi
	cmpl	$7, F_RT(%r13)			/* a record that was not made here, as one of json_parse, has to keep what its fields say */
	jne	52f
	call	mk_put
	jmp	8f
52:	call	mk_head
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
	movl	mk_how(%rip), %ecx
	movl	$0, mk_how(%rip)
	testl	$M_ALL, %eax
	jne	1f
	movq	%rbx, %rdi
	movl	$2, %esi
	testl	%ecx, %ecx
	cmovne	%ecx, %esi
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
	ja	12f
	movl	%r13d, %edi
	call	mk_set
	jmp	9f
12:	movl	%r12d, %edi
	call	mk_err
	jmp	13f
1:	movl	%r12d, %edi
	call	mk_ok
13:	movl	%eax, %r12d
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
	movq	24(%rbx), %rdi
	testq	%rdi, %rdi
	je	1f
	cmpl	$O_CMP, (%rdi)
	jne	1f
	movslq	24(%rdi), %rcx
	decq	%rcx
	js	1f
	cmpl	$EMPTY, (%r15,%rcx,4)
	jne	1f
	movq	mk_me(%rip), %rdx
	movq	A_CAP(%rdx), %rax
	cmpb	$0, (%rax,%rcx)
	jne	1f
	cmpq	$0, 48(%rbx)
	je	.Lmb_next			/* it is not less: nothing of it runs */
1:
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
	movl	$WRITTEN, %r13d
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
	movl	%eax, mk_madeof(%rip)
	andl	$~(M_PTR|M_LAST|M_AFTER), %eax
	orl	$CLEAN, %eax
	movl	%eax, %ecx
	orl	$M_ALL, %ecx
	testl	$M_ALL, %eax
	cmovne	%ecx, %eax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* the text edi comes after one that ends as eax says, and r14 is all of them: M_NEG > r14, and eax how it ends */
mk_minusd:
	pushq	%rax
	pushq	%rdi
	call	mk_flat
	testl	$M_DIG, %eax
	popq	%rdi
	popq	%rax
	je	1f
	testl	$M_SAFE, %eax
	jne	1f
	orl	$M_NEG, %r14d
1:	testl	%edi, %edi			/* after "" it ends as it did */
	jle	2f
	movslq	%edi, %rcx
	shlq	$4, %rcx
	addq	mk_v(%rip), %rcx
	cmpb	$LIT, (%rcx)
	jne	2f
	cmpl	$EMPTY, 8(%rcx)
	je	3f
2:	call	mk_tail
3:	ret

/* those r12 values at r13, made of all of them: M_DIG is all the marks > eax */
mk_back:
	movq	%r13, %rdi
	movl	%r12d, %esi
	call	mk_made
	testl	$M_DIG, %eax
	je	1f
	andl	$~(M_DIG|M_NEG), %eax
	orl	$M_ALL, %eax
1:	ret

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
	.long	.Lme_app-.Lme_t, .Lme_met-.Lme_t, .Lme_call-.Lme_t, .Lme_vari-.Lme_t, .Lme_lang-.Lme_t, .Lme_as1-.Lme_t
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
	movl	mk_madeof(%rip), %ecx		/* an address and a number is an address */
	andl	$M_PTR, %ecx
	orl	%ecx, %eax
	jmp	.Lme_out
.Lme_cmp:
	leaq	8(%rbx), %rdi
	call	.Lme_these
	movl	$CLEAN, %eax
	jmp	.Lme_out
.Lme_list:
	leaq	8(%rbx), %rdi
	call	.Lme_these
	movq	%r12, %rcx			/* one with a program in it that is known: thing by thing */
0:	decq	%rcx
	js	4f
	movl	(%r13,%rcx,4), %edx
	testl	%edx, %edx
	jle	0b
	ROW	%edx
	cmpb	$LIT, (%rax)
	jne	0b
	testl	$L_SH|L_WIN|L_IN|L_AWK|L_WRAP|L_SSH|L_LITE|L_SQL|L_EXEC, 4(%rax)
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
	movl	$1, %ebx
1:	cmpq	%r12, %rbx
	jge	2f
	movl	(%r13,%rbx,4), %esi
	cmpq	$1, %rbx			/* as the one before it, that says nothing */
	je	11f
	cmpl	-4(%r13,%rbx,4), %esi
	jne	11f
	cmpl	$WRITTEN, %esi
	je	12f
11:	call	mk_after
	movl	%eax, %edi
	movl	(%r13,%rbx,4), %esi
	call	mk_j
12:	incq	%rbx
	jmp	1b
2:	movl	%eax, %edx
	xorl	%esi, %esi
	testq	%r12, %r12
	je	3f
	movl	(%r13), %esi
3:	movl	$1, %edi
	call	mk_mk
	jmp	.Lme_out
.Lme_vari:
	leaq	24(%rbx), %rdi
	call	.Lme_these
	movq	16(%rbx), %r14
	testq	%r14, %r14
	je	3f
	xorl	%eax, %eax
	pushq	%rax
	pushq	%rax
4:	cmpq	%r12, (%rsp)
	jge	5f
	testq	%r14, %r14
	je	5f
	movq	(%rsp), %rcx
	movl	(%r13,%rcx,4), %edi
	movq	%r14, %rsi
	leaq	mk_case(%rip), %rdx
	call	mk_put
	movq	(%rsp), %rcx
	movl	%eax, (%r13,%rcx,4)
	incq	(%rsp)
	movq	24(%r14), %r14
	jmp	4b
5:	addq	$16, %rsp
3:
	xorl	%eax, %eax
1:	decq	%r12
	js	2f
	movl	(%r13,%r12,4), %edi
	movl	%eax, %esi
	call	mk_j
	jmp	1b
2:	movl	%eax, %esi
	xorl	%edx, %edx
	cmpl	$0, 8(%rbx)
	je	21f
	xchgl	%edx, %esi
21:	movl	$2, %edi
	call	mk_mk
	jmp	.Lme_out
.Lme_rec:
	leaq	16(%rbx), %rdi
	call	.Lme_these
	movq	mk_recs(%rip), %rcx
	testq	%rcx, %rcx
	je	4f
	movslq	8(%rbx), %rax
	testl	%eax, %eax
	js	4f
	cmpl	$0, (%rcx,%rax,8)
	je	4f
	xorl	%r14d, %r14d
2:	cmpq	%r12, %r14
	jge	4f
	movl	8(%rbx), %edi
	movl	%r14d, %esi
	call	mk_ftype
	movq	%rax, %rsi
	movl	8(%rbx), %edi
	call	mk_rname
	movq	%rax, %rdx
	movl	(%r13,%r14,4), %edi
	call	mk_put
	movl	%eax, (%r13,%r14,4)
	incq	%r14
	jmp	2b
4:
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
.Lme_as1:
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %r12d
	movq	mk_me(%rip), %rax
	movl	A_F(%rax), %edi
	call	mk_inmod
	movl	%r12d, %edi
	movq	16(%rbx), %rsi
	leaq	mk_asn(%rip), %rdx
	call	mk_put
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
	movl	%eax, %r12d
	movl	%eax, %edi
	call	mk_ok
	cmpq	$0, 16(%rbx)
	jne	2f
	pushq	%rax				/* x? gives the Err of x to who called */
	pushq	%rax
	movl	%r12d, %edi
	call	mk_err
	testl	%eax, %eax
	je	1f
	movl	%eax, %edx
	xorl	%esi, %esi
	movl	$2, %edi
	call	mk_mk
	movq	mk_me(%rip), %rcx
	movl	A_GIVE(%rcx), %edi
	movl	%eax, %esi
	call	mk_j
	movq	mk_me(%rip), %rcx
	movl	%eax, A_GIVE(%rcx)
1:	popq	%rax
	popq	%rax
	jmp	.Lme_out
2:	movl	%eax, %r12d
	movq	16(%rbx), %rdi
	call	mk_e
	movl	%eax, %esi
	movl	%r12d, %edi
	call	mk_j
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
	call	.Lme_writes
	movl	8(%rbx), %edi
	call	mk_fn
	movslq	F_LESS(%rax), %rcx		/* it asks if one of them is less than a number: when that is written and it is not, the value is EMPTY, that no other one is */
	decq	%rcx
	js	1f
	cmpl	%r12d, %ecx
	jge	1f
	movq	24(%rbx,%rcx,8), %rdx
	leaq	mk_nums(%rip), %rsi
	subq	%rdx, %rsi
	negq	%rsi
	cmpq	$160, %rsi
	jae	1f
	movl	8(%rdx), %edx
	cmpl	F_LESS+4(%rax), %edx
	jl	1f
	movl	$EMPTY, (%r13,%rcx,4)
1:	call	.Lme_as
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
	movl	$M_URL, %esi
	cmpl	$'u', %eax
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
3:	xorl	%esi, %esi			/* and what it gets: proc_run(list, input) */
	cmpl	$2, %r12d
	jl	31f
	movl	4(%r13), %esi
31:	movq	16(%rbx), %rdx
	call	mk_starts
4:	movzbl	8(%rbx), %eax
	subl	$'a', %eax
	leaq	.Lml_t(%rip), %rcx
	movslq	(%rcx,%rax,4), %rax
	addq	%rcx, %rax
	jmp	*%rax
	.section .rodata
	.balign	4
.Lml_t:	.long	.Lml_a-.Lml_t, .Lml_b-.Lml_t, .Lml_c-.Lml_t, .Lml_d-.Lml_t, .Lml_e-.Lml_t, .Lml_f-.Lml_t, .Lml_g-.Lml_t, .Lml_h-.Lml_t, .Lml_i-.Lml_t
	.long	.Lml_j-.Lml_t, .Lml_k-.Lml_t, .Lml_l-.Lml_t, .Lml_m-.Lml_t, .Lml_n-.Lml_t, .Lml_o-.Lml_t, .Lml_p-.Lml_t, .Lml_q-.Lml_t, .Lml_r-.Lml_t
	.long	.Lml_s-.Lml_t, .Lml_t0-.Lml_t, .Lml_u-.Lml_t, .Lml_v-.Lml_t, .Lml_w-.Lml_t, .Lml_x-.Lml_t, .Lml_y-.Lml_t, .Lml_z-.Lml_t, .Lml_g1-.Lml_t, .Lml_g2-.Lml_t, .Lml_v1-.Lml_t, .Lml_v2-.Lml_t
	.text
.Lml_v1: movq	16(%rbx), %rcx			/* what is in a box: all that any box ever got, as nobody sees here which one it is */
	cmpb	$'b', (%rcx)
	jne	11f
	leaq	mk_boxes(%rip), %rax
	movl	$1, F_HAD(%rax)
	movl	$0, mk_low(%rip)
	movl	F_VAL(%rax), %eax
	testl	%eax, %eax
	jne	.Lme_out
	movl	$CLEAN, %eax
	jmp	.Lme_out
11:	movq	32(%rbx), %rcx			/* what a module remembers: all that it ever got */
	call	1f
	movl	$1, F_HAD(%rax)
	movl	$0, mk_low(%rip)		/* who reads it is looked at again when that gets more */
	movl	F_VAL(%rax), %edi
	movl	4(%r13), %esi
	call	mk_j
	jmp	.Lme_out
.Lml_v2: movq	16(%rbx), %rcx			/* and it gets one more. The last argument, and all that it has */
	cmpb	$'b', (%rcx)
	jne	21f
	movl	-4(%r13,%r12,4), %edi
	call	mk_flat
	movl	%eax, %esi
	leaq	mk_boxes(%rip), %r12
	movl	F_VAL(%r12), %edi
	jmp	22f
21:	movq	40(%rbx), %rcx
	call	1f
	movq	%rax, %r12
	movl	F_VAL(%rax), %edi
	movl	4(%r13), %esi
22:
	call	mk_j
	cmpl	F_VAL(%r12), %eax
	je	2f
	movl	%eax, F_VAL(%r12)
	movl	F_HAD(%r12), %eax
	orl	%eax, mk_dirty(%rip)
2:	movl	$CLEAN, %eax
	jmp	.Lme_out
1:	movl	8(%rcx), %edi			/* the function of its first value */
	jmp	mk_fn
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
.Lml_g2: movl	(%r13), %eax			/* its first one, as it is */
	jmp	.Lme_out
.Lml_c:	movq	%r13, %rdi			/* nothing of its arguments */
	movl	%r12d, %esi
	call	mk_made
	movl	$CLEAN, %eax
	jmp	.Lme_out
.Lml_y:	call	mk_back				/* it reads a text, or gives a number for one of its letters: digits from outside are what who wrote them wants */
	jmp	.Lme_out
.Lml_z:	movq	%r13, %rdi			/* digits: 5, and -5 is like an option */
	movl	%r12d, %esi
	call	mk_made
	movl	$CLEAN|M_SAFE, %edx
	testl	$M_ALL|M_DIG, %eax
	je	1f
	andl	$ORG, %eax
	orl	$M_DIG, %eax
	orl	%eax, %edx
1:	movl	$LIT, %edi
	movl	$L_UNK|L_VAL|L_MADE, %esi
	call	mk_mk
	jmp	.Lme_out
.Lml_w:	movl	$CLEAN|M_PTR, %eax		/* w an address */
	jmp	.Lme_out
.Lml_x:	leaq	24(%rbx), %rdi			/* x ffi_put(p,at,size,x): what is at p is that too */
	movl	12(%r13), %esi
	call	mk_written
	jmp	.Lml_c
.Lml_v:	movl	$1, %esi			/* v made of its first one */
	jmp	1f
.Lml_u:	call	.Lme_key			/* u made of all of them */
	movl	%r12d, %esi
1:	movq	%r13, %rdi
	call	mk_made
	jmp	.Lme_out
.Lml_j:	call	.Lme_key			/* j texts one after another */
	movl	%r12d, %esi
	movq	%r13, %rdi
	call	mk_made
	movl	%eax, %r14d
	testl	%r12d, %r12d
	je	.Lme_out
	movl	(%r13), %edi			/* str_join: of a list that is written there each thing is looked at */
	testl	%edi, %edi
	jle	1f
	ROW	%edi
	cmpb	$1, (%rax)
	je	.Lmj_list
1:	testl	$M_DIG, %r14d
	je	3f
	movl	(%r13), %edi
	call	mk_tail
	movl	$1, %ebx
2:	cmpl	%r12d, %ebx
	jge	3f
	movl	(%r13,%rbx,4), %edi
	call	mk_minusd
	incl	%ebx
	jmp	2b
3:	movl	-4(%r13,%r12,4), %edi		/* does it end in -? */
	movl	(%r13), %esi
	jmp	.Lmj_end
.Lmj_list:
	movq	24(%rbx), %rbx
	movl	4(%r13), %r13d			/* what goes between them */
	cmpl	$2, %r12d
	je	1f
	movl	$WRITTEN, %r13d
1:	cmpl	$O_LIST, (%rbx)
	jne	5f
	cmpl	$0, 4(%rbx)
	je	5f
	testl	$M_DIG, %r14d
	je	4f
	movl	%r13d, %edi
	call	mk_tail
	pushq	%rax
	movq	8(%rbx), %rdi
	call	mk_e
	movl	%eax, %edi
	call	mk_tail
	movl	$1, %r12d
2:	cmpl	4(%rbx), %r12d
	jge	3f
	movl	(%rsp), %ecx			/* "" between them: it is the one before; and "" is EMPTY, as what ends well */
	pushq	%rax
	testl	%r13d, %r13d
	js	21f
	ROW	%r13d
	cmpl	$EMPTY, 8(%rax)
	je	22f
21:	movl	%ecx, (%rsp)
22:	movslq	%r12d, %rcx
	movq	8(%rbx,%rcx,8), %rdi
	call	mk_e
	movl	%eax, %edi
	popq	%rax
	call	mk_minusd
	incl	%r12d
	jmp	2b
3:	popq	%rcx
4:	movslq	4(%rbx), %rcx			/* its first and its last thing, when they are written there: nothing is looked at twice */
	xorl	%esi, %esi
	movl	$CLEAN, %edi
	movq	(%rbx,%rcx,8), %rax
	cmpl	$O_ONE, (%rax)
	jne	41f
	movl	4(%rax), %edi
41:	movq	8(%rbx), %rax
	cmpl	$O_ONE, (%rax)
	jne	.Lmj_end
	movl	4(%rax), %esi
	jmp	.Lmj_end
5:	testl	$M_DIG, %r14d			/* nobody knows which goes after which: only what goes between them says */
	je	6f
	movl	%r13d, %edi
	call	mk_tail
	cmpl	$EMPTY, %eax
	jne	51f
	testl	%r13d, %r13d
	js	6f
	ROW	%r13d
	cmpl	$EMPTY, 8(%rax)
	jne	6f
51:	orl	$M_NEG, %r14d
6:	xorl	%esi, %esi
	movl	$CLEAN, %edi
.Lmj_end:					/* edi its last piece, esi the first one, r14 its marks */
	pushq	%rsi
	pushq	%rsi
	call	mk_tail
	cmpl	$EMPTY, %eax
	jne	1f
	testl	%edi, %edi			/* "" says nothing of how it ends */
	js	11f
	je	2f
	ROW	%edi
	cmpl	$EMPTY, 8(%rax)
	je	2f
11:	movl	$EMPTY, %eax
1:	andl	$M_SAFE, %eax
	orl	%eax, %r14d
2:	popq	%rsi
	popq	%rsi
	movl	%r14d, %eax
	testl	%esi, %esi			/* str_concat("-",x), str_concat("--eval=",x): an option */
	jle	.Lme_out
	ROW	%esi
	cmpb	$LIT, (%rax)
	movl	4(%rax), %ecx
	movl	%r14d, %eax
	jne	.Lme_out
	testl	$L_DASH, %ecx
	je	.Lme_out
	movl	$L_UNK|L_DASH|L_C|L_E|L_E2|L_LETE|L_MADE, %esi
	testl	$L_BARE, %ecx
	jne	3f
	movl	%ecx, %esi
	andl	$~(L_O|L_OS|L_OW), %esi
	orl	$L_MADE, %esi
3:	movl	$LIT, %edi
	movl	%r14d, %edx
	call	mk_mk
	jmp	.Lme_out
.Lml_r:	movl	$0, 4(%r13)			/* str_replace(s,old,new) */
	movl	$3, %esi
	movq	%r13, %rdi
	call	mk_made
	testl	$M_DIG, %eax			/* nobody knows after what it goes */
	je	.Lme_out
	orl	$M_NEG, %eax
	jmp	.Lme_out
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
/* str_concat("LD_PRELOAD=",x), str_join(["PATH=",x],""): what a program that starts takes from there is a program too */
.Lme_key:
	movl	(%r13), %edi
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	1f
	movl	8(%rax), %esi
	movl	4(%rax), %edi
	testl	%edi, %edi
	jle	9f
	ROW	%edi
	jmp	2f
1:	cmpl	$2, %r12d
	jl	9f
	movl	4(%r13), %esi
2:	cmpb	$LIT, (%rax)
	jne	9f
	testl	$L_KEY, 4(%rax)
	je	9f
	movl	%esi, %edi
	movl	$M_PROG, %esi
	movq	16(%rbx), %rdx
	jmp	mk_hurt
9:	ret
/* the memory that the expression rdi says, a variable or one and a number, has also what is in esi, when that has marks */
	.type	mk_written, @function
mk_written:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	(%rdi), %rbx
	movl	%esi, %edi
	call	mk_flat
	testl	$M_ALL, %eax
	je	9f
	andl	$~(M_LAST|M_AFTER), %eax
	movl	%eax, %r12d
	testq	%rbx, %rbx
	je	9f
	cmpl	$O_ADD, (%rbx)
	jne	1f
	movq	8(%rbx), %rbx
	testq	%rbx, %rbx
	je	9f
1:	cmpl	$O_VAR, (%rbx)
	jne	9f
	movq	%rbx, %rdi
	call	mk_e
	movl	%eax, %edi
	call	mk_flat
	movl	%eax, %edi
	movl	%r12d, %esi
	call	mk_or
	movl	%eax, %esi
	movl	4(%rbx), %edi
	call	mk_set
9:	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* a call, rbx, of a function of C by its name, or of one of the program that gets that name and the list of what goes to it: when it writes in memory,
 * who said where has that too. r13 r12 its arguments */
.Lme_writes:
	pushq	%r14
	pushq	%rbp
	subq	$8, %rsp
	xorl	%r14d, %r14d			/* which name is it? */
1:	cmpl	%r12d, %r14d
	jge	9f
	movl	(%r13,%r14,4), %edi
	incq	%r14
	testl	%edi, %edi
	jle	1b
	ROW	%edi
	cmpb	$LIT, (%rax)
	jne	1b
	testl	$L_UNK, 4(%rax)
	jne	1b
	testl	$L_W|L_RD|L_ENV, 4(%rax)
	je	1b
	movl	4(%rax), %ebp
	xorl	%r14d, %r14d			/* and the list */
2:	cmpl	%r12d, %r14d
	jge	9f
	movq	24(%rbx,%r14,8), %rcx
	movl	(%r13,%r14,4), %edi
	incq	%r14
	testq	%rcx, %rcx
	je	2b
	cmpl	$O_LIST, (%rcx)
	jne	2b
	cmpl	$2, 4(%rcx)
	jl	2b
	testl	%edi, %edi
	jle	2b
	ROW	%edi
	cmpb	$1, (%rax)
	jne	2b
	testl	$L_ENV, %ebp
	jne	4f
	testl	$L_RD, %ebp
	jne	3f
	movl	8(%rax), %esi
	leaq	8(%rcx), %rdi
	call	mk_written
	jmp	9f
3:	leaq	mk_mem(%rip), %rdi		/* read(file, where, n) */
	pushq	%rcx
	pushq	%rcx
	xorl	%esi, %esi
	call	mk_from
	popq	%rcx
	popq	%rcx
	movl	%eax, %esi
	leaq	16(%rcx), %rdi
	call	mk_written
	jmp	9f
4:	movl	4(%rax), %edx			/* setenv(name, x): LD_PRELOAD is a program */
	movl	8(%rax), %edi
	pushq	%rdx
	pushq	%rdx
	call	mk_flat
	popq	%rdx
	popq	%rdx
	testl	$M_ALL, %eax
	je	9f
	andl	$~(M_LAST|M_AFTER), %eax
	movl	%eax, %ebp
	testl	%edx, %edx
	jle	9f
	ROW	%edx
	cmpb	$LIT, (%rax)
	jne	9f
	testl	$L_KEY, 4(%rax)
	je	9f
	movl	%ebp, %edi
	movl	$M_PROG, %esi
	leaq	mk_setenv(%rip), %rdx
	call	mk_hurt
9:	addq	$8, %rsp
	popq	%rbp
	popq	%r14
	ret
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
	cmpl	$WRITTEN, 4(%rcx)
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
	movl	8(%r13), %esi			/* a program, or its -c, in the place of something: all the others may be its command */
	call	mk_says
	testl	$L_SH|L_WIN|L_IN|L_AWK|L_WRAP|L_SSH|L_LITE|L_SQL|L_C|L_E, %ecx
	je	71f
	xorl	%edi, %edi
	movl	%r14d, %esi
	movl	$M_SH, %r8d
	call	mk_use1
	movl	%eax, %edx
	movl	$P_SH|P_CMD|P_WIN|P_READ, %esi
	movl	$NEXT, %edi
	call	mk_mk
	pushq	%rax
	pushq	%rax
	movl	%r14d, %edi
	call	mk_others
	movl	%eax, %esi
	popq	%rdx
	popq	%rdx
	movl	$REST, %edi
	call	mk_mk
	movl	%eax, %r14d
	jmp	7f
71:	testl	$M_ALL, %edx			/* it may be in the place of a command */
	je	7f
	testl	%r14d, %r14d
	js	73f
	jz	7f
	ROW	%r14d
	cmpb	$REST, (%rax)
	jne	7f
	movl	8(%rax), %r12d
	ROW	%r12d
	movl	8(%rax), %edi
	testl	%edi, %edi
	je	7f
	movl	8(%r13), %esi
	ROW	%edi
	pushq	8(%rax)
	pushq	8(%rax)
	cmpl	$0, 4(%rax)
	je	72f
	movl	$M_SH, %r8d
	call	mk_use1
	movl	%eax, %edi
72:	popq	%rcx
	popq	%rcx
	testl	%ecx, %ecx
	je	74f
	movl	8(%r13), %esi
	movl	$M_PROG, %r8d
	call	mk_use1
	movl	%eax, %edi
	movl	8(%r13), %esi
	movl	$M_SQL, %r8d
	call	mk_use1
	movl	%eax, %edi
74:	movl	%edi, %edx
	ROW	%r12d
	movl	4(%rax), %esi
	movl	$NEXT, %edi
	call	mk_mk
	movl	%eax, %edx
	ROW	%r14d
	movl	4(%rax), %esi
	movl	$REST, %edi
	call	mk_mk
	movl	%eax, %r14d
	jmp	7f
73:	testl	$M_SH, %edx
	je	7f
	orl	$M_AFTER, %r14d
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
.Lml_o:	movl	(%r13), %edi			/* map_or(m,k,x) */
	call	mk_elem
	movl	%eax, %edi
	movl	8(%r13), %esi
	call	mk_j
	jmp	.Lme_out
.Lml_g1: movl	(%r13), %edi			/* map_get(m,k): Some of it, or None */
	call	mk_elem
	movl	%eax, %esi
	xorl	%edx, %edx
	movl	$2, %edi
	call	mk_mk
	jmp	.Lme_out
.Lml_k:	movl	(%r13), %edi			/* keys(m) */
	call	mk_flat
	jmp	1b
.Lml_h:	movl	4(%r13), %edi			/* ffi_sym(lib,name) */
	movl	$M_PROG, %esi			/* whose name it is, the program says */
	leaq	mk_symn(%rip), %rdx
	call	mk_hurt
	movl	%edi, %eax
	jmp	.Lme_out
.Lml_t0: movl	(%r13), %edi			/* ffi_str(p) */
	call	mk_flat
	testl	$M_ADR, %eax
	jne	.Lml_s
	andl	$~M_PTR, %eax
	orl	$CLEAN, %eax
	jmp	.Lme_out
.Lml_i:	call	.Lme_writes			/* ffi_call(f,args), ffi_int */
	movl	(%r13), %edi
	movl	$L_UNK, %r14d
	testl	%edi, %edi
	jle	0f
	ROW	%edi
	cmpb	$LIT, (%rax)
	jne	0f
	movl	4(%rax), %r14d
0:	leaq	mk_cfn(%rip), %rdx
	testl	$L_UNK, %r14d
	je	1f
	movl	4(%r13), %edi
	movl	$M_ALL, %esi
	call	mk_hurt
	jmp	.Lml_s
1:	testl	$L_P1|L_PALL|L_P2|L_G1|L_G2|L_X, %r14d
	je	5f
	movl	4(%r13), %edi			/* the second one, or all but the first: symlink(what it says, path): what it says is as what is written in a file */
	testl	%edi, %edi
	jle	2f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	2f
	movl	8(%rax), %edi
	call	mk_others
	movl	%eax, %edi
2:	movl	$M_PATH, %esi
	testl	$L_PALL|L_P2, %r14d
	call	3f
	movl	$M_PROG, %esi
	testl	$L_G2, %r14d
	call	3f
	movl	4(%r13), %edi
	call	mk_first
	movl	%eax, %edi
	movl	$M_PATH, %esi
	testl	$L_P1|L_PALL, %r14d
	call	3f
	movl	$M_PROG, %esi
	testl	$L_G1, %r14d
	call	3f
	movl	$M_SH, %esi
	testl	$L_X, %r14d
	call	3f
	testl	$L_G1, %r14d			/* execl("/bin/sh","sh","-c",..) */
	je	5f
	movl	4(%r13), %edi
	testl	%edi, %edi
	jle	5f
	ROW	%edi
	cmpb	$1, (%rax)
	jne	5f
	xorl	%esi, %esi
	leaq	mk_cfn(%rip), %rdx
	call	mk_starts
5:	testl	$L_OUT, %r14d
	jne	.Lml_s
	movl	$CLEAN|M_PTR, %eax
	testl	$L_OURS, %r14d
	je	.Lme_out
	leaq	4(%r13), %rdi			/* the text that it gives may have what it got */
	leal	-1(%r12), %esi
	call	mk_made
	andl	$~M_ADR, %eax
	jmp	.Lme_out
3:	je	4f
	pushq	%rdi
	pushq	%rsi
	call	mk_flat
	testl	$M_PTR, %eax			/* an address: nobody knows what is there */
	je	31f
	movl	(%rsp), %esi
	testl	%esi, %eax
	jne	31f
	leaq	mk_mem(%rip), %rdi
	xorl	%esi, %esi
	call	mk_from
	movl	%eax, %edi
31:	popq	%rsi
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
	cmpl	$M_SQL, %esi
	jne	11f
	testl	$M_NEG, %eax
	jne	1f
11:	ret
1:	cmpl	$0, mk_say(%rip)
	jne	2f
	movl	$1, mk_say(%rip)
	movq	mk_sp(%rip), %rsp
	jmp	.Lmk_again
2:	cmpl	$0, mist_on(%rip)
	je	20f
	pushq	%rdi				/* --check says all the places: on with it */
	movq	%rdx, %rcx
	movl	%esi, %edx
	movl	%eax, %esi
	leaq	mk_hurt1(%rip), %rdi
	call	mist_try
	popq	%rdi
	ret
mk_hurt1:					/* the marks edi get to the use esi, rdx its name */
	movl	%edi, %eax
20:	andq	$-16, %rsp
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
	shrl	$ORGS, %eax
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
6:	testl	%r12d, %ebx
	jne	61f
	movq	%r13, %rsi
	movq	%r15, %rdx
	leaq	mk_minus(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
61:	movl	%ebx, %ecx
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
	pushq	%rdx
	pushq	%rdx
	movl	%ebx, %edi
	call	mk_inmod
	movl	%r13d, %esi
	call	mk_ptype
	movq	%rax, %rdi
	call	mk_any
	movl	%eax, %esi
	popq	%rdx
	popq	%rdx
	movl	$4, %edi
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

/* ---- a program where nothing can be marked ----------------------------------------------------------------------------------------------------
 * Most small programs bring nothing from outside, and then nothing is to be looked at: that is seen here without looking at what gets where. Only what is
 * known to be so is: each call is of a function of the program or of one in mk_plains, there is no function as a value, no closure, no @post, no name with a
 * point, no head with Tn, Inf or V, and no variable has the name of a function. Anything else: mk_run does all of it */
	/* > eax 1 there is nothing to look for, 0 nobody knows */
	.type	mk_calm, @function
mk_calm:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	pushq	chk_mod(%rip)
	movq	%rsp, %rbp
	xorl	%r15d, %r15d			/* how deep */
	xorl	%ebx, %ebx
0:	cmpq	rk_d+8(%rip), %rbx		/* a mark in a field of a record */
	jae	11f
	movq	rk_d(%rip), %rax
	movq	(%rax,%rbx), %rdi
	call	.Lcm_type
	addq	$16, %rbx
	jmp	0b
11:	xorl	%ebx, %ebx
12:	cmpq	rk_pay+8(%rip), %rbx		/* or in what an enum carries */
	jae	15f
	movq	rk_pay(%rip), %rax
	cmpl	$0, 8(%rax,%rbx)
	jle	14f
	movq	(%rax,%rbx), %r12
13:	testq	%r12, %r12
	je	14f
	movq	%r12, %rdi
	call	.Lcm_type
	movq	24(%r12), %r12
	jmp	13b
14:	addq	$16, %rbx
	jmp	12b
15:	xorl	%ebx, %ebx
16:	cmpq	rk_asc+8(%rip), %rbx
	jae	17f
	movq	rk_asc(%rip), %rax
	movq	(%rax,%rbx), %rdi
	call	.Lcm_type
	addq	$16, %rbx
	jmp	16b
17:	xorl	%ebx, %ebx
1:	cmpl	nfns(%rip), %ebx
	jge	8f
	movslq	%ebx, %rax
	leaq	(%rax,%rax,2), %r12
	shlq	$5, %r12
	addq	fns(%rip), %r12
	movq	(%r12), %rax
	movq	%rax, chk_mod(%rip)
	cmpq	$0, 56(%r12)
	jne	.Lcm_no
	movl	%ebx, %edi
	call	mk_gtype
	movq	%rax, %rdi
	call	.Lcm_type
	xorl	%r13d, %r13d
2:	cmpl	32(%r12), %r13d
	jge	3f
	movl	%ebx, %edi
	movl	%r13d, %esi
	call	mk_ptype
	movq	%rax, %rdi
	call	.Lcm_type
	movq	%r13, %rax
	shlq	$4, %rax
	addq	24(%r12), %rax
	movq	(%rax), %rdi
	call	.Lcm_var
	incl	%r13d
	jmp	2b
3:	movq	48(%r12), %rdi
	call	.Lcm_e
	movq	80(%r12), %rdi
	movl	88(%r12), %esi
	call	.Lcm_ps
	incl	%ebx
	jmp	1b
.Lcm_no:					/* from any depth */
	movq	%rbp, %rsp
	xorl	%eax, %eax
	jmp	9f
8:	movl	$1, %eax
9:	popq	chk_mod(%rip)
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
/* the type rdi has nothing of the marks in it */
.Lcm_type:
	subq	$8, %rsp
	call	mk_type
	addq	$8, %rsp
	cmpl	$1, %eax
	jbe	1f
	cmpl	$4, %eax
	jne	.Lcm_no
1:	ret
/* the variable rdi, 0 none, does not have the name of a function */
.Lcm_var:
	testq	%rdi, %rdi
	je	9f
	pushq	%rdi
	call	.Lcm_plain
	popq	%rdi
	jne	.Lcm_name
	jmp	.Lcm_no
/* nor is the name rdi one */
.Lcm_name:
	call	rk_hash
	andl	$8191, %eax
	leaq	rk_fh(%rip), %rcx
	btl	%eax, (%rcx)
	jc	.Lcm_no
9:	ret
/* the name rdi is in mk_plains > ZF. Keeps rdi. A point in it, or more than 15 letters: it is not */
.Lcm_plain:
	pushq	$0
	pushq	$0
	xorl	%ecx, %ecx
1:	movzbl	(%rdi,%rcx), %eax
	testl	%eax, %eax
	je	2f
	movb	%al, (%rsp,%rcx)
	incl	%ecx
	cmpl	$'.', %eax
	je	.Lcm_no
	cmpl	$16, %ecx
	jb	1b
	popq	%rax
	popq	%rdx
	testq	%rdi, %rdi
	ret
2:	popq	%rax
	popq	%rdx
	leaq	mk_plains(%rip), %rcx
3:	cmpq	%rax, (%rcx)
	je	5f
4:	addq	$16, %rcx
	cmpq	$0, (%rcx)
	jne	3b
	testq	%rdi, %rdi			/* it is not 0 */
	ret
5:	cmpq	%rdx, 8(%rcx)
	jne	4b
	ret
/* the expression rdi */
.Lcm_e:	testq	%rdi, %rdi
	je	9b
	movl	(%rdi), %eax
	cmpl	$1, %eax
	jbe	9b
	cmpl	$8, %eax
	je	9b
	cmpl	$9, %eax
	je	9b
	cmpl	$2, %eax
	jne	1f
	movq	16(%rdi), %rdi
	call	.Lcm_plain			/* only for the point in it */
	jmp	.Lcm_name
1:	incl	%r15d
	cmpl	$200, %r15d
	ja	.Lcm_no
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	cmpl	$4, %eax
	je	2f
	cmpl	$5, %eax
	je	2f
	cmpl	$15, %eax
	je	2f
	cmpl	$11, %eax
	je	3f
	movq	72(%r12), %r13
	movl	80(%r12), %r14d
	cmpl	$7, %eax
	je	4f
	movq	32(%r12), %r13
	movl	40(%r12), %r14d
	cmpl	$10, %eax
	je	4f
	cmpl	$3, %eax
	jne	.Lcm_no
	movq	24(%r12), %rdi			/* f(a) */
	call	.Lcm_plain
	je	4f
	call	mk_who
	testl	%eax, %eax
	js	.Lcm_no
4:	decl	%r14d
	js	5f
	movq	(%r13), %rdi
	addq	$8, %r13
	call	.Lcm_e
	jmp	4b
2:	movq	56(%r12), %rdi
	call	.Lcm_e
3:	movq	48(%r12), %rdi
	call	.Lcm_e
5:	decl	%r15d
	popq	%r14
	popq	%r13
	popq	%r12
	ret
/* the pattern rdi */
.Lcm_pp:
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r12
	movslq	40(%r12), %r13
	movl	(%r12), %eax
	cmpl	$14, %eax
	je	2f
	cmpl	$15, %eax
	je	1f
	cmpl	$2, %eax
	jne	9f
	movq	16(%r12), %rdi
	call	.Lcm_var
	jmp	9f
1:	decq	%r13
	js	9f
	movq	24(%r12), %rax
	movq	(%rax,%r13,8), %rdi
	call	.Lcm_pp
	jmp	1b
2:	decq	%r13
	js	9f
	movq	32(%r12), %rax
	movq	(%rax,%r13,8), %rdi
	cmpb	$'#', (%rdi)
	je	2b
	call	.Lcm_var
	jmp	2b
9:	popq	%r13
	popq	%r12
	ret
/* the esi statements rdi */
.Lcm_ps:
	testq	%rdi, %rdi
	je	99f
	incl	%r15d
	cmpl	$200, %r15d
	ja	.Lcm_no
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %r12
	movl	%esi, %r13d
1:	decl	%r13d
	js	9f
	movl	(%r12), %eax
	decl	%eax
	cmpl	$1, %eax
	ja	2f
	movq	8(%r12), %rdi
	call	.Lcm_var
2:	movq	112(%r12), %rdi
	call	.Lcm_var
	movq	16(%r12), %rdi
	call	.Lcm_e
	movq	24(%r12), %rdi
	call	.Lcm_e
	movq	120(%r12), %rdi
	call	.Lcm_e
	movl	104(%r12), %r14d
3:	decl	%r14d
	js	4f
	movq	80(%r12), %rax
	movq	(%rax,%r14,8), %rdi
	call	.Lcm_pp
	movq	88(%r12), %rax
	movq	(%rax,%r14,8), %rdi
	movq	96(%r12), %rax
	movl	(%rax,%r14,4), %esi
	call	.Lcm_ps
	jmp	3b
4:	movq	32(%r12), %rdi
	movl	40(%r12), %esi
	call	.Lcm_ps
	movq	48(%r12), %rdi
	movl	56(%r12), %esi
	call	.Lcm_ps
	movq	64(%r12), %rdi
	movl	72(%r12), %esi
	call	.Lcm_ps
	subq	$-128, %r12
	jmp	1b
9:	decl	%r15d
	popq	%r14
	popq	%r13
	popq	%r12
99:	ret
	.section .rodata
	.balign	8
mk_plains:					/* what they give has only the marks of what they get, and nothing hurts there without a mark: those that are used most, first */
	.irp	n, print, str_concat, str_int, str_len, len, get, push, range, str_join, str_slice, str_contains, str_find, str_count, str_split, str_replace, str_trim, str_upper, str_lower
8:	.ascii	"\n"
	.skip	16-(.-8b), 0
	.endr
	.irp	n, str_chr, str_float, str_format, join3, list_set, list_slice, list_rev, list_sort, list_sum, map_new, map_set, map_get, map_or, map_at, map_del, get_or, keys, json_stringify, assert, args, abs, clamp
8:	.ascii	"\n"
	.skip	16-(.-8b), 0
	.endr
	.irp	n, pow, sqrt, sin, cos, floor, ceil, to_float, to_int, F_of, now_ms, exit, random_int, random_seed, write_file, Some, Ok, Err
8:	.ascii	"\n"
	.skip	16-(.-8b), 0
	.endr
	.quad	0
	.text

/* all of the program that is loaded, once its types are right (load_pipeline) */
	.globl	mk_run
	.type	mk_run, @function
mk_run:
	cmpq	$0, cmd_path(%rip)		/* our own commands were looked at by the tests, and what --aot builds just before */
	jne	99f
	call	mk_calm
	testl	%eax, %eax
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
	call	mk_learn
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
	je	71f
	cmpl	$0, mist_n(%rip)
	je	8f
71:	call	mk_reset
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
mk_optn: .string "Option"
mk_resn: .string "Result"
mk_nofor: .string "E343: `V` in a type does not say for what somebody looked at it, and it promises nothing: write V[S,path], V[S,sql], V[S,shell], V[S,program], V[S,html] or V[S,url]"
mk_pn:	.string	"Some", "Ok", "Err", ""
mk_nobody: .string "a function that nobody knows"
mk_cfn:	.string	"ffi_call"
mk_symn: .string "ffi_sym"
mk_setenv: .string "setenv"
mk_mem:	.string	"memory"
	.balign	4
mk_cway:					/* L_ of each letter of mk_namec */
	.long	0, L_OURS, L_OUT, 0, L_ENV, 0, L_G1, 0, 0, 0, 0, 0, 0, 0, 0, L_P1, L_PALL, L_P2, L_G2, 0, 0, 0, L_W, L_X, L_RD, 0
	.macro	WHAT	l, n:vararg		/* 16 bytes: L_ and a name of up to 11 letters */
	.irp	x, \n
8:	.long	\l
	.ascii	"\x"
	.skip	16-(.-8b), 0
	.endr
	.endm
mk_progs:
	WHAT	L_SH, sh, bash, dash, zsh, ksh, ash, mksh, fish, csh, tcsh, rbash
	WHAT	L_WIN, cmd, powershell, pwsh, watch, parallel
	WHAT	L_IN, python, pypy, perl, ruby, node, nodejs, lua, luajit, php, deno, bun, osascript, tclsh, su, runuser, script, flock
	WHAT	L_AWK, awk, gawk, mawk, nawk, sed, gsed
	WHAT	L_WRAP, env, nohup, sudo, doas, timeout, nice, ionice, setsid, stdbuf, xargs, time, strace, chroot, unshare, busybox
	WHAT	L_SSH, ssh
	WHAT	L_LITE, sqlite, duckdb
	WHAT	L_SQL, psql, mysql, mariadb, sqlcmd
	.long	0
mk_opts:
	WHAT	L_E, -c, -e, --command, --execute
	WHAT	L_E2, --eval, -E, -p, -r, -q, -Q, --print, -cmd
	WHAT	L_C, --command, -Command, -command
	WHAT	L_F, -f, --file, -File, -file
	WHAT	L_EXEC, -exec, -execdir, -ok, -okdir
	.long	0
mk_ossh: .string "piolFJLRDbcEmSweIBWOQ"
mk_oawk: .string "Fv"
mk_owrap: .string "ugnIPsSkLdahCUrtpvFE"
mk_keys: .string "PATH", "LD_PRELOAD", "LD_LIBRARY_PATH", "LD_AUDIT", "PYTHONPATH", "PYTHONSTARTUP", "PERL5LIB", "PERL5OPT", "RUBYLIB", "RUBYOPT", "NODE_OPTIONS", "NODE_PATH", "BASH_ENV", "ENV", "IFS", "SHELL", "EDITOR", "PAGER", "GIT_SSH", "GIT_SSH_COMMAND", "GIT_EXTERNAL_DIFF", "PROMPT_COMMAND", "ProxyCommand", "-oProxyCommand", "LocalCommand", "-oLocalCommand", "KnownHostsCommand", "-oKnownHostsCommand", ""
mk_uses: .string "path", "sql", "shell", "program", "html", "url", ""
mk_wants: .string "a path", "a question of SQL", "a command", "the name of a program", "HTML", "an address"
mk_wants_c: .string "a text, for a C function that Lyn does not know,"
	.balign	4
mk_hows: .long	mk_how0-mk_hows, mk_how1-mk_hows, mk_how2-mk_hows, mk_how3-mk_hows
mk_how0: .string "what `%s` brings from outside in %s.%s at %s:%lld"
mk_how1: .string "what `%s` guesses in %s.%s at %s:%lld"
mk_how2: .string "`%s`, that is not verified: the head of %s.%s at %s:%lld says so"
mk_how3: .string "`%s`, a guess that is not verified: the head of %s.%s at %s:%lld says Inf"
mk_asn: .string "(value:type)"
mk_case: .string "the case of an enum"
mk_idle: .string "str_trim", "str_upper", "str_lower", "json_stringify", "json_parse", "json_read", "to_float", "to_int", "str_chr", "F_of", "str_format", "str_slice", "txt_slice", "str_split", "txt_list"
	.string	"str_packed", "str_hex", "get", "get_or", "push", "list_set", "list_slice", "list_rev", "list_sort", "list_map", "list_sum", "map_new", "map_set", "map_get", "map_at", "map_del", "keys"
	.string	"bytes", "byte_at", "byte_put", "bytes_cut", "bytes_join", "big_at", "little_at", "big_put", "little_put", "text_of", "bytes_mem"
	.string	"len", "str_len", "str_find", "str_count", "taint", "infer", "assume", "now_ms", "range", "args", "env_get", "abs", "name_id", "name_of", ""
mk_said: .string "the head of the function says so"
mk_bad:	.string	"E340: `%s` takes %s, and here it gets %s: a function that looks at it first, and whose head says >V[S,%s], can let it in"
mk_badc: .string "E340: `%s` takes %s and here it gets %s"
mk_other: .string "E341: `%s` takes %s, and what it gets here was only verified as V[S,%s]: %s"
mk_minus: .string "E340: `%s` takes a question of SQL, and here a number of %s comes right after a -, or it may be so: below 0 it makes a --, and that is a comment. Put it in ( ), or give it to sql_ask"
mk_lost: .string "what comes from outside gets to a place that hurts, and nobody knows from where"
mk_nouse: .string "E343: V[T,%s] says no use: there are V[T,path], V[T,sql], V[T,shell], V[T,program], V[T,html] and V[T,url]"
mk_blind: .string "E342: `%s` says >V[S,%s], and it looks at nothing: it has no condition, and works nothing out"
/* What the functions of the language do with marks: a letter, where it hurts, and the name.
 *	c nothing of its arguments is in what it gives	u it is made of all of them	v of the first one	j as u, and that is no way to look at it
 *	s it comes from outside		b a guess	a a list of parts of the first one	d a list from outside
 *	z the digits of a number	y what a text says, as another value	| its first one, as it is
 *	the others are one or two functions each: see .Lml_
 *	p q x g u the first argument is a path, SQL, a command, a program, an address  P the second one is a path  G the first thing of a list is a program  h a path and HTML
 * One that is not here gives what comes from outside. And C functions, in capital letters:
 *	A it gives a number, or an address	B an address with a text of ours	C a number that it reads in memory	P its first argument is a path
 *	Q all of them are	R the second one is	G it is a program	S the second one is	X a command
 *	W it writes the others where the first one says	Y it writes what is from outside where the second one says	E setenv */
mk_names:
	.macro	MK	c, n:vararg
	.irp	x, \n
	.string	"\c\x"
	.endr
	.endm
	MK	z-, str_int, str_float, oracle_add, py_math_isqrt, py_json_dumps_int				/* a text of digits, or the program ends: only a number gets there, whatever its head says */
	MK	c-, box_len, defer?, len, str_len, str_find, str_count, str_contains, json_ok, file_exists, is_tainted, is_foreign, exit, now_ms, assert, range, args, env_get, random_int, random_seed
	MK	w-, ffi_mem
	MK	x-, ffi_put, ffi_putf
	MK	c-, ffi_free, mem_same, mem_rev, mem_xor, mem_aes, mem_sha, mem_chacha, mem_stretch, mem_unb64, mem_poly, mem_ghash, mem_slh, mem_sponge
	MK	c-, mem_unpack, mem_count, mem_put, mem_lex, mem_has, mem_match, mem_ring, mem_msgpack, big_less, big_swap, big_add, big_sub, big_mont, big_ninv, big_prog
	MK	c-, sys_clock, px_box, px_glyph, px_text, px_free, px_clip, px_ring, px_new, px_data, px_sync, stack_new, stack_go, stack_free, stack_room, keep_new, keep_free, gc_times, mem_rest, px_scale, px_image, px_line, px_copy, px_fade, ol_line, ol_quad, ol_new, ol_mask
	MK	u-, name_id, name_of
	MK	c-, io_copy, io_cmp, io_sort, io_count, io_lines, io_last, io_uniq, io_number, io_grep, label_flows, label_ok, provenance_ok, h, x, y, z, s, t
	MK	c-, clock_tick, clock_now, happens_before, qalloc, cx, cz, rx, ry, rz, swap, measure, measure_shots, sample_bernoulli, sample_uniform, recursion_limit, gc_sweep
	MK	c-, dict_set, dedup_put, world_has_stash, txt_len, sleep_ms
	MK	cp, write_file, write_bytes, px_load
	MK	cP, px_save, io_walk
	MK	|h, html_write, css_write
	MK	cg, ffi_lib
	MK	j-, bytes_join, str_concat, str_join, print, join3
	MK	u-, str_trim, str_upper, str_lower, json_stringify, to_float, to_int, str_chr, F_of, str_format, abs, clamp, fma, pow, sqrt
	MK	u-, bytes, byte_put, big_put, little_put, bytes_mem
	MK	u-, bit_or, bit_xor, bit_and, bit_not, shl, shr, shr0, mod
	MK	u-, sin, cos, tan, asin, acos, atan, atan2, exp, ln, floor, ceil, epi_unwrap, epi_tag, verify_gate, verified, list_sum, provenance, label, label_unwrap, label_of
	MK	u-, provenance_wire, provenance_hash, provenance_extend, provenance_parse, intent_k, scar_share, wrapping_add, wrapping_sub, wrapping_mul, canon_eq, wire_out
	MK	v-, str_slice, txt_slice, bytes_cut, byte_at, big_at, little_at, text_of
	MK	y-, json_parse, json_read, str_packed, str_hex
	MK	a-, str_split, txt_list
	MK	r-, str_replace
	MK	g-, get, get_or, map_at
	MK	p-, push
	MK	e-, list_set
	MK	l-, list_slice, list_rev, list_sort, map_del
	MK	f-, list_filter
	MK	m-, list_map
	MK	n-, map_new
	MK	q-, map_set
	MK	o-, map_or
	MK	{-, map_get
	MK	k-, keys
	MK	}-, v//get, box_get, box_at, box//get, box//at, box_find, box_or
	MK	~-, v//put, box, box_set, box_put, box_push
	MK	h-, ffi_sym
	MK	i-, ffi_call, ffi_int, ffi_callf
	MK	t-, ffi_str
	MK	dp, list_dir
	MK	sp, read_file, read_file_soft, read_bytes
	MK	sx, sh_eval, js_eval, py_call, c_eval, asm_eval, lua_eval, perl_eval, deno_eval, browser_eval
	MK	su, http_get
	MK	sq, sql_eval, pg_eval, sql_ask, pg_ask
	MK	sG, proc_run
	MK	s-, mem_bytes, taint, foreign, boundary_admit
	MK	b-, assume, infer, infer_p, measure_inferred
	.byte	0
mk_namec:
	MK	W-, memcpy, memmove, snprintf, strcpy, strcat, strncpy
	MK	Y-, read, recv, pread
	MK	E-, setenv
	MK	S-, posix_spawn, posix_spawnp
	MK	A-, strdup, close, dup, dup2, memset, _exit, fork, kill, write, getpid, waitpid, wait4, access, socket, prctl, poll, mmap, memmem, signal, munmap
	MK	A-, getrandom, connect, calloc, malloc, realloc, usleep, nanosleep, unsetenv, lseek, explicit_bzero, __errno_location, setsid, pipe, getppid, fcntl, time, memfd_create
	MK	A-, epoll_create1, epoll_ctl, epoll_wait, accept4, sigprocmask, signalfd4, strspn, fflush, sysconf
	MK	A-, memchr, ioctl, htonl, strndup, send, isatty, uname, umask, strlen, shutdown, setsockopt, memcmp, listen, getuid, getgid, clock_gettime, bind, accept
	MK	A-, wait, unshare, unlockpt, strncmp, strncasecmp, strcspn, strstr, strchrnul, strftime, statx, stat, socketpair, setrlimit, getrlimit, pow, posix_openpt
	MK	A-, pipe2, mprotect, madvise, localtime_r, grantpt, getsockopt, getsockname, getpeername, getentropy, futimens, free, fchmod, environ, cos, alarm, readlink
	MK	A-, win_proc, win_dll, win_call, win_window, win_events
	MK	B-, strerror, getenv, ptsname, realpath
	MK	C-, strtoull, atoll, strtod
	MK	P-, open, fopen, unlink, rmdir, mkdir, chdir, chmod, chown, opendir, truncate, creat, remove, mkfifo, mount, umount
	MK	Q-, rename, link
	MK	R-, symlink
	MK	G-, execv, execvp, execve, execl, dlopen
	MK	X-, system, popen
	.byte	0
	.section	.note.GNU-stack,"",@progbits
