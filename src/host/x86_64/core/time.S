/* Dates: seconds since 1970 as year, month, day..., in universal time or in the one of the system (/etc/localtime, TZ), and as text.
 * struct tm: 0 sec 4 min 8 hour 12 day 16 month 20 year-1900 24 weekday 28 day of the year 32 summer 40 seconds east of Greenwich 48 name
 */
	.section .note.GNU-stack,"",@progbits
	.section .bss.core,"aw",@nobits
	.balign	16
tz_file: .skip	8				/* the file with the changes, whole */
tz_size: .skip	8
tz_known: .skip	8
tz_name: .skip	16				/* the name that the last question used */
tz_std:	.skip	16
tz_dst:	.skip	16
tm_room: .skip	64
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

/* rax days since 1970 > rax year, ecx month 1..12, edx day. Lost: rsi rdi r8 r9 */
	.type	tm_date, @function
tm_date:
	addq	$719468, %rax			/* from the first of March of the year 0 */
	movq	%rax, %rsi
	movl	$146097, %edi
	cqto
	idivq	%rdi
	testq	%rdx, %rdx
	jns	1f
	decq	%rax
	addq	%rdi, %rdx
1:	movq	%rax, %r8			/* r8 = times 400 years, rdx = day in them */
	movq	%rdx, %r9
	movq	%rdx, %rax			/* year of the 400: (d - d/1460 + d/36524 - d/146096)/365 */
	xorl	%edx, %edx
	movl	$1460, %ecx
	divq	%rcx
	movq	%r9, %rsi
	subq	%rax, %rsi
	movq	%r9, %rax
	xorl	%edx, %edx
	movl	$36524, %ecx
	divq	%rcx
	addq	%rax, %rsi
	movq	%r9, %rax
	xorl	%edx, %edx
	movl	$146096, %ecx
	divq	%rcx
	subq	%rax, %rsi
	movq	%rsi, %rax
	xorl	%edx, %edx
	movl	$365, %ecx
	divq	%rcx
	movq	%rax, %rsi			/* rsi = year of the 400 */
	imulq	$365, %rax, %rcx
	subq	%rcx, %r9
	movq	%rsi, %rcx
	shrq	$2, %rcx
	subq	%rcx, %r9
	movq	%rsi, %rax
	xorl	%edx, %edx
	movl	$100, %ecx
	divq	%rcx
	addq	%rax, %r9			/* r9 = day of the year, from March */
	imulq	$400, %r8, %r8
	addq	%rsi, %r8			/* r8 = year */
	leaq	(%r9,%r9,4), %rax
	addq	$2, %rax
	xorl	%edx, %edx
	movl	$153, %ecx
	divq	%rcx
	movq	%rax, %rsi			/* month, 0 is March */
	imulq	$153, %rax, %rax
	addq	$2, %rax
	xorl	%edx, %edx
	movl	$5, %ecx
	divq	%rcx
	movq	%r9, %rdx
	subq	%rax, %rdx
	incl	%edx
	leal	3(%rsi), %ecx
	movq	%r8, %rax
	cmpl	$12, %ecx
	jbe	2f
	subl	$12, %ecx
	incq	%rax
2:	ret
/* rax year, ecx month 1..12, edx day > rax days since 1970. Lost: rcx rdx rsi rdi r8 */
	.type	tm_days, @function
tm_days:
	movslq	%edx, %r8
	cmpl	$2, %ecx
	ja	1f
	decq	%rax
	addl	$12, %ecx
1:	subl	$3, %ecx
	imull	$153, %ecx, %ecx
	addl	$2, %ecx
	movq	%rax, %rsi			/* the year */
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$5, %ecx
	divl	%ecx
	leaq	-1(%rax,%r8), %r8		/* day from the first of March */
	movq	%rsi, %rax
	cqto
	movl	$400, %ecx
	idivq	%rcx
	testq	%rdx, %rdx
	jns	2f
	decq	%rax
	addq	%rcx, %rdx
2:	imulq	$146097, %rax, %rdi
	addq	%r8, %rdi
	imulq	$365, %rdx, %rsi
	addq	%rsi, %rdi
	movq	%rdx, %rax
	shrq	$2, %rax
	addq	%rax, %rdi
	movq	%rdx, %rax
	xorl	%edx, %edx
	movl	$100, %ecx
	divq	%rcx
	subq	%rax, %rdi
	leaq	-719468(%rdi), %rax
	ret

/* rdi seconds, rsi where, edx seconds east, r8 name, ecx summer */
	.type	tm_fill, @function
tm_fill:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	movl	%ecx, 32(%rbx)
	movslq	%edx, %rdx
	movq	%rdx, 40(%rbx)
	movq	%r8, 48(%rbx)
	leaq	(%rdi,%rdx), %rax
	movl	$86400, %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jns	1f
	decq	%rax
	addq	%rcx, %rdx
1:	movq	%rax, %r12
	movl	%edx, %eax
	xorl	%edx, %edx
	movl	$60, %ecx
	divl	%ecx
	movl	%edx, (%rbx)
	xorl	%edx, %edx
	divl	%ecx
	movl	%edx, 4(%rbx)
	movl	%eax, 8(%rbx)
	leaq	4(%r12), %rax			/* the first day was a Thursday */
	movl	$7, %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jns	2f
	addq	%rcx, %rdx
2:	movl	%edx, 24(%rbx)
	movq	%r12, %rax
	call	tm_date
	movl	%edx, 12(%rbx)
	leal	-1(%rcx), %edx
	movl	%edx, 16(%rbx)
	leaq	-1900(%rax), %rcx
	movl	%ecx, 20(%rbx)
	movl	$1, %ecx
	movl	$1, %edx
	call	tm_days
	subq	%rax, %r12
	movl	%r12d, 28(%rbx)
	movq	%rbx, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
	FN	gmtime
	leaq	tm_room(%rip), %rsi
	FN	gmtime_r
	movq	(%rdi), %rdi
tm_utc:	xorl	%edx, %edx
	xorl	%ecx, %ecx
	leaq	tz_gmt(%rip), %r8
	jmp	tm_fill
	FN	localtime
	leaq	tm_room(%rip), %rsi
	FN	localtime_r
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	(%rdi), %rbx
	movq	%rsi, %r12
	movq	%rbx, %rdi
	call	tz_ask				/* > eax seconds east, ecx summer, r8 name */
	movl	%eax, %edx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	jmp	tm_fill
	FN	mktime				/* the fields as if they were of universal time, corrected twice by the zone */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %r13
	call	timegm
	movq	%rax, %rbx
	movq	%rax, %rdi
	call	tz_ask
	cltq
	movq	%rbx, %r12
	subq	%rax, %r12
	movq	%r12, %rdi
	call	tz_ask
	cltq
	movq	%rbx, %r12
	subq	%rax, %r12
	pushq	%r12
	movq	%rsp, %rdi
	movq	%r13, %rsi
	call	localtime_r
	popq	%rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	FN	timegm
	movl	16(%rdi), %eax			/* a month may be out of its year */
	cltd
	movl	$12, %ecx
	idivl	%ecx
	testl	%edx, %edx
	jns	1f
	decl	%eax
	addl	%ecx, %edx
1:	leal	1(%rdx), %ecx
	movslq	20(%rdi), %rdx
	cltq
	leaq	1900(%rax,%rdx), %rax
	movl	12(%rdi), %edx
	pushq	%rdi
	call	tm_days
	popq	%rdi
	imulq	$24, %rax, %rax
	movslq	8(%rdi), %rcx
	addq	%rcx, %rax
	imulq	$60, %rax, %rax
	movslq	4(%rdi), %rcx
	addq	%rcx, %rax
	imulq	$60, %rax, %rax
	movslq	(%rdi), %rcx
	addq	%rcx, %rax
	ret

/* ---- the zone of the system: a file of tzfile(5). Only its second part, with 8 bytes for each date, and its last line --------- */

tz_load:
	pushq	%rbx
	pushq	%r12
	subq	$4104, %rsp
	movq	$1, tz_known(%rip)
	leaq	tz_env(%rip), %rdi
	call	getenv
	leaq	tz_path(%rip), %rcx
	testq	%rax, %rax
	je	2f
	cmpb	$':', (%rax)
	jne	1f
	incq	%rax
1:	cmpb	$0, (%rax)
	je	9f				/* TZ= is universal time */
	movq	%rax, %rcx
	cmpb	$'/', (%rax)
	je	2f
	movq	%rax, %rbx
	movq	%rsp, %rdi
	movl	$4096, %esi
	leaq	tz_dir(%rip), %rdx
	movq	%rax, %rcx
	xorl	%eax, %eax
	call	snprintf
	movq	%rsp, %rcx
	jmp	21f
2:	xorl	%ebx, %ebx
21:	movq	%rcx, %rdi
	movl	$0x80000, %esi
	call	open
	testl	%eax, %eax
	js	8f
	movl	%eax, %r12d
	movl	$65536, %edi
	call	malloc
	movq	%rax, tz_file(%rip)
	movl	%r12d, %edi
	movq	%rax, %rsi
	movl	$65535, %edx
	call	read
	testq	%rax, %rax
	jns	3f
	xorl	%eax, %eax
3:	movq	%rax, tz_size(%rip)
	movq	tz_file(%rip), %rcx
	movb	$0, (%rcx,%rax)
	movl	%r12d, %edi
	call	close
	movq	tz_file(%rip), %rcx
	cmpq	$44, tz_size(%rip)
	jb	7f
	cmpl	$'T'|'Z'<<8|'i'<<16|'f'<<24, (%rcx)
	je	9f
7:	movq	$0, tz_file(%rip)
	jmp	9f
8:	testq	%rbx, %rbx			/* not a file: a rule, as EST5EDT,M3.2.0,M11.1.0 */
	je	9f
	movq	%rbx, tz_rule(%rip)
9:	movl	$0, errno(%rip)
	addq	$4104, %rsp
	popq	%r12
	popq	%rbx
	ret
	.section .bss.core,"aw",@nobits
tz_rule: .skip	8
	.text
	.macro	BE4 at, reg
	movl	\at, \reg
	bswapl	\reg
	.endm

/* rdi seconds > eax seconds east, ecx summer, r8 name */
	.type	tz_ask, @function
tz_ask:
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$8, %rsp
	movq	%rdi, %rbx
	cmpq	$0, tz_known(%rip)
	jne	1f
	call	tz_load
1:	movq	tz_rule(%rip), %rsi
	testq	%rsi, %rsi
	jne	.Ltz_rule
	movq	tz_file(%rip), %r12
	testq	%r12, %r12
	je	.Ltz_utc
	cmpb	$'2', 4(%r12)
	jb	.Ltz_utc
	/* after the first part: header 44; counts at 20: utc std leap times types letters */
	BE4	20(%r12), %eax
	BE4	24(%r12), %ecx
	addl	%ecx, %eax
	BE4	28(%r12), %ecx
	leal	(%rax,%rcx,8), %eax
	BE4	32(%r12), %ecx
	leal	(%rcx,%rcx,4), %ecx
	addl	%ecx, %eax
	BE4	36(%r12), %ecx
	leal	(%rcx,%rcx,2), %ecx
	leal	(%rax,%rcx,2), %eax
	BE4	40(%r12), %ecx
	leal	44(%rax,%rcx), %eax
	leaq	44(%rax), %rcx
	cmpq	tz_size(%rip), %rcx
	ja	.Ltz_utc
	addq	%rax, %r12			/* r12 = the second part */
	BE4	32(%r12), %r13d			/* times */
	leaq	44(%r12), %r14			/* they */
	leaq	(%r14,%r13,8), %r15		/* which kind each one starts */
	leaq	(%r15,%r13), %rbp		/* the kinds: seconds (4), summer, where its name is */
	BE4	36(%r12), %eax
	leaq	(%rax,%rax,2), %rax
	leaq	(%rbp,%rax,2), %r9		/* names */
	xorl	%edx, %edx			/* before the first change: the first kind */
	testl	%r13d, %r13d
	je	.Ltz_last
	movq	(%r14), %rax
	bswapq	%rax
	cmpq	%rax, %rbx
	jl	.Ltz_kind
	movq	-8(%r14,%r13,8), %rax
	bswapq	%rax
	cmpq	%rax, %rbx
	jge	.Ltz_last
	xorl	%esi, %esi			/* the last one that is not after it */
	movl	%r13d, %edi
2:	leal	1(%rsi), %eax
	cmpl	%edi, %eax
	jae	3f
	leal	(%rsi,%rdi), %ecx
	shrl	$1, %ecx
	movq	(%r14,%rcx,8), %rax
	bswapq	%rax
	cmpq	%rax, %rbx
	jl	21f
	movl	%ecx, %esi
	jmp	2b
21:	movl	%ecx, %edi
	jmp	2b
3:	movzbl	(%r15,%rsi), %edx
.Ltz_kind:
	leaq	(%rdx,%rdx,2), %rax
	leaq	(%rbp,%rax,2), %rax
	movzbl	4(%rax), %ecx
	movzbl	5(%rax), %r8d
	addq	%r9, %r8
	BE4	(%rax), %eax
	jmp	.Ltz_out
.Ltz_last:				/* after the last change: the rule that is the last line */
	movl	%r13d, %ecx
	xorl	%edx, %edx
	testl	%ecx, %ecx
	je	4f
	movzbl	-1(%r15,%rcx), %edx
4:	BE4	40(%r12), %eax
	leaq	(%r9,%rax), %rsi
	BE4	28(%r12), %eax
	leaq	(%rax,%rax,2), %rax
	leaq	(%rsi,%rax,4), %rsi
	BE4	24(%r12), %eax
	addq	%rax, %rsi
	BE4	20(%r12), %eax
	addq	%rax, %rsi
	movq	tz_file(%rip), %rax
	addq	tz_size(%rip), %rax
	cmpq	%rax, %rsi
	jae	.Ltz_kind
	cmpb	$10, (%rsi)
	jne	.Ltz_kind
	incq	%rsi
	cmpb	$10, (%rsi)
	je	.Ltz_kind
.Ltz_rule:
	movq	%rbx, %rdi
	call	tz_by_rule
	jmp	.Ltz_out
.Ltz_utc:
	xorl	%eax, %eax
	xorl	%ecx, %ecx
	leaq	tz_utc(%rip), %r8
.Ltz_out:
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

/* a name of a zone, letters or <...>: from rsi to rdi (16 bytes) */
tz_word:
	xorl	%ecx, %ecx
	cmpb	$'<', (%rsi)
	je	3f
1:	movzbl	(%rsi), %eax
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	ja	5f
	call	6f
	jmp	1b
3:	incq	%rsi
4:	movzbl	(%rsi), %eax
	cmpl	$'>', %eax
	je	41f
	testl	%eax, %eax
	je	5f
	call	6f
	jmp	4b
41:	incq	%rsi
5:	movb	$0, (%rdi,%rcx)
	ret
6:	movb	(%rsi), %al
	incq	%rsi
	cmpl	$15, %ecx
	jae	7f
	movb	%al, (%rdi,%rcx)
	incl	%ecx
7:	ret
/* [+-]h[:m[:s]] at rsi > eax seconds */
tz_hms:
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movl	$3600, %r10d
	cmpb	$'-', (%rsi)
	jne	1f
	incl	%r9d
	jmp	2f
1:	cmpb	$'+', (%rsi)
	jne	3f
2:	incq	%rsi
3:	call	tz_num
	imull	%r10d, %eax
	addl	%eax, %r8d
	cmpb	$':', (%rsi)
	jne	4f
	incq	%rsi
	movl	%r10d, %eax
	xorl	%edx, %edx
	movl	$60, %ecx
	divl	%ecx
	movl	%eax, %r10d
	testl	%eax, %eax
	jne	3b
4:	movl	%r8d, %eax
	testl	%r9d, %r9d
	je	5f
	negl	%eax
5:	ret
tz_num:	xorl	%eax, %eax
1:	movzbl	(%rsi), %ecx
	subl	$'0', %ecx
	cmpl	$9, %ecx
	ja	2f
	leal	(%rax,%rax,4), %eax
	leal	(%rcx,%rax,2), %eax
	incq	%rsi
	jmp	1b
2:	ret

/* rdi seconds, rsi a rule > eax ecx r8 as tz_ask
 * frame: 0 seconds  8 east in winter  12 in summer  16 when summer starts  24 when it ends  32 year */
tz_by_rule:
	pushq	%rbx
	pushq	%r12
	subq	$56, %rsp
	movq	%rdi, (%rsp)
	leaq	tz_std(%rip), %rdi
	call	tz_word
	call	tz_hms
	negl	%eax
	movl	%eax, 8(%rsp)
	cmpb	$0, (%rsi)
	je	.Ltr_std
	cmpb	$10, (%rsi)
	je	.Ltr_std
	leaq	tz_dst(%rip), %rdi
	call	tz_word
	movl	8(%rsp), %eax
	addl	$3600, %eax
	cmpb	$',', (%rsi)
	je	1f
	cmpb	$0, (%rsi)
	je	11f
	call	tz_hms
	negl	%eax
	jmp	1f
11:	leaq	tz_usual(%rip), %rsi
1:	movl	%eax, 12(%rsp)
	movq	%rsi, %rbx
	movq	(%rsp), %rax			/* in which year is it there? */
	movslq	8(%rsp), %rcx
	addq	%rcx, %rax
	movl	$86400, %ecx
	cqto
	idivq	%rcx
	testq	%rdx, %rdx
	jns	2f
	decq	%rax
2:	call	tm_date
	movq	%rax, 32(%rsp)
	xorl	%r12d, %r12d
3:	/* ,Mm.w.d or ,Jn or ,n and then /time */
	incq	%rbx
	movq	%rbx, %rsi
	movzbl	(%rsi), %eax
	cmpl	$'M', %eax
	je	5f
	cmpl	$'J', %eax
	jne	4f
	incq	%rsi
	call	tz_num
	movl	%eax, 40(%rsp)
	movq	%rsi, %rbx
	/* the 29 of February is not counted */
	movq	32(%rsp), %rax
	movl	$1, %ecx
	movl	$1, %edx
	call	tm_days
	movl	40(%rsp), %ecx
	leaq	-1(%rax,%rcx), %r9
	cmpl	$60, %ecx
	jb	6f
	movq	%r9, 44(%rsp)
	pushq	%rax
	movq	40(%rsp), %rax
	incq	%rax
	movl	$1, %ecx
	movl	$1, %edx
	call	tm_days
	popq	%rcx
	subq	%rcx, %rax
	movq	44(%rsp), %r9
	leaq	-365(%r9,%rax), %r9
	jmp	6f
4:	call	tz_num
	movl	%eax, 40(%rsp)
	movq	%rsi, %rbx
	movq	32(%rsp), %rax
	movl	$1, %ecx
	movl	$1, %edx
	call	tm_days
	movl	40(%rsp), %ecx
	leaq	(%rax,%rcx), %r9
	jmp	6f
5:	incq	%rsi
	call	tz_num
	movl	%eax, 40(%rsp)			/* month */
	incq	%rsi
	call	tz_num
	movl	%eax, 44(%rsp)			/* week, 5 is the last */
	incq	%rsi
	call	tz_num
	movl	%eax, 48(%rsp)			/* day */
	movq	%rsi, %rbx
	movq	32(%rsp), %rax
	movl	40(%rsp), %ecx
	movl	$1, %edx
	call	tm_days
	movq	%rax, %r9
	addq	$4, %rax
	movl	$7, %ecx
	cqto
	idivq	%rcx
	movl	48(%rsp), %eax
	subl	%edx, %eax
	jns	51f
	addl	$7, %eax
51:	addq	%rax, %r9			/* the first one of the month */
	pushq	%r9
	movq	40(%rsp), %rax
	movl	48(%rsp), %ecx
	incl	%ecx
	cmpl	$12, %ecx
	jbe	52f
	movl	$1, %ecx
	incq	%rax
52:	movl	$1, %edx
	call	tm_days				/* where the next month starts */
	popq	%r9
	movl	44(%rsp), %ecx
53:	decl	%ecx
	je	6f
	leaq	7(%r9), %rdx
	cmpq	%rax, %rdx
	jge	6f
	movq	%rdx, %r9
	jmp	53b
6:	imulq	$86400, %r9, %r9
	movq	%r9, 40(%rsp)
	movl	$7200, %eax
	cmpb	$'/', (%rbx)
	jne	7f
	leaq	1(%rbx), %rsi
	call	tz_hms
	movq	%rsi, %rbx
7:	cltq
	addq	40(%rsp), %rax
	movslq	8(%rsp,%r12,4), %rcx		/* summer starts by the clock of winter, and ends by its own */
	subq	%rcx, %rax
	movq	%rax, 16(%rsp,%r12,8)
	incl	%r12d
	cmpl	$2, %r12d
	jb	3b
	movq	(%rsp), %rax
	movq	16(%rsp), %rcx
	movq	24(%rsp), %rdx
	cmpq	%rdx, %rcx
	jg	8f
	cmpq	%rcx, %rax
	jl	.Ltr_std
	cmpq	%rdx, %rax
	jge	.Ltr_std
	jmp	9f
8:	cmpq	%rdx, %rax			/* in the south summer has the end of the year inside */
	jl	9f
	cmpq	%rcx, %rax
	jl	.Ltr_std
9:	movl	12(%rsp), %eax
	movl	$1, %ecx
	leaq	tz_dst(%rip), %r8
	jmp	10f
.Ltr_std:
	movl	8(%rsp), %eax
	xorl	%ecx, %ecx
	leaq	tz_std(%rip), %r8
10:	addq	$56, %rsp
	popq	%r12
	popq	%rbx
	ret

/* ---- as text: where, room, shape, struct tm > rax how many, 0 when it does not fit ---------------------------------------- */
	FN	strftime
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	subq	$96, %rsp
	movq	%rdi, %rbx			/* rbx where, r12 the end, r13 the shape, r14 the date */
	movq	%rdi, 80(%rsp)
	leaq	(%rdi,%rsi), %r12
	movq	%rdx, %r13
	movq	%rcx, %r14
.Lsf_next:
	movzbl	(%r13), %eax
	incq	%r13
	testl	%eax, %eax
	je	.Lsf_end
	cmpl	$'%', %eax
	je	1f
.Lsf_ch: movb	%al, (%rsp)
	movb	$0, 1(%rsp)
	movq	%rsp, %rsi
	jmp	.Lsf_put
1:	xorl	%ebp, %ebp			/* %-d without the 0, %_d with a space */
2:	movzbl	(%r13), %eax
	incq	%r13
	cmpl	$'-', %eax
	jne	21f
	movl	$1, %ebp
	jmp	2b
21:	cmpl	$'_', %eax
	jne	22f
	movl	$2, %ebp
	jmp	2b
22:	cmpl	$'E', %eax
	je	2b
	cmpl	$'O', %eax
	je	2b
	leaq	sf_num(%rip), %rcx		/* numbers of two digits: letter, field, what is added */
3:	movzbl	(%rcx), %edx
	testl	%edx, %edx
	je	4f
	cmpl	%edx, %eax
	je	31f
	addq	$4, %rcx
	jmp	3b
31:	movzbl	1(%rcx), %edx
	movl	(%r14,%rdx), %eax
	movsbl	2(%rcx), %edx
	addl	%edx, %eax
	movl	$2, %edx
	jmp	.Lsf_dec
4:	leaq	sf_more(%rip), %rcx		/* those that are others together */
5:	movzbl	(%rcx), %edx
	testl	%edx, %edx
	je	6f
	cmpl	%edx, %eax
	je	51f
	addq	$32, %rcx
	jmp	5b
51:	leaq	1(%rcx), %rdx
	movq	%rsp, %rdi
	movl	$80, %esi
	movq	%r14, %rcx
	call	strftime
	movq	%rsp, %rsi
	jmp	.Lsf_put
6:	cmpl	$'Y', %eax
	jne	7f
	movl	20(%r14), %eax
	addl	$1900, %eax
	movl	$1, %edx
	jmp	.Lsf_dec
7:	cmpl	$'y', %eax
	je	71f
	cmpl	$'C', %eax
	jne	8f
71:	movl	%eax, %edi
	movl	20(%r14), %eax
	addl	$1900, %eax
	cltd
	movl	$100, %ecx
	idivl	%ecx
	cmpl	$'C', %edi
	je	72f
	movl	%edx, %eax
72:	movl	$2, %edx
	jmp	.Lsf_dec
8:	cmpl	$'j', %eax
	jne	9f
	movl	28(%r14), %eax
	incl	%eax
	movl	$3, %edx
	jmp	.Lsf_dec
9:	cmpl	$'I', %eax
	jne	10f
	movl	8(%r14), %eax
	xorl	%edx, %edx
	movl	$12, %ecx
	divl	%ecx
	movl	%edx, %eax
	testl	%eax, %eax
	cmovel	%ecx, %eax
	movl	$2, %edx
	jmp	.Lsf_dec
10:	cmpl	$'p', %eax
	je	101f
	cmpl	$'P', %eax
	jne	11f
101:	leaq	sf_am(%rip), %rsi
	cmpl	$'p', %eax
	je	102f
	addq	$6, %rsi
102:	cmpl	$12, 8(%r14)
	jl	.Lsf_put
	addq	$3, %rsi
	jmp	.Lsf_put
11:	leaq	sf_day(%rip), %rsi
	movl	24(%r14), %ecx
	cmpl	$'A', %eax
	je	.Lsf_name
	cmpl	$'a', %eax
	je	.Lsf_three
	leaq	sf_month(%rip), %rsi
	movl	16(%r14), %ecx
	cmpl	$'B', %eax
	je	.Lsf_name
	cmpl	$'b', %eax
	je	.Lsf_three
	cmpl	$'h', %eax
	je	.Lsf_three
	cmpl	$'n', %eax
	jne	12f
	movl	$10, %eax
	jmp	.Lsf_ch
12:	cmpl	$'t', %eax
	jne	13f
	movl	$9, %eax
	jmp	.Lsf_ch
13:	cmpl	$'Z', %eax
	jne	14f
	movq	48(%r14), %rsi
	testq	%rsi, %rsi
	jne	.Lsf_put
	leaq	sf_none(%rip), %rsi
	jmp	.Lsf_put
14:	cmpl	$'z', %eax
	jne	15f
	movl	40(%r14), %eax
	movb	$'+', (%rsp)
	testl	%eax, %eax
	jns	141f
	movb	$'-', (%rsp)
	negl	%eax
141:	xorl	%edx, %edx
	movl	$60, %ecx
	divl	%ecx
	xorl	%edx, %edx
	divl	%ecx
	leaq	pf_two(%rip), %rcx
	movzwl	(%rcx,%rax,2), %eax
	movw	%ax, 1(%rsp)
	movzwl	(%rcx,%rdx,2), %eax
	movw	%ax, 3(%rsp)
	movb	$0, 5(%rsp)
	movq	%rsp, %rsi
	jmp	.Lsf_put
15:	cmpl	$'s', %eax
	jne	16f
	movq	%r14, %rdi
	call	timegm
	subq	40(%r14), %rax
	movq	%rax, %rcx
	leaq	sf_ld(%rip), %rdx
	jmp	.Lsf_fmt
16:	cmpl	$'u', %eax
	jne	17f
	movl	24(%r14), %eax
	testl	%eax, %eax
	jne	161f
	movl	$7, %eax
161:	movl	$1, %edx
	jmp	.Lsf_dec
17:	cmpl	$'w', %eax
	jne	18f
	movl	24(%r14), %eax
	movl	$1, %edx
	jmp	.Lsf_dec
18:	movl	28(%r14), %ecx			/* U W: which week, from a Sunday or a Monday */
	addl	$7, %ecx
	movl	24(%r14), %edx
	cmpl	$'U', %eax
	je	19f
	cmpl	$'W', %eax
	jne	20f
	addl	$6, %edx
	cmpl	$7, %edx
	jb	19f
	subl	$7, %edx
19:	subl	%edx, %ecx
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$7, %ecx
	divl	%ecx
	movl	$2, %edx
	jmp	.Lsf_dec
20:	cmpl	$'V', %eax
	je	.Lsf_iso
	cmpl	$'G', %eax
	je	.Lsf_iso
	cmpl	$'g', %eax
	je	.Lsf_iso
	cmpl	$'%', %eax
	je	.Lsf_ch
	testl	%eax, %eax
	je	.Lsf_end
	jmp	.Lsf_ch
.Lsf_iso:				/* the week of the Thursday that is near */
	movl	%eax, %ebp
	movl	24(%r14), %ecx
	addl	$6, %ecx
	cmpl	$7, %ecx
	jb	1f
	subl	$7, %ecx			/* 0 is Monday */
1:	movslq	20(%r14), %rax
	addq	$1900, %rax
	movl	28(%r14), %edx
	subl	%ecx, %edx
	addl	$3, %edx			/* the day of the year of its Thursday */
	movl	$1, %ecx
	incl	%edx
	call	tm_days
	call	tm_date
	movq	%rax, 88(%rsp)
	pushq	%rax
	call	tm_days
	xchgq	(%rsp), %rax
	movl	$1, %ecx
	movl	$1, %edx
	call	tm_days
	popq	%rcx
	subq	%rax, %rcx
	movl	%ecx, %eax
	xorl	%edx, %edx
	movl	$7, %ecx
	divl	%ecx
	incl	%eax
	movl	$2, %edx
	movl	%ebp, %ecx
	xorl	%ebp, %ebp
	cmpl	$'V', %ecx
	je	.Lsf_dec
	movq	88(%rsp), %rax
	movl	$1, %edx
	cmpl	$'G', %ecx
	je	.Lsf_dec
	xorl	%edx, %edx
	movl	$100, %ecx
	divl	%ecx
	movl	%edx, %eax
	movl	$2, %edx
.Lsf_dec:				/* eax with edx digits at least */
	movl	%eax, %r8d
	movl	%edx, %ecx
	leaq	sf_zero(%rip), %rdx
	testl	%ebp, %ebp
	je	1f
	leaq	sf_space(%rip), %rdx
	cmpl	$1, %ebp
	jne	1f
	movl	$1, %ecx
1:	movslq	%ecx, %rcx
.Lsf_fmt:
	movq	%rsp, %rdi
	movl	$80, %esi
	xorl	%eax, %eax
	call	snprintf
	movq	%rsp, %rsi
	jmp	.Lsf_put
.Lsf_three:
	cmpl	$11, %ecx
	ja	.Lsf_q
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rsi,%rcx,2), %rsi
	movl	(%rsi), %eax
	andl	$0xffffff, %eax
	movl	%eax, (%rsp)
	movq	%rsp, %rsi
	jmp	.Lsf_put
.Lsf_name:
	cmpl	$11, %ecx
	ja	.Lsf_q
	leaq	(%rcx,%rcx,4), %rcx
	leaq	(%rsi,%rcx,2), %rsi
	jmp	.Lsf_put
.Lsf_q:	leaq	sf_q(%rip), %rsi
.Lsf_put:
	movzbl	(%rsi), %eax
	incq	%rsi
	testl	%eax, %eax
	je	.Lsf_next
	cmpq	%r12, %rbx
	jae	.Lsf_no
	movb	%al, (%rbx)
	incq	%rbx
	jmp	.Lsf_put
.Lsf_no: xorl	%eax, %eax
	jmp	.Lsf_out
.Lsf_end:
	cmpq	%r12, %rbx
	jae	.Lsf_no
	movb	$0, (%rbx)
	movq	%rbx, %rax
	subq	80(%rsp), %rax
.Lsf_out:
	addq	$96, %rsp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.section .rodata
tz_env:	.string	"TZ"
tz_path: .string "/etc/localtime"
tz_dir:	.string	"/usr/share/zoneinfo/%s"
tz_utc:	.string	"UTC"
tz_gmt:	.string	"GMT"
tz_usual: .string ",M3.2.0,M11.1.0"
sf_num:	.byte	'd', 12, 0, 0, 'm', 16, 1, 0, 'H', 8, 0, 0, 'M', 4, 0, 0, 'S', 0, 0, 0, 0
	.balign	32
sf_more:
	.string	"F%Y-%m-%d"
	.balign	32
	.string	"T%H:%M:%S"
	.balign	32
	.string	"R%H:%M"
	.balign	32
	.string	"D%m/%d/%y"
	.balign	32
	.string	"x%m/%d/%y"
	.balign	32
	.string	"X%H:%M:%S"
	.balign	32
	.string	"r%I:%M:%S %p"
	.balign	32
	.string	"c%a %b %_d %H:%M:%S %Y"
	.balign	32
	.string	"e%_d"
	.balign	32
	.string	"k%_H"
	.balign	32
	.string	"l%_I"
	.balign	32
	.byte	0
sf_am:	.ascii	"AM\0PM\0am\0pm\0"
sf_day:	.ascii	"Sunday\0\0\0\0Monday\0\0\0\0Tuesday\0\0\0Wednesday\0Thursday\0\0Friday\0\0\0\0Saturday\0\0"
sf_month: .ascii "January\0\0\0February\0\0March\0\0\0\0\0April\0\0\0\0\0May\0\0\0\0\0\0\0June\0\0\0\0\0\0July\0\0\0\0\0\0August\0\0\0\0September\0October\0\0\0November\0\0December\0\0"
sf_none: .string ""
sf_q:	.string	"?"
sf_zero: .string "%0*d"
sf_space: .string "%*d"
sf_ld:	.string	"%ld"
