/* The start of the program, the calls to the system, processes, signals and the environment.
 * Linux x86-64: number in eax, arguments in rdi rsi rdx r10 r8 r9; an answer from -4095 to -1 is an error.
 */
	.section .note.GNU-stack,"",@progbits
	.data
	.globl	__data_start
	.balign	16
__data_start: .quad	0				/* this file goes first: here the variables start (image.S) */
	/* those of these files are together, from core_data to core_data_end and from core_bss to core_bss_end: an image has not them */
	.globl	core_data, core_bss
	.section .data.core,"aw"
	.balign	16
core_data:
	.section .bss.core,"aw",@nobits
	.balign	16
core_bss:
	.globl	errno, environ, env_own
errno:	.skip	8
environ: .skip	8
at_exit: .skip	8
env_own: .skip	8				/* our copy of the list, once somebody changed it */
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

	FN	_start
	xorl	%ebp, %ebp
	movq	(%rsp), %rbx			/* how many arguments */
	leaq	8(%rsp), %r12			/* they */
	leaq	8(%r12,%rbx,8), %r13		/* the environment */
	andq	$-16, %rsp
	movq	%r13, environ(%rip)
	call	out_begin
	movq	$__init_array_start, %r14
1:	cmpq	$__init_array_end, %r14
	jae	2f
	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	*(%r14)
	addq	$8, %r14
	jmp	1b
2:	movl	%ebx, %edi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	main
	movl	%eax, %edi
	FN	exit
	pushq	%rdi
	movq	at_exit(%rip), %rax		/* one is enough: the report of the profiler */
	testq	%rax, %rax
	je	1f
	movq	$0, at_exit(%rip)
	call	*%rax
1:	xorl	%edi, %edi
	call	fflush
	popq	%rdi
	FN	_exit
	movl	$231, %eax
	syscall
	hlt

	FN	atexit
	movq	%rdi, at_exit(%rip)
	xorl	%eax, %eax
	ret

	.macro	SYS name, number
	.globl	\name
	.type	\name, @function
	.balign	16
\name:	movl	$\number, %eax
	jmp	sys_go
	.endm
	.balign	16
sys_go:	movq	%rcx, %r10
	syscall
	cmpq	$-4096, %rax
	ja	sys_bad
	ret
sys_bad: negl	%eax
	movl	%eax, errno(%rip)
	movq	$-1, %rax
	ret
	FN	syscall
	movq	%rdi, %rax
	movq	%rsi, %rdi
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	movq	%r8, %r10
	movq	%r9, %r8
	movq	8(%rsp), %r9
	syscall
	cmpq	$-4096, %rax
	ja	sys_bad
	ret
	SYS	read, 0
	SYS	write, 1
	SYS	open, 2
	SYS	close, 3
	SYS	stat, 4
	SYS	fstat, 5
	SYS	lstat, 6
	SYS	poll, 7
	SYS	lseek, 8
	SYS	mmap, 9
	SYS	mprotect, 10
	SYS	munmap, 11
	SYS	ioctl, 16
	SYS	pread, 17
	SYS	pwrite, 18
	SYS	readv, 19
	SYS	writev, 20
	SYS	access, 21
	SYS	pipe, 22
	SYS	mremap, 25
	SYS	msync, 26
	SYS	madvise, 28
	SYS	dup, 32
	SYS	dup2, 33
	SYS	nanosleep, 35
	SYS	alarm, 37
	SYS	setitimer, 38
	SYS	getpid, 39
	SYS	sendfile, 40
	SYS	socket, 41
	SYS	connect, 42
	SYS	accept, 43
	SYS	sendto, 44
	SYS	recvfrom, 45
	SYS	sendmsg, 46
	SYS	recvmsg, 47
	SYS	shutdown, 48
	SYS	bind, 49
	SYS	listen, 50
	SYS	getsockname, 51
	SYS	getpeername, 52
	SYS	socketpair, 53
	SYS	setsockopt, 54
	SYS	getsockopt, 55
	SYS	fork, 57
	SYS	execve, 59
	SYS	wait4, 61
	SYS	kill, 62
	SYS	uname, 63
	SYS	fcntl, 72
	SYS	flock, 73
	SYS	fsync, 74
	SYS	fdatasync, 75
	SYS	truncate, 76
	SYS	ftruncate, 77
	SYS	chdir, 80
	SYS	fchdir, 81
	SYS	rename, 82
	SYS	mkdir, 83
	SYS	rmdir, 84
	SYS	link, 86
	SYS	unlink, 87
	SYS	symlink, 88
	SYS	readlink, 89
	SYS	chmod, 90
	SYS	fchmod, 91
	SYS	chown, 92
	SYS	umask, 95
	SYS	gettimeofday, 96
	SYS	getrlimit, 97
	SYS	getrusage, 98
	SYS	sysinfo, 99
	SYS	getuid, 102
	SYS	getgid, 104
	SYS	geteuid, 107
	SYS	getegid, 108
	SYS	setpgid, 109
	SYS	getppid, 110
	SYS	setsid, 112
	SYS	getpgid, 121
	SYS	sigaltstack, 131
	SYS	prctl, 157
	SYS	setrlimit, 160
	SYS	chroot, 161
	SYS	mount, 165
	SYS	umount2, 166
	SYS	gettid, 186
	SYS	time, 201
	SYS	getdents64, 217
	SYS	clock_gettime, 228
	SYS	clock_nanosleep, 230
	SYS	epoll_wait, 232
	SYS	epoll_ctl, 233
	SYS	openat, 257
	SYS	mkdirat, 258
	SYS	fstatat, 262
	SYS	unlinkat, 263
	SYS	readlinkat, 267
	SYS	unshare, 272
	SYS	utimensat, 280
	SYS	accept4, 288
	SYS	epoll_create1, 291
	SYS	pipe2, 293
	SYS	getrandom, 318
	SYS	memfd_create, 319
	SYS	copy_file_range, 326
	SYS	statx, 332
	FN	send
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	sendto
	FN	recv
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	jmp	recvfrom
	FN	futimens
	movq	%rsi, %rdx
	xorl	%esi, %esi
	xorl	%ecx, %ecx
	jmp	utimensat
	FN	waitpid
	xorl	%ecx, %ecx
	jmp	wait4
	FN	wait
	movq	%rdi, %rsi
	movl	$-1, %edi
	xorl	%edx, %edx
	xorl	%ecx, %ecx
	jmp	wait4
	FN	vfork					/* the one it makes uses our stack: the place to come back to stays in a register */
	popq	%rdx
	movl	$58, %eax
	syscall
	pushq	%rdx
	cmpq	$-4096, %rax
	ja	sys_bad
	ret
	FN	getcwd
	pushq	%rdi
	movl	$79, %eax
	syscall
	popq	%rdi
	testq	%rax, %rax
	js	1f
	movq	%rdi, %rax
	ret
1:	negl	%eax
	movl	%eax, errno(%rip)
	xorl	%eax, %eax
	ret
	FN	getentropy
	xorl	%edx, %edx
	call	getrandom
	sarq	$63, %rax
	ret
	FN	usleep
	subq	$24, %rsp
	movl	%edi, %eax
	xorl	%edx, %edx
	movl	$1000000, %ecx
	divl	%ecx
	imulq	$1000, %rdx, %rdx
	movq	%rax, (%rsp)
	movq	%rdx, 8(%rsp)
	jmp	1f
	FN	sleep
	subq	$24, %rsp
	movl	%edi, %eax
	movq	%rax, (%rsp)
	movq	$0, 8(%rsp)
1:	movq	%rsp, %rdi
	xorl	%esi, %esi
	call	nanosleep
	addq	$24, %rsp
	ret
	FN	isatty
	subq	$72, %rsp
	movq	%rsp, %rdx
	movl	$0x5401, %esi			/* TCGETS */
	call	ioctl
	incl	%eax				/* 0 is yes, -1 no */
	addq	$72, %rsp
	ret
	FN	__errno_location
	leaq	errno(%rip), %rax
	ret
	FN	getpagesize
	movl	$4096, %eax
	ret
	FN	sysconf				/* 30 bytes of a page, 83 84 processors; nothing else */
	cmpl	$30, %edi
	je	getpagesize
	cmpl	$83, %edi
	je	1f
	cmpl	$84, %edi
	je	1f
	movl	$22, errno(%rip)
	movq	$-1, %rax
	ret
1:	subq	$136, %rsp
	movl	$204, %eax			/* sched_getaffinity */
	xorl	%edi, %edi
	movl	$128, %esi
	movq	%rsp, %rdx
	syscall
	xorl	%ecx, %ecx
	testq	%rax, %rax
	jle	3f
2:	subq	$8, %rax
	movq	(%rsp,%rax), %rdx
21:	testq	%rdx, %rdx
	je	22f
	leaq	-1(%rdx), %rsi
	andq	%rsi, %rdx
	incl	%ecx
	jmp	21b
22:	testq	%rax, %rax
	jne	2b
3:	movl	$1, %eax
	cmpl	%eax, %ecx
	cmovgl	%ecx, %eax
	addq	$136, %rsp
	ret

/* ---- signals: the block that C uses: 0 who  8 which ones wait (128)  136 flags */
	FN	sigaction
	subq	$72, %rsp
	xorl	%eax, %eax
	movq	%rdx, %r8
	testq	%rsi, %rsi
	je	1f
	movq	(%rsi), %rax
	movq	%rax, (%rsp)
	movl	136(%rsi), %eax
	orl	$0x04000000, %eax		/* how it comes back */
	movq	%rax, 8(%rsp)
	leaq	sig_back(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	8(%rsi), %rax
	movq	%rax, 24(%rsp)
	movq	%rsp, %rsi
1:	testq	%rdx, %rdx
	je	2f
	leaq	32(%rsp), %rdx
2:	movl	$8, %r10d
	movl	$13, %eax
	syscall
	cmpq	$-4096, %rax
	ja	4f
	testq	%r8, %r8
	je	3f
	movq	32(%rsp), %rax
	movq	%rax, (%r8)
	movq	56(%rsp), %rax
	movq	%rax, 8(%r8)
	movl	40(%rsp), %eax
	movl	%eax, 136(%r8)
3:	xorl	%eax, %eax
	addq	$72, %rsp
	ret
4:	addq	$72, %rsp
	jmp	sys_bad
sig_back:
	movl	$15, %eax
	syscall
	FN	signal
	subq	$312, %rsp
	movq	%rsi, (%rsp)
	movq	$0, 8(%rsp)
	movl	$0x10000000, 136(%rsp)		/* a call that it cuts goes on */
	movq	%rsp, %rsi
	leaq	152(%rsp), %rdx
	call	sigaction
	testl	%eax, %eax
	movq	$-1, %rax
	jne	1f
	movq	152(%rsp), %rax
1:	addq	$312, %rsp
	ret
	FN	sigprocmask
	movl	$8, %ecx
	movl	$14, %eax
	jmp	sys_go
	FN	raise
	pushq	%rdi
	call	getpid
	movl	%eax, %edi
	popq	%rsi
	jmp	kill
	FN	abort
	movl	$6, %edi
	xorl	%esi, %esi
	call	signal
	movl	$6, %edi
	call	raise
	movl	$127, %edi
	jmp	_exit

	FN	setjmp
	movq	%rbx, (%rdi)
	movq	%rbp, 8(%rdi)
	movq	%r12, 16(%rdi)
	movq	%r13, 24(%rdi)
	movq	%r14, 32(%rdi)
	movq	%r15, 40(%rdi)
	leaq	8(%rsp), %rax
	movq	%rax, 48(%rdi)
	movq	(%rsp), %rax
	movq	%rax, 56(%rdi)
	xorl	%eax, %eax
	ret
	FN	longjmp
	movl	%esi, %eax
	testl	%eax, %eax
	jne	1f
	incl	%eax
1:	movq	(%rdi), %rbx
	movq	8(%rdi), %rbp
	movq	16(%rdi), %r12
	movq	24(%rdi), %r13
	movq	32(%rdi), %r14
	movq	40(%rdi), %r15
	movq	48(%rdi), %rsp
	jmp	*56(%rdi)

/* ---- the environment --------------------------------------------------------------------------------------------- */

/* rdi a name, or name=value > rax where it is in the list, 0 when it is not; rdx after its = */
	.type	env_at, @function
env_at:
	movq	environ(%rip), %rax
	testq	%rax, %rax
	je	4f
1:	movq	(%rax), %rdx
	testq	%rdx, %rdx
	je	4f
	movq	%rdi, %rsi
2:	movzbl	(%rsi), %ecx
	testl	%ecx, %ecx
	je	3f
	cmpl	$'=', %ecx
	je	3f
	cmpb	(%rdx), %cl
	jne	31f
	incq	%rsi
	incq	%rdx
	jmp	2b
3:	cmpb	$'=', (%rdx)
	jne	31f
	incq	%rdx
	ret
31:	addq	$8, %rax
	jmp	1b
4:	xorl	%eax, %eax
	ret
	FN	getenv
	call	env_at
	testq	%rax, %rax
	je	1f
	movq	%rdx, %rax
1:	ret
	FN	putenv				/* name=value: the text itself goes to the list */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	call	env_at
	testq	%rax, %rax
	jne	3f
	movq	environ(%rip), %r12
	xorl	%r13d, %r13d
1:	cmpq	$0, (%r12,%r13,8)
	je	2f
	incq	%r13
	jmp	1b
2:	leaq	16(,%r13,8), %rdi
	call	malloc
	testq	%rax, %rax
	je	4f
	movq	%rax, %rdi
	movq	%r12, %rsi
	leaq	(,%r13,8), %rdx
	call	memcpy
	movq	$0, 8(%rax,%r13,8)
	movq	%rax, environ(%rip)
	movq	env_own(%rip), %rdi
	movq	%rax, env_own(%rip)
	leaq	(%rax,%r13,8), %r12
	call	free
	movq	%r12, %rax
3:	movq	%rbx, (%rax)
	xorl	%eax, %eax
	jmp	5f
4:	movl	$-1, %eax
5:	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	FN	setenv				/* rdi name  rsi value  edx 0: only when there is none */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rdi, %rbx
	movq	%rsi, %r12
	testl	%edx, %edx
	jne	1f
	call	env_at
	testq	%rax, %rax
	jne	2f
1:	movq	%rbx, %rdi
	call	strlen
	movq	%rax, %r13
	movq	%r12, %rdi
	call	strlen
	leaq	2(%rax,%r13), %rdi
	call	malloc
	testq	%rax, %rax
	je	4b
	movq	%rax, %r13
	movq	%rax, %rdi
	movq	%rbx, %rsi
	call	stpcpy
	movb	$'=', (%rax)
	leaq	1(%rax), %rdi
	movq	%r12, %rsi
	call	strcpy
	movq	%r13, %rdi
	call	putenv
	jmp	5b
2:	xorl	%eax, %eax
	jmp	5b
	FN	unsetenv
	call	env_at
	testq	%rax, %rax
	je	2f
1:	movq	8(%rax), %rcx
	movq	%rcx, (%rax)
	addq	$8, %rax
	testq	%rcx, %rcx
	jne	1b
2:	xorl	%eax, %eax
	ret

/* ---- other programs ---------------------------------------------------------------------------------------------- */

	FN	execv
	movq	environ(%rip), %rdx
	jmp	execve
	FN	execl				/* path, arguments one by one, 0 */
	popq	%rax
	pushq	%r9
	pushq	%r8
	pushq	%rcx
	pushq	%rdx
	pushq	%rsi
	movq	%rsp, %rsi
	pushq	%rax
	movq	environ(%rip), %rdx
	call	execve
	popq	%rcx
	addq	$40, %rsp
	pushq	%rcx
	ret
	FN	execvp
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$4232, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$'/', %esi
	call	strchr
	testq	%rax, %rax
	je	1f
	movq	%rbx, %rdi
	movq	%r12, %rsi
	call	execv
	jmp	9f
1:	leaq	env_path(%rip), %rdi
	call	getenv
	testq	%rax, %rax
	jne	2f
	leaq	env_usual(%rip), %rax
2:	movq	%rax, %r13
	movl	$2, -4240(%rbp)			/* what to say in the end: it is not there, or it may not */
3:	movq	%r13, %rdi
	movl	$':', %esi
	call	strchrnul
	movq	%rax, %rdx
	subq	%r13, %rdx			/* the folder */
	movq	%rbx, %rdi
	pushq	%rax
	pushq	%rdx
	call	strlen
	popq	%rdx
	leaq	(%rax,%rdx), %rcx
	cmpq	$4000, %rcx
	jae	5f
	leaq	-4220(%rbp), %rdi
	movq	%r13, %rsi
	call	memcpy
	movq	(%rsp), %rax
	subq	%r13, %rax
	leaq	-4220(%rbp,%rax), %rdi
	testq	%rax, %rax
	je	4f
	movb	$'/', (%rdi)
	incq	%rdi
4:	movq	%rbx, %rsi
	call	strcpy
	leaq	-4220(%rbp), %rdi
	movq	%r12, %rsi
	call	execv
	movl	errno(%rip), %eax
	cmpl	$13, %eax
	jne	5f
	movl	%eax, -4240(%rbp)
5:	popq	%rax
	leaq	1(%rax), %r13
	cmpb	$0, (%rax)
	jne	3b
	movl	-4240(%rbp), %eax
	movl	%eax, errno(%rip)
	movq	$-1, %rax
9:	leaq	-24(%rbp), %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	popq	%rbp
	ret
	.section .rodata
env_path: .string "PATH"
env_usual: .string "/bin:/usr/bin"
sh_path: .string "/bin/sh"
sh_name: .string "sh"
sh_c:	.string	"-c"
	.text
/* the shell with the text rdi, in the place of this process. A text that begins with a byte 1 or 2 (it does not say what goes wrong) is of a program of ours,
 * `tools/x.lyn and what it gets`: this same Lyn runs it, and nobody else is asked */
sh_go:	cmpb	$2, (%rdi)
	ja	sh_true
	pushq	%rbp
	movq	%rsp, %rbp
	pushq	%rbx
	pushq	%r12
	subq	$4096+64, %rsp
	leaq	1(%rdi), %rbx
	cmpb	$2, (%rdi)
	jne	1f
	leaq	sh_null(%rip), %rdi
	movl	$1, %esi
	call	open
	movl	%eax, %edi
	movl	$2, %esi
	call	dup2
1:	movq	%rbx, %rdi
	movl	$' ', %esi
	call	strchrnul
	movq	%rax, %r12
	call	lyn_root
	movq	%rax, %rcx
	leaq	64(%rsp), %rdi
	movl	$4096, %esi
	leaq	sh_tool(%rip), %rdx
	movl	%r12d, %r8d
	subl	%ebx, %r8d
	movq	%rbx, %r9
	xorl	%eax, %eax
	call	snprintf
	cmpb	$0, (%r12)
	je	2f
	incq	%r12
2:	leaq	sh_self(%rip), %rdi
	movq	%rdi, (%rsp)
	leaq	sh_eval(%rip), %rax
	movq	%rax, 8(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 16(%rsp)
	movq	%r12, 24(%rsp)
	movq	$0, 32(%rsp)
	movq	%rsp, %rsi
	call	execv
	movl	$127, %edi
	jmp	_exit
	.section .rodata
sh_null: .string "/dev/null"
sh_self: .string "/proc/self/exe"
sh_eval: .string "--eval"
sh_tool: .string "%s/%.*s"
	.text
sh_true: subq	$8, %rsp
	movq	%rdi, %rcx
	leaq	sh_path(%rip), %rdi
	leaq	sh_name(%rip), %rsi
	leaq	sh_c(%rip), %rdx
	xorl	%r8d, %r8d
	call	execl
	movl	$127, %edi
	jmp	_exit
	FN	system
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	movq	%rdi, %rbx
	call	fork
	movl	%eax, %r12d
	testl	%eax, %eax
	js	9f
	jne	1f
	movq	%rbx, %rdi
	jmp	sh_go
1:	movl	%r12d, %edi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	waitpid
	testl	%eax, %eax
	jns	2f
	cmpl	$4, errno(%rip)
	je	1b
	jmp	9f
2:	movl	(%rsp), %eax
	jmp	10f
9:	movl	$-1, %eax
10:	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	ret
	FN	popen				/* what to run; r: to read what it says, w: to write to it */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$16, %rsp
	movq	%rdi, %rbx
	xorl	%r12d, %r12d			/* which end is ours */
	cmpb	$'w', (%rsi)
	sete	%r12b
	movq	%rsp, %rdi
	movl	$0x80000, %esi
	call	pipe2
	testl	%eax, %eax
	js	8f
	call	fork
	testl	%eax, %eax
	js	7f
	jne	1f
	xorl	$1, %r12d			/* the other end is its output, or its input */
	movl	(%rsp,%r12,4), %edi
	movl	%r12d, %esi
	cmpl	%edi, %esi
	jne	2f
	movl	$2, %esi
	xorl	%edx, %edx
	call	fcntl				/* already in its place: it stays open */
	jmp	3f
2:	call	dup2
3:	movq	%rbx, %rdi
	jmp	sh_go
1:	movl	%eax, %r13d
	movl	%r12d, %ecx
	xorl	$1, %ecx
	movl	(%rsp,%rcx,4), %edi
	call	close
	movl	(%rsp,%r12,4), %edi
	leal	1(%r12), %esi			/* 1 it is read, 2 it is written */
	call	out_new
	movl	%r13d, 40(%rax)
	jmp	9f
7:	movl	(%rsp), %edi
	call	close
	movl	4(%rsp), %edi
	call	close
8:	xorl	%eax, %eax
9:	addq	$16, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
	FN	pclose
	pushq	%rbx
	subq	$16, %rsp
	movl	40(%rdi), %ebx
	call	fclose
1:	movl	%ebx, %edi
	movq	%rsp, %rsi
	xorl	%edx, %edx
	call	waitpid
	testl	%eax, %eax
	jns	2f
	cmpl	$4, errno(%rip)
	je	1b
	movl	$-1, (%rsp)
2:	movl	(%rsp), %eax
	addq	$16, %rsp
	popq	%rbx
	ret

/* ---- Windows: its DLLs (win.S). Nobody has these numbers in Linux: 0 ------------------------------------------------------ */
	.globl	ui_call, ui_dll, ui_events, ui_proc, ui_window
ui_call: movl	$5000, %eax
	jmp	1f
ui_dll:	movl	$5001, %eax
	jmp	1f
ui_events: movl	$5002, %eax
	jmp	1f
ui_proc: movl	$5003, %eax
	jmp	1f
ui_window: movl	$5004, %eax
1:	syscall
	cmpq	$-38, %rax
	jne	2f
	xorl	%eax, %eax
2:	ret

/* ---- a terminal of our own ------------------------------------------------------------------------------------------ */
	FN	posix_openpt
	movl	%edi, %esi
	leaq	pt_mx(%rip), %rdi
	jmp	open
	FN	grantpt
	xorl	%eax, %eax
	ret
	FN	unlockpt
	pushq	$0
	movl	$0x40045431, %esi
	movq	%rsp, %rdx
	call	ioctl
	popq	%rdx
	ret
	FN	ptsname
	subq	$24, %rsp
	movl	$0x80045430, %esi
	movq	%rsp, %rdx
	call	ioctl
	testl	%eax, %eax
	jne	1f
	leaq	pt_name(%rip), %rdi
	movl	$32, %esi
	leaq	pt_shape(%rip), %rdx
	movl	(%rsp), %ecx
	xorl	%eax, %eax
	call	snprintf
	leaq	pt_name(%rip), %rax
	addq	$24, %rsp
	ret
1:	xorl	%eax, %eax
	addq	$24, %rsp
	ret
	.section .rodata
pt_mx:	.string	"/dev/ptmx"
pt_shape: .string "/dev/pts/%d"
	.section .bss.core,"aw",@nobits
pt_name: .skip	32
/* rooms where the collector finds nothing begin here (.bss.zz); the first file has to say it */
	.pushsection .bss.zz,"aw",@nobits
	.globl	no_roots
no_roots:
	.popsection
