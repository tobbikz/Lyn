/* Windows: the same program, and here what it asks of the system. The other files are written for Linux, where a call to the system is `syscall` with a number
 * in rax and what it needs in rdi rsi rdx r10 r8 r9. For Windows our assembler (std/x86.lyn) writes `call win_sys` in its place, and this file does that call
 * with what Windows has. The only thing that is asked for by name is kernel32.dll, ws2_32.dll and advapi32.dll: they are the door of the system, as `syscall`
 * is the one of Linux; Windows has no other that stays the same from one version to the next.
 *
 * Paths: `/c/Users/me` is C:\Users\me, as Lyn has always written them, with `/` first when they are whole; C:\Users\me is good too. /dev/null is NUL, /tmp is
 * the folder for that of the user, and /proc/self/exe says where this program is.
 *
 * A place in memory of many MB is only told to the system, and each part of it is asked for when somebody goes there for the first time (win_trap): Linux does
 * that by itself.
 *
 * Windows has no fork: here the one that would be the new process goes on in this one, until it becomes another program (exec) or ends; then everything that is
 * of its kind (its stack, its files, its environment, its folder) is put as it was, and the first one goes on (w_fork). So who only prepares another program,
 * or does its work and ends, needs no change. One that has to live beside us does not work: std/tls.lyn asks for that.
 *
 * Not here yet: other terminals. They say ENOSYS (38).
 */
	.section .note.GNU-stack,"",@progbits
	.set	IB, 0x400000			/* where the program is: Windows counts from there */
	.set	WFDS, 256
	.set	WFD, 1088			/* a file: 0 its handle  8 kind (0 free 1 file 2 folder 3 console 4 pipe 5 socket)  12 flags (1024: at its end)  16 the search of a folder
						 * 24 its state (0 not begun 1 one waits 2 over)  28 how many went  36 who opened it: how deep in w_fork  64 the path (1024) */
	.set	WREG, 64			/* places of memory: 0 from  8 to */
	.macro	WNAME name, text
	.section .rodata
	.balign	2
wn_\name: .short 0
	.string	"\text"
	.section .data
	.globl	wi_\name
wi_\name: .quad	wn_\name-IB
	.endm
	.macro	WCALL name
	call	*wi_\name(%rip)
	.endm
	.section .data
	.balign	16
	.globl	win_imports
win_imports:
	.long	0, 0, 0, wd_kernel-IB, wk_first-IB
	.long	0, 0, 0, wd_adv-IB, wa_first-IB
	.long	0, 0, 0, 0, 0
	.section .rodata
wd_kernel: .string "kernel32.dll"
wd_adv:	.string	"advapi32.dll"
	.section .data
	.balign	8
wk_first:
	WNAME	std, GetStdHandle
	WNAME	cmd, GetCommandLineW
	WNAME	envs, GetEnvironmentStringsW
	WNAME	wide, MultiByteToWideChar
	WNAME	utf8, WideCharToMultiByte
	WNAME	exit, ExitProcess
	WNAME	alloc, VirtualAlloc
	WNAME	free, VirtualFree
	WNAME	prot, VirtualProtect
	WNAME	query, VirtualQuery
	WNAME	veh, AddVectoredExceptionHandler
	WNAME	read, ReadFile
	WNAME	write, WriteFile
	WNAME	create, CreateFileW
	WNAME	close, CloseHandle
	WNAME	error, GetLastError
	WNAME	type, GetFileType
	WNAME	info, GetFileInformationByHandle
	WNAME	seek, SetFilePointerEx
	WNAME	cut, SetEndOfFile
	WNAME	flush, FlushFileBuffers
	WNAME	delete, DeleteFileW
	WNAME	rmdir, RemoveDirectoryW
	WNAME	mkdir, CreateDirectoryW
	WNAME	move, MoveFileExW
	WNAME	attr, GetFileAttributesW
	WNAME	setattr, SetFileAttributesW
	WNAME	cwd, GetCurrentDirectoryW
	WNAME	chdir, SetCurrentDirectoryW
	WNAME	self, GetModuleFileNameW
	WNAME	first, FindFirstFileW
	WNAME	next, FindNextFileW
	WNAME	fclose, FindClose
	WNAME	now, GetSystemTimeAsFileTime
	WNAME	count, QueryPerformanceCounter
	WNAME	freq, QueryPerformanceFrequency
	WNAME	sleep, Sleep
	WNAME	pid, GetCurrentProcessId
	WNAME	sys, GetSystemInfo
	WNAME	cmode, GetConsoleMode
	WNAME	csize, GetConsoleScreenBufferInfo
	WNAME	cpage, SetConsoleOutputCP
	WNAME	temp, GetTempPathW
	WNAME	times, SetFileTime
	WNAME	dup, DuplicateHandle
	WNAME	link, CreateHardLinkW
	WNAME	start, CreateProcessW
	WNAME	wait, WaitForSingleObject
	WNAME	waits, WaitForMultipleObjects
	WNAME	code, GetExitCodeProcess
	WNAME	kill, TerminateProcess
	WNAME	pipe, CreatePipe
	WNAME	peek, PeekNamedPipe
	WNAME	sysdir, GetSystemDirectoryW
	WNAME	final, GetFinalPathNameByHandleW
	WNAME	load, LoadLibraryA
	WNAME	hinfo, SetHandleInformation
	WNAME	proc, GetProcAddress
	.section .data
	.quad	0
wa_first:
	WNAME	rand, SystemFunction036
	.section .data
	.quad	0
	.section .bss.core,"aw",@nobits
	.balign	16
w_fd:	.skip	WFDS*WFD
w_reg:	.skip	16*WREG
w_regn:	.skip	8
w_brk0:	.skip	8				/* the memory that grows (brk): from, to */
w_brk:	.skip	8
w_sig:	.skip	8*32				/* who wants to know of each signal */
w_alt:	.skip	8				/* where its stack ends */
w_freq:	.skip	8
w_path:	.skip	8192				/* a path as Windows wants it, and another one */
w_path2: .skip	8192
w_text:	.skip	8192
w_find:	.skip	640
w_utf:	.skip	32768*4
	.set	WKIDS, 256
w_kid:	.skip	32*WKIDS			/* 0 its handle  8 its number (0 free)  12 1 it has ended  16 how */
w_fake:	.skip	8
w_deep:	.skip	8				/* how many of w_fork are inside of each other */
w_ctx:	.skip	8*16
w_top:	.skip	8				/* where our stack begins */
w_envs:	.skip	8*8192*2
w_envk:	.skip	8
w_cmd:	.skip	65536
w_block: .skip	262144
w_dirs:	.skip	8192*16
w_memn:	.skip	8
	.text

/* ---- the beginning: what a program of Linux finds in its stack is put there -------------------------------------------------------------------- */
	.globl	win_start
win_start:
	subq	$72, %rsp
	xorl	%ecx, %ecx
	WCALL	freq_none
win_go:
	leaq	w_freq(%rip), %rcx
	WCALL	freq
	movl	$1, %ecx
	leaq	win_trap(%rip), %rdx
	WCALL	veh
	movl	$65001, %ecx
	WCALL	cpage
	leaq	w_fd(%rip), %rbx		/* 0 1 2 */
	xorl	%esi, %esi
1:	leal	-10(%rsi,%rsi), %ecx
	subl	%esi, %ecx
	leal	-10(%rsi), %eax			/* -10 -11 -12 */
	subl	%esi, %eax
	subl	%esi, %eax
	movl	%eax, %ecx
	WCALL	std
	movq	%rax, (%rbx)
	leaq	1(%rax), %rcx
	cmpq	$1, %rcx
	jbe	2f
	movq	%rax, %rcx
	call	win_kind
	movl	%eax, 8(%rbx)
2:	addq	$WFD, %rbx
	incl	%esi
	cmpl	$3, %esi
	jb	1b
	/* the arguments: r12 the table, r13 how many, r14 where the next letter goes */
	movl	$1<<20, %edi
	call	win_room
	movq	%rax, %r12
	movl	$1<<20, %edi
	call	win_room
	movq	%rax, %r14
	xorl	%r13d, %r13d
	WCALL	cmd
	movq	%rax, %rbx
.Lws_arg:
	movzwl	(%rbx), %eax
	cmpl	$' ', %eax
	je	1f
	cmpl	$9, %eax
	jne	2f
1:	addq	$2, %rbx
	jmp	.Lws_arg
2:	testl	%eax, %eax
	je	.Lws_env
	leaq	w_path(%rip), %rdi		/* one, as the programs of C read it: a \ before a " is another thing */
	xorl	%esi, %esi			/* inside of " " */
3:	movzwl	(%rbx), %eax
	testl	%eax, %eax
	je	9f
	xorl	%ecx, %ecx
4:	cmpl	$'\\', %eax
	jne	5f
	incl	%ecx
	addq	$2, %rbx
	movzwl	(%rbx), %eax
	jmp	4b
5:	cmpl	$'"', %eax
	jne	7f
	movl	%ecx, %edx
	shrl	$1, %ecx
	call	.Lws_back
	testl	$1, %edx
	jne	8f				/* \" is a letter */
	addq	$2, %rbx
	testl	%esi, %esi
	je	6f
	cmpw	$'"', (%rbx)			/* "" inside of them is one */
	jne	6f
	movw	$'"', (%rdi)
	addq	$2, %rdi
	addq	$2, %rbx
	jmp	3b
6:	xorl	$1, %esi
	jmp	3b
7:	call	.Lws_back
	testl	%eax, %eax
	je	9f
	testl	%esi, %esi
	jne	8f
	cmpl	$' ', %eax
	je	9f
	cmpl	$9, %eax
	je	9f
8:	leaq	w_path+8000(%rip), %rcx
	cmpq	%rcx, %rdi
	jae	81f
	movw	%ax, (%rdi)
	addq	$2, %rdi
81:	addq	$2, %rbx
	jmp	3b
9:	movw	$0, (%rdi)
	movq	%r14, (%r12,%r13,8)
	leaq	w_path(%rip), %rcx
	movq	%r14, %rdi
	movl	$65536, %esi
	call	win_utf
	movq	%r14, %rdi
	testl	%r13d, %r13d
	je	91f
	call	win_whole			/* C:\x is /c/x: whoever asks whether it is whole finds a / */
91:	leaq	1(%r14,%rax), %r14
	incl	%r13d
	cmpl	$65536, %r13d
	jb	.Lws_arg
.Lws_env:
	movq	$0, (%r12,%r13,8)
	leaq	1(%r13), %r15			/* and after them the environment */
	WCALL	envs
	movq	%rax, %rbx
1:	cmpw	$0, (%rbx)
	je	4f
	cmpw	$'=', (%rbx)			/* =C:=C:\x: of the old shell */
	je	2f
	movq	%r14, (%r12,%r15,8)
	incq	%r15
	movq	%rbx, %rcx
	movq	%r14, %rdi
	movl	$131072, %esi
	call	win_utf
	leaq	1(%r14,%rax), %rsi
	movl	(%r14), %eax
	orl	$0x20202020, %eax
	cmpl	$'p'|'a'<<8|'t'<<16|'h'<<24, %eax
	jne	12f
	cmpb	$'=', 4(%r14)
	jne	12f
	movl	$'P'|'A'<<8|'T'<<16|'H'<<24, (%r14)	/* C:\a;D:\b is /c/a:/d/b here */
	leaq	5(%r14), %rdi
11:	pushq	%rdi
	call	win_whole
	popq	%rdi
111:	movzbl	(%rdi), %eax
	incq	%rdi
	testl	%eax, %eax
	je	12f
	cmpl	$';', %eax
	jne	111b
	movb	$':', -1(%rdi)
	jmp	11b
12:	movabsq	$'L'|'Y'<<8|'N'<<16|'_'<<24|'F'<<32|'D'<<40|'S'<<48|'='<<56, %rax
	cmpq	%rax, (%r14)
	jne	122f
	pushq	%rsi
	leaq	w_fd(%rip), %rdx
	xorl	%ecx, %ecx
120:	cmpb	$'5', 8(%r14,%rcx)
	jne	121f
	movl	$5, 8(%rdx)
	movl	$1, w_needs(%rip)
121:	addq	$WFD, %rdx
	incl	%ecx
	cmpl	$3, %ecx
	jb	120b
	xorl	%eax, %eax			/* where what tells of them comes */
	movl	$8, %ecx
	leaq	11(%r14), %rdx
123:	shll	$4, %eax
	movzbl	(%rdx), %esi
	addl	%esi, %eax
	subl	$'A', %eax
	incq	%rdx
	decl	%ecx
	jne	123b
	movq	%rax, w_near(%rip)
	popq	%rsi
	decq	%r15				/* it is not of the program */
	jmp	14f
122:	movabsq	$'U'|'S'<<8|'E'<<16|'R'<<24|'P'<<32|'R'<<40|'O'<<48|'F'<<56, %rax
	cmpq	%rax, (%r14)			/* USERPROFILE is what others call HOME */
	jne	14f
	cmpb	$'=', 11(%r14)
	jne	14f
	movq	%rsi, (%r12,%r15,8)
	incq	%r15
	movl	$'H'|'O'<<8|'M'<<16|'E'<<24, (%rsi)
	leaq	11(%r14), %rcx
	leaq	4(%rsi), %rdi
13:	movb	(%rcx), %al
	movb	%al, (%rdi)
	incq	%rcx
	incq	%rdi
	testb	%al, %al
	jne	13b
	pushq	%rdi
	leaq	5(%rsi), %rdi
	call	win_whole
	popq	%rsi
14:	movq	%rsi, %r14
2:	cmpw	$0, (%rbx)
	leaq	2(%rbx), %rbx
	jne	2b
	jmp	1b
4:	movq	$0, (%r12,%r15,8)
	cmpl	$0, w_needs(%rip)
	je	41f
	call	win_net
	leaq	w_fd(%rip), %rsi
	leaq	3*WFD(%rsi), %rdi
42:	cmpl	$5, 8(%rsi)
	jne	43f
	movq	w_near(%rip), %rcx
	leaq	w_proto(%rip), %rdx
	movl	$640, %r8d
	leaq	w_shutkind(%rip), %r9
	movq	$0, 32(%rsp)
	WCALL	read
	call	win_proto
	movq	%rax, (%rsi)
43:	addq	$WFD, %rsi
	cmpq	%rdi, %rsi
	jb	42b
	movq	w_near(%rip), %rcx
	WCALL	close
41:	leaq	16(,%r15,8), %rcx		/* all of it to the stack */
	addq	$15, %rcx
	andq	$-16, %rcx
	subq	%rcx, %rsp
	andq	$-16, %rsp
	leaq	(%rsp,%rcx), %rax
	movq	%rax, w_top(%rip)
	movq	%r13, (%rsp)
	leaq	8(%rsp), %rdi
	movq	%r12, %rsi
	leaq	1(%r15), %rcx
	cld
	rep	movsq
	jmp	_start
.Lws_back:
	decl	%ecx
	js	1f
	movw	$'\\', (%rdi)
	addq	$2, %rdi
	jmp	.Lws_back
1:	ret
	.section .data
wi_freq_none: .quad win_ret
	.text
win_ret: ret

/* ---- help ------------------------------------------------------------------------------------------------------------------------------------- */
/* The rules of Windows for a call: rcx rdx r8 r9 and then 32(%rsp) 40(%rsp); 32 bytes for who is called; rsp a multiple of 16. rbx rbp rsi rdi r12-r15 stay.
 * These are called with rsp a multiple of 16 less 8, as any other */
	.macro	WIN n
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$\n, %rsp
	.endm
	.macro	WOUT
	leave
	ret
	.endm
/* rcx a handle > eax its kind */
win_kind:
	WIN	32
	WCALL	type
	andl	$0x7fff, %eax
	movl	$1, %ecx
	cmpl	$2, %eax
	jne	1f
	movl	$3, %ecx
1:	cmpl	$3, %eax
	jne	2f
	movl	$4, %ecx
2:	movl	%ecx, %eax
	WOUT
/* edi bytes that are there > rax */
win_room:
	WIN	32
	xorl	%ecx, %ecx
	movl	%edi, %edx
	movl	$0x3000, %r8d
	movl	$4, %r9d
	WCALL	alloc
	WOUT
/* the text rcx, of 16 bits, as UTF-8 at rdi, esi bytes at most > rax how many */
win_utf:
	WIN	64
	movq	%rcx, %r8
	movl	$65001, %ecx
	xorl	%edx, %edx
	movl	$-1, %r9d
	movq	%rdi, 32(%rsp)
	movl	%esi, 40(%rsp)
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	WCALL	utf8
	cltq
	subq	$1, %rax
	jns	1f
	movb	$0, (%rdi)
	xorl	%eax, %eax
1:	WOUT
/* rdi a text with a path of Windows: when it begins with a letter and `:` and \ or /, it begins with /c/ then, and \ is /. rax its length: it stays */
win_whole:
	movzbl	(%rdi), %ecx
	movl	%ecx, %edx
	orl	$32, %edx
	leal	-'a'(%rdx), %r8d
	cmpl	$25, %r8d
	ja	9f
	cmpb	$':', 1(%rdi)
	jne	9f
	cmpb	$'\\', 2(%rdi)
	je	1f
	cmpb	$'/', 2(%rdi)
	jne	9f
1:	movb	$'/', (%rdi)
	movb	%dl, 1(%rdi)
2:	movzbl	2(%rdi), %ecx
	testl	%ecx, %ecx
	je	9f
	cmpl	$'\\', %ecx
	jne	3f
	movb	$'/', 2(%rdi)
3:	incq	%rdi
	jmp	2b
9:	ret
/* the path rdi as Windows wants it, at rsi (4096 letters). > rax it */
win_path:
	WIN	64
	pushq	%rbx
	pushq	%r12
	subq	$64, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	leaq	w_null(%rip), %rdx
	call	.Lwp_is
	jne	1f
	movl	$'N'|'U'<<16, (%r12)
	movl	$'L', 4(%r12)
	jmp	8f
1:	leaq	w_self(%rip), %rdx
	call	.Lwp_is
	jne	1f
	xorl	%ecx, %ecx
	movq	%r12, %rdx
	movl	$4000, %r8d
	WCALL	self
	jmp	8f
1:	leaq	w_hosts(%rip), %rdx
	call	.Lwp_is
	jne	1f
	movq	%r12, %rcx
	movl	$4000, %edx
	WCALL	sysdir
	leaq	(%r12,%rax,2), %rdi
	leaq	w_hosts2(%rip), %rsi
	movl	$38, %ecx
	cld
	rep	movsb
	jmp	8f
1:	cmpl	$'/'|'t'<<8|'m'<<16|'p'<<24, (%rbx)
	jne	3f
	movzbl	4(%rbx), %eax
	testl	%eax, %eax
	je	2f
	cmpl	$'/', %eax
	jne	3f
2:	movl	$4000, %ecx
	movq	%r12, %rdx
	WCALL	temp				/* it ends with \ */
	leaq	(%r12,%rax,2), %rdi
	addq	$4, %rbx
	cmpb	$'/', (%rbx)
	jne	5f
	incq	%rbx
	jmp	5f
3:	movq	%r12, %rdi
	cmpb	$'/', (%rbx)			/* /c or /c/x */
	jne	5f
	movzbl	1(%rbx), %eax
	movl	%eax, %ecx
	orl	$32, %ecx
	subl	$'a', %ecx
	cmpl	$25, %ecx
	ja	5f
	movzbl	2(%rbx), %ecx
	testl	%ecx, %ecx
	je	4f
	cmpl	$'/', %ecx
	jne	5f
4:	movw	%ax, (%rdi)
	movl	$':'|'\\'<<16, 2(%rdi)
	addq	$6, %rdi
	addq	$2, %rbx
	cmpb	$0, (%rbx)
	je	5f
	incq	%rbx
5:	movl	$65001, %ecx
	xorl	%edx, %edx
	movq	%rbx, %r8
	movl	$-1, %r9d
	movq	%rdi, 32(%rsp)
	leaq	8180(%r12), %rax
	subq	%rdi, %rax
	shrq	$1, %rax
	movl	%eax, 40(%rsp)
	movq	%rdi, %rbx
	WCALL	wide
	testl	%eax, %eax
	jne	6f
	movw	$0, (%rbx)
6:	movq	%r12, %rdi			/* / is \, and none at the end but in C:\ */
7:	movzwl	(%rdi), %eax
	testl	%eax, %eax
	je	71f
	cmpl	$'/', %eax
	jne	70f
	movw	$'\\', (%rdi)
70:	addq	$2, %rdi
	jmp	7b
71:	leaq	6(%r12), %rax
	cmpq	%rax, %rdi
	jbe	8f
	cmpw	$'\\', -2(%rdi)
	jne	8f
	cmpw	$':', -4(%rdi)
	je	8f
	movw	$0, -2(%rdi)
	subq	$2, %rdi
	jmp	71b
8:	movq	%r12, %rax
	addq	$64, %rsp
	popq	%r12
	popq	%rbx
	WOUT
.Lwp_is:					/* ZF: are the texts rbx and rdx the same? */
	xorl	%ecx, %ecx
1:	movzbl	(%rbx,%rcx), %eax
	cmpb	(%rdx,%rcx), %al
	jne	2f
	incl	%ecx
	testl	%eax, %eax
	jne	1b
2:	ret
	.section .rodata
w_null:	.string	"/dev/null"
w_self:	.string	"/proc/self/exe"
w_fdname: .string "/proc/self/fd/"
w_hosts: .string "/etc/hosts"
w_stdin: .string "/dev/stdin"
w_resolv: .string "/etc/resolv.conf"
w_roots: .string "/etc/ssl/certs/ca-certificates.crt"
	.balign	2
w_hosts2: .short '\\','d','r','i','v','e','r','s','\\','e','t','c','\\','h','o','s','t','s',0
w_maps:	.string	"/proc/self/maps"
w_mapsay: .string " rw-p 00000000 00:00 0                  [heap]\n"
w_errs:	.short	2,2, 3,2, 5,13, 6,9, 8,12, 14,12, 15,2, 17,18, 18,2, 19,30, 21,5, 32,13, 33,11, 38,0, 39,28, 53,2, 80,17, 87,22, 109,32, 112,28
	.short	123,2, 126,2, 131,22, 145,39, 161,2, 183,17, 206,36, 267,20, 487,12, 998,14, 1142,31, 1314,1, 1455,12, 0,5
	.text
/* what went wrong, as Linux says it > rax less than 0 */
win_err:
	WIN	32
	WCALL	error
	leaq	w_errs(%rip), %rdx
1:	movzwl	(%rdx), %ecx
	testl	%ecx, %ecx
	je	2f
	cmpl	%ecx, %eax
	je	2f
	addq	$4, %rdx
	jmp	1b
2:	movzwl	2(%rdx), %eax
	negq	%rax
	WOUT
/* the file edi > rax its row, CF there is none */
win_fd:
	cmpl	$WFDS, %edi
	jae	1f
	imull	$WFD, %edi, %eax
	leaq	w_fd(%rip), %rcx
	addq	%rcx, %rax
	cmpl	$0, 8(%rax)
	je	1f
	clc
	ret
1:	stc
	ret
/* a free row > rax it, edx its number; CF there is none */
win_newfd:
	leaq	w_fd(%rip), %rax
	xorl	%edx, %edx
1:	cmpl	$0, 8(%rax)
	je	2f
	addq	$WFD, %rax
	incl	%edx
	cmpl	$WFDS, %edx
	jb	1b
	stc
	ret
2:	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	w_deep(%rip), %ecx
	movl	%ecx, 36(%rax)
	movl	$0, 12(%rax)
	clc
	ret
/* somebody else will write in the esi.. rdx bytes at rsi: they have to be there */
win_touch:
	testq	%rdx, %rdx
	je	2f
	leaq	-1(%rsi,%rdx), %rcx
	movq	%rsi, %rax
1:	lock	orb $0, (%rax)
	addq	$4096, %rax
	cmpq	%rcx, %rax
	jb	1b
	lock	orb $0, (%rcx)
2:	ret
/* a time of Windows (rax, 100 ns since 1601) > rax seconds since 1970, rdx ns */
win_time:
	movabsq	$116444736000000000, %rcx
	subq	%rcx, %rax
	jnc	1f
	xorl	%eax, %eax
1:	xorl	%edx, %edx
	movl	$10000000, %ecx
	divq	%rcx
	imulq	$100, %rdx, %rdx
	ret

/* ---- memory that was only told to the system, and what goes wrong ----------------------------------------------------------------------------------- */
/* Windows calls this one, with its rules: rcx has the record and the registers. -1 go on from there, 0 it is of somebody else */
win_trap:
	pushq	%rbx
	pushq	%rsi
	pushq	%rdi
	pushq	%r12
	pushq	%r13
	subq	$32, %rsp
	movq	(%rcx), %rbx
	movq	8(%rcx), %r12
	movl	(%rbx), %eax
	cmpl	$0xc0000005, %eax
	jne	4f
	movq	40(%rbx), %rsi			/* the address */
	leaq	w_reg(%rip), %rdi
	movl	w_regn(%rip), %ecx
1:	decl	%ecx
	js	3f
	cmpq	(%rdi), %rsi
	jb	2f
	cmpq	8(%rdi), %rsi
	jb	11f
2:	addq	$16, %rdi
	jmp	1b
11:	movq	%rsi, %rcx			/* 1 MB, or up to the end of that place */
	andq	$-(1<<20), %rcx
	cmpq	(%rdi), %rcx
	jae	12f
	movq	(%rdi), %rcx
12:	leaq	1<<20(%rcx), %rdx
	cmpq	8(%rdi), %rdx
	jbe	13f
	movq	8(%rdi), %rdx
13:	subq	%rcx, %rdx
	movl	$0x1000, %r8d
	movl	$4, %r9d
	WCALL	alloc
	testq	%rax, %rax
	jne	8f
	movq	%rsi, %rcx			/* so much there is not: the page */
	andq	$-4096, %rcx
	movl	$4096, %edx
	movl	$0x1000, %r8d
	movl	$4, %r9d
	WCALL	alloc
	testq	%rax, %rax
	jne	8f
3:	movl	$11, %r13d
	jmp	5f
4:	movl	$8, %r13d
	cmpl	$0xc0000094, %eax
	je	5f
	cmpl	$0xc0000095, %eax
	je	5f
	movl	$4, %r13d
	cmpl	$0xc000001d, %eax
	je	5f
	cmpl	$0xc0000096, %eax
	je	5f
	movl	$11, %r13d
	cmpl	$0xc00000fd, %eax
	jne	9f
5:	leaq	w_sig(%rip), %rcx		/* somebody wants to know? Once: the next time it is the end */
	movq	(%rcx,%r13,8), %rax
	cmpq	$1, %rax
	jbe	6f
	movq	$0, (%rcx,%r13,8)
	movq	%rax, 248(%r12)			/* it goes on there: rip rsp rdi */
	movq	w_alt(%rip), %rcx
	subq	$8, %rcx
	leaq	win_died(%rip), %rdx
	movq	%rdx, (%rcx)
	movq	%rcx, 152(%r12)
	movq	%r13, 176(%r12)
	jmp	8f
6:	leal	128(%r13), %ecx
	WCALL	exit
8:	movl	$-1, %eax
	jmp	10f
9:	xorl	%eax, %eax
10:	addq	$32, %rsp
	popq	%r13
	popq	%r12
	popq	%rdi
	popq	%rsi
	popq	%rbx
	ret
win_died:
	andq	$-16, %rsp
	subq	$32, %rsp
	movl	$139, %ecx
	WCALL	exit

/* ---- the calls: as `syscall`, all registers but rax rcx r11 stay ------------------------------------------------------------------------------------- */
	.globl	win_sys
win_sys:
	pushq	%rbp
	movq	%rsp, %rbp
	.irp	r, rbx, rsi, rdi, rdx, r8, r9, r10, r12, r13, r14, r15
	pushq	%\r
	.endr
	subq	$96+8, %rsp
	andq	$-16, %rsp
	.irp	r, 0, 1, 2, 3, 4, 5
	movups	%xmm\r, 16*\r(%rsp)
	.endr
	movq	%rsp, %rbx
	movq	%rdi, %r12
	movq	%rsi, %r13
	movq	%rdx, %r14
	movq	%r10, %r15
	subq	$416, %rsp			/* 0 for who is called  64 and more for us */
	movl	%eax, w_nr(%rip)
	leaq	w_calls(%rip), %rcx
1:	movl	(%rcx), %r11d
	cmpl	%eax, %r11d
	je	2f
	addq	$8, %rcx
	testl	%r11d, %r11d
	jns	1b
	movq	$-38, %rax
	jmp	3f
2:	movl	4(%rcx), %ecx
	call	*%rcx
win_sys_out:
3:	.irp	r, 0, 1, 2, 3, 4, 5
	movups	16*\r(%rbx), %xmm\r
	.endr
	leaq	-88(%rbp), %rsp
	.irp	r, r15, r14, r13, r12, r10, r9, r8, rdx, rdi, rsi, rbx
	popq	%\r
	.endr
	leave
	ret
	.section .rodata
	.balign	8
w_calls:
	.long	0, w_read, 1, w_write, 2, w_open, 3, w_close, 4, w_stat, 5, w_fstat, 6, w_stat, 8, w_lseek, 9, w_mmap, 10, w_mprotect, 11, w_munmap, 12, w_brkc
	.long	13, w_sigaction, 14, w_zero, 16, w_ioctl, 17, w_pread, 18, w_pwrite, 21, w_access, 26, w_msync, 28, w_zero, 35, w_nanosleep, 39, w_getpid
	.long	32, w_dup, 33, w_dup2, 72, w_fcntl, 73, w_zero, 74, w_fsync, 75, w_fsync, 76, w_truncate, 77, w_ftruncate, 79, w_getcwd, 80, w_chdir, 82, w_rename, 83, w_mkdir, 84, w_rmdir
	.long	86, w_linkc, 87, w_unlink, 89, w_readlink, 90, w_zero, 91, w_zero, 92, w_zero, 95, w_umask, 96, w_timeofday, 98, w_rusage, 102, w_uid, 104, w_uid, 107, w_uid, 108, w_uid
	.long	63, w_uname, 110, w_getppid, 131, w_altstack, 157, w_zero, 186, w_getpid, 201, w_timec, 204, w_cpus, 217, w_dents, 228, w_clock, 231, w_exit, 257, w_openat, 41, w_socket, 42, w_connect, 43, w_accept, 288, w_accept, 44, w_sendto, 45, w_recvfrom, 48, w_shutdown, 49, w_bind, 50, w_listen
	.long	51, w_getsockname, 52, w_getpeername, 53, w_socketpair, 54, w_setsockopt, 55, w_getsockopt, 262, w_statat, 263, w_unlinkat
	.long	280, w_utimens, 318, w_random, 332, w_statx, 7, w_poll, 22, w_pipe, 293, w_pipe, 57, w_fork, 58, w_fork, 59, w_exec, 61, w_wait, 62, w_killc
	.long	109, w_zero, 112, w_getpid, 121, w_getpid, 319, w_memfd, 37, w_zero, 38, w_zero
	.long	-1, 0
	.text
/* each one: r12 r13 r14 r15 what it was asked with (the fifth and the sixth at -40(%rbp) and -48(%rbp)); > rax. rsp is a multiple of 16 less 8, and from
 * 8(%rsp) on 32 bytes are for who is called, 40.. for more of what it needs, 72.. for us. rbx stays */
	.macro	WE				/* it went wrong when ZF */
	je	win_err
	.endm
	.macro	W name
	addq	$-0, %rsp
	call	*wi_\name(%rip)
	.endm
w_zero:	xorl	%eax, %eax
	ret
w_one:	movl	$1, %eax
	ret
w_umask: movl	$18, %eax
	ret
w_uid:	movl	$1000, %eax
	ret
w_badf:	movq	$-9, %rax
	ret
w_getpid:
	subq	$40, %rsp
	WCALL	pid
	addq	$40, %rsp
	movl	%eax, %eax
	ret
w_uname:					/* six texts of 65 */
	movq	%r12, %rdi
	xorl	%eax, %eax
	movl	$390, %ecx
	cld
	rep	stosb
	movabsq	$'W'|'i'<<8|'n'<<16|'d'<<24|'o'<<32|'w'<<40|'s'<<48, %rax
	movq	%rax, (%r12)
	movl	$'1'|'0'<<8, 130(%r12)
	movabsq	$'x'|'8'<<8|'6'<<16|'_'<<24|'6'<<32|'4'<<40, %rax
	movq	%rax, 260(%r12)
	xorl	%eax, %eax
	ret
w_getppid:
	cmpl	$0, w_deep(%rip)
	jne	w_getpid
	movl	$1, %eax
	ret
w_exit:	movzbl	%r12b, %eax
	shll	$8, %eax
	cmpl	$0, w_deep(%rip)
	jne	win_ended
	subq	$40, %rsp
	movzbl	%r12b, %ecx
	WCALL	exit

w_read:	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	cmpl	$2, 8(%rax)
	je	w_isdir
	xorl	%r15d, %r15d
	cmpl	$5, 8(%rax)
	je	w_recvfrom
	movq	(%rax), %r15
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	win_touch
	subq	$72, %rsp
	movq	%r15, %rcx
	movq	%r13, %rdx
	movl	$1<<30, %r8d
	cmpq	%r8, %r14
	cmovbq	%r14, %r8
	leaq	48(%rsp), %r9
	movq	$0, 48(%rsp)
	movq	$0, 32(%rsp)
	WCALL	read
	testl	%eax, %eax
	je	1f
	movl	48(%rsp), %eax
	addq	$72, %rsp
	ret
1:	WCALL	error
	addq	$72, %rsp
	cmpl	$109, %eax			/* nobody writes any more: it is the end */
	je	w_zero
	cmpl	$38, %eax
	je	w_zero
	jmp	win_err
w_isdir: movq	$-21, %rax
	ret
w_write:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	xorl	%r15d, %r15d
	cmpl	$5, 8(%rax)
	je	w_sendto
	movq	%rax, %rsi
	subq	$72, %rsp
	testl	$1024, 12(%rsi)
	je	1f
	movq	(%rsi), %rcx			/* always at the end */
	xorl	%edx, %edx
	xorl	%r8d, %r8d
	movl	$2, %r9d
	WCALL	seek
1:	xorl	%edi, %edi			/* all of it: the console takes no more than some KB at once */
2:	movq	(%rsi), %rcx
	leaq	(%r13,%rdi), %rdx
	movq	%r14, %rax
	subq	%rdi, %rax
	movl	$1<<30, %r8d
	cmpl	$3, 8(%rsi)
	jne	21f
	movl	$16384, %r8d
21:	cmpq	%r8, %rax
	cmovbq	%rax, %r8
	leaq	48(%rsp), %r9
	movq	$0, 48(%rsp)
	movq	$0, 32(%rsp)
	WCALL	write
	testl	%eax, %eax
	je	3f
	movl	48(%rsp), %eax
	addq	%rax, %rdi
	testl	%eax, %eax
	je	4f
	cmpq	%r14, %rdi
	jb	2b
4:	movq	%rdi, %rax
	addq	$72, %rsp
	ret
3:	WCALL	error
	addq	$72, %rsp
	cmpl	$232, %eax			/* who read it is not there */
	je	5f
	jmp	win_err
5:	movq	$-32, %rax
	ret
/* at a place, and where the file is stays */
w_pread:
	leaq	wi_read(%rip), %rsi
	jmp	1f
w_pwrite:
	leaq	wi_write(%rip), %rsi
1:	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	%rax, %rdi
	pushq	%rsi
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	win_touch
	popq	%rsi
	subq	$120, %rsp
	movq	(%rdi), %rcx
	xorl	%edx, %edx
	leaq	96(%rsp), %r8
	movl	$1, %r9d
	WCALL	seek
	pxor	%xmm0, %xmm0
	movups	%xmm0, 64(%rsp)
	movups	%xmm0, 80(%rsp)
	movq	%r15, 80(%rsp)
	movq	(%rdi), %rcx
	movq	%r13, %rdx
	movl	%r14d, %r8d
	leaq	48(%rsp), %r9
	movq	$0, 48(%rsp)
	leaq	64(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	*(%rsi)
	movl	%eax, %esi
	WCALL	error
	movl	%eax, 56(%rsp)
	movq	(%rdi), %rcx
	movq	96(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	WCALL	seek
	movl	48(%rsp), %eax
	movl	56(%rsp), %ecx
	addq	$120, %rsp
	testl	%esi, %esi
	jne	2f
	cmpl	$38, %ecx
	je	w_zero
	movq	$-5, %rax
2:	ret

/* the path of a call with a folder (r12, -100 none) and a path (r13): r13 is whole then */
win_at:	cmpl	$-100, %r12d
	je	9f
	movzbl	(%r13), %eax
	cmpl	$'/', %eax
	je	9f
	cmpb	$':', 1(%r13)
	je	9f
	movl	%r12d, %edi
	call	win_fd
	jc	9f
	leaq	64(%rax), %rsi
	leaq	w_text(%rip), %rdi
	movq	%rdi, %rcx
1:	movb	(%rsi), %al
	incq	%rsi
	movb	%al, (%rdi)
	incq	%rdi
	testb	%al, %al
	jne	1b
	movb	$'/', -1(%rdi)
	movl	$6000, %edx
	movq	%r13, %rsi
2:	movb	(%rsi), %al
	incq	%rsi
	movb	%al, (%rdi)
	incq	%rdi
	testb	%al, %al
	je	3f
	decl	%edx
	jne	2b
	movb	$0, (%rdi)
3:	movq	%rcx, %r13
9:	ret
w_openat:
	call	win_at
	movq	%r13, %r12
	movq	%r14, %r13
w_open:	/* r12 the path, r13 how */
	movq	%r12, %rdi
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_maps(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	je	w_openmaps
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_stdin(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	jne	12f
	xorl	%r12d, %r12d
	jmp	w_dup
12:
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_resolv(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	je	w_openresolv
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_roots(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	je	w_openroots
	cmpb	$0, (%rdi)
	je	w_enoent
	leaq	w_path(%rip), %rsi
	call	win_path
	call	win_newfd
	jc	w_many
	movq	%rax, %r14
	movl	%edx, %r15d
	subq	$136, %rsp			/* 56 what is known of it */
	leaq	w_path(%rip), %rcx
	movl	$0x80000000, %edx		/* to read, to write, both */
	movl	%r13d, %eax
	andl	$3, %eax
	je	1f
	movl	$0x40000000, %edx
	decl	%eax
	je	1f
	movl	$0xc0000000, %edx
1:	movl	$7, %r8d			/* others may read it, write it and take it away, as in Linux */
	xorl	%r9d, %r9d
	movl	$3, %eax
	testl	$0x40, %r13d
	je	2f
	movl	$4, %eax
	testl	$0x80, %r13d
	je	11f
	movl	$1, %eax
	jmp	3f
11:	testl	$0x200, %r13d
	je	3f
	movl	$2, %eax
	jmp	3f
2:	testl	$0x200, %r13d
	je	3f
	movl	$5, %eax
3:	movl	%eax, 32(%rsp)
	movl	$0x02000080, 40(%rsp)		/* a folder too */
	movq	$0, 48(%rsp)
	WCALL	create
	cmpq	$-1, %rax
	je	8f
	movq	%rax, (%r14)
	movq	%rax, %rcx
	call	win_kind
	movl	%eax, 8(%r14)
	movl	%r13d, 12(%r14)
	cmpl	$1, %eax
	jne	7f
	movq	(%r14), %rcx
	leaq	56(%rsp), %rdx
	WCALL	info
	testl	%eax, %eax
	je	7f
	testl	$16, 56(%rsp)
	je	4f
	movl	$2, 8(%r14)
	testl	$3, %r13d
	je	5f
	movq	$-21, %rax
	jmp	6f
4:	testl	$0x10000, %r13d			/* only a folder is good */
	je	7f
	movq	$-20, %rax
6:	movl	$0, 8(%r14)
	movq	%rax, 56(%rsp)
	movq	(%r14), %rcx
	WCALL	close
	movq	56(%rsp), %rax
	addq	$136, %rsp
	ret
5:	leaq	64(%r14), %rdi			/* its path stays, for openat and getdents */
	movl	$1000, %ecx
51:	movb	(%r12), %al
	incq	%r12
	movb	%al, (%rdi)
	incq	%rdi
	testb	%al, %al
	je	7f
	decl	%ecx
	jne	51b
	movb	$0, (%rdi)
7:	movl	%r15d, %eax
	addq	$136, %rsp
	ret
8:	addq	$136, %rsp
	call	win_err
	testl	$3, %r13d			/* one that is a folder, to write: it is said so */
	je	81f
	cmpq	$-13, %rax
	jne	81f
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	WCALL	attr
	addq	$40, %rsp
	movl	%eax, %ecx
	movq	$-13, %rax
	cmpl	$-1, %ecx
	je	81f
	testl	$16, %ecx
	je	81f
	movq	$-21, %rax
81:	ret
w_enoent: movq	$-2, %rax
	ret
/* /proc/self/maps: only the memory that grows is told, that is what we ask for */
w_openmaps:
	subq	$8, %rsp
	call	w_memfd
	addq	$8, %rsp
	testq	%rax, %rax
	js	9f
	movq	%rax, %r15
	leaq	w_text(%rip), %rdi
	movq	w_brk0(%rip), %rsi
	call	5f
	movb	$'-', (%rdi)
	incq	%rdi
	movq	w_brk(%rip), %rsi
	call	5f
	leaq	w_mapsay(%rip), %rsi
	movl	$47, %ecx
	cld
	rep	movsb
	leaq	w_text(%rip), %r13
	subq	%r13, %rdi
	movq	%rdi, %r14
	movl	%r15d, %r12d
	pushq	%r15
	call	w_write
	popq	%r15
	movl	%r15d, %r12d
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	subq	$8, %rsp
	call	w_lseek
	addq	$8, %rsp
	movq	%r15, %rax
9:	ret
5:	movl	$16, %ecx			/* rsi with 16 digits */
6:	rolq	$4, %rsi
	movl	%esi, %eax
	andl	$15, %eax
	addl	$'0', %eax
	cmpl	$'9', %eax
	jbe	7f
	addl	$'a'-'0'-10, %eax
7:	movb	%al, (%rdi)
	incq	%rdi
	decl	%ecx
	jne	6b
	ret
w_many:	movq	$-24, %rax
	ret
w_close:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	%rax, %rsi
	movl	8(%rsi), %eax
	movl	%eax, w_shutkind(%rip)
	movl	$0, 8(%rsi)
	subq	$40, %rsp
	cmpl	$1, 24(%rsi)
	jne	1f
	movq	16(%rsi), %rcx
	WCALL	fclose
	movl	$0, 24(%rsi)
1:	movl	36(%rsi), %ecx			/* one of who we come from: it is only forgotten */
	cmpl	w_deep(%rip), %ecx
	jne	2f
	movq	(%rsi), %rcx
	call	win_shut
2:	addq	$40, %rsp
	xorl	%eax, %eax
	ret
/* rcx the handle of the row rsi: closed. Who calls has room for 32 bytes and keeps rsp a multiple of 16 */
win_shut:
	subq	$40, %rsp
	cmpl	$5, w_shutkind(%rip)
	je	1f
	WCALL	close
	addq	$40, %rsp
	ret
1:	call	*ws_closesocket(%rip)
	addq	$40, %rsp
	ret
	.section .bss.core,"aw",@nobits
w_shutkind: .skip 8
w_needs: .skip	8
w_near:	.skip	8
	.text
w_dup:	call	win_newfd
	jc	w_many
	movl	%edx, %r13d
w_dup2:	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	%rax, %rsi
	cmpl	%r12d, %r13d
	je	2f
	cmpl	$WFDS, %r13d
	jae	w_badf
	imull	$WFD, %r13d, %edi
	leaq	w_fd(%rip), %rax
	addq	%rax, %rdi
	subq	$72, %rsp
	cmpl	$0, 8(%rdi)
	je	1f
	movl	36(%rdi), %ecx
	cmpl	w_deep(%rip), %ecx
	jne	1f
	movq	(%rdi), %rcx
	WCALL	close
1:	movl	w_deep(%rip), %ecx
	movl	%ecx, 36(%rdi)
	cmpl	$5, 8(%rsi)
	jne	11f
	WCALL	pid
	movl	%eax, %edx
	movq	(%rsi), %rcx
	leaq	w_proto(%rip), %r8
	call	*ws_WSADuplicateSocketW(%rip)
	call	win_proto
	movq	%rax, (%rdi)
	xorl	%edx, %edx
	cmpq	$-1, %rax
	setne	%dl
	movl	%edx, %eax
	jmp	12f
11:	movq	$-1, %rcx			/* in this process */
	movq	(%rsi), %rdx
	movq	$-1, %r8
	movq	%rdi, %r9
	movl	$0, 32(%rsp)
	movl	$0, 40(%rsp)
	movl	$2, 48(%rsp)
	WCALL	dup
12:	movl	8(%rsi), %ecx
	movl	%ecx, 8(%rdi)
	movl	12(%rsi), %ecx
	movl	%ecx, 12(%rdi)
	movq	$0, 24(%rdi)
	addq	$72, %rsp
	testl	%eax, %eax
	WE
2:	movl	%r13d, %eax
	ret
/* the connection that w_proto tells of, for this process > rax */
win_proto:
	subq	$56, %rsp
	movl	$-1, %ecx
	movl	%ecx, %edx
	movl	%ecx, %r8d
	leaq	w_proto(%rip), %r9
	movl	$0, 32(%rsp)
	movl	$1, 40(%rsp)
	call	*ws_WSASocketW(%rip)
	addq	$56, %rsp
	jmp	win_ours
w_fcntl:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	testl	%r13d, %r13d			/* F_DUPFD, F_DUPFD_CLOEXEC */
	je	w_dup
	cmpl	$1030, %r13d
	je	w_dup
	cmpl	$3, %r13d			/* F_GETFL */
	jne	1f
	movl	12(%rax), %eax
	ret
1:	cmpl	$4, %r13d			/* F_SETFL: does it wait? */
	jne	w_zero
	cmpl	$5, 8(%rax)
	jne	w_zero
	movl	%r14d, 12(%rax)
	movq	(%rax), %rcx
	movl	%r14d, %edx
win_waits:					/* rcx a connection, edx its flags: 2048 it does not wait */
	subq	$56, %rsp
	xorl	%eax, %eax
	testl	$2048, %edx
	setne	%al
	movl	%eax, 40(%rsp)
	movl	$0x8004667e, %edx
	leaq	40(%rsp), %r8
	call	*ws_ioctlsocket(%rip)
	addq	$56, %rsp
	xorl	%eax, %eax
	ret
w_fsync:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	(%rax), %rcx
	subq	$40, %rsp
	WCALL	flush
	addq	$40, %rsp
	xorl	%eax, %eax
	ret
w_lseek:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	cmpl	$1, 8(%rax)
	jne	1f
	movq	(%rax), %rcx
	subq	$56, %rsp
	movq	%r13, %rdx
	leaq	40(%rsp), %r8
	movl	%r14d, %r9d
	WCALL	seek
	movq	40(%rsp), %rcx
	addq	$56, %rsp
	testl	%eax, %eax
	WE
	movq	%rcx, %rax
	ret
1:	movq	$-29, %rax
	ret
w_truncate:					/* r12 a path: opened, and as the other one */
	movq	%r13, %r14
	movl	$1, %r13d
	pushq	%r14
	subq	$8, %rsp
	pushq	%r14
	call	w_open
	popq	%r14
	addq	$8, %rsp
	popq	%r13
	testq	%rax, %rax
	js	2b
	movl	%eax, %r12d
	call	w_ftruncate
	pushq	%rax
	call	w_close
	popq	%rax
	ret
w_ftruncate:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	(%rax), %rsi
	subq	$56, %rsp
	movq	%rsi, %rcx			/* where it is stays */
	xorl	%edx, %edx
	leaq	40(%rsp), %r8
	movl	$1, %r9d
	WCALL	seek
	movq	%rsi, %rcx
	movq	%r13, %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	WCALL	seek
	movq	%rsi, %rcx
	WCALL	cut
	movl	%eax, %edi
	movq	%rsi, %rcx
	movq	40(%rsp), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	WCALL	seek
	addq	$56, %rsp
	testl	%edi, %edi
	WE
	xorl	%eax, %eax
	ret

/* ---- what is known of a file ----------------------------------------------------------------------------------------------- */
/* the handle rcx (0: the path w_path) > w_find what Windows says (52 bytes), and eax its mode; less than 0 an error */
win_info:
	pushq	%rsi
	pushq	%rdi
	subq	$88, %rsp
	movq	%rcx, %rsi
	xorl	%edi, %edi
	testq	%rcx, %rcx
	jne	1f
	leaq	w_path(%rip), %rcx
	movl	$0x80, %edx			/* only to look at it */
	movl	$7, %r8d
	xorl	%r9d, %r9d
	movl	$3, 32(%rsp)
	movl	$0x02000000, 40(%rsp)
	movq	$0, 48(%rsp)
	WCALL	create
	cmpq	$-1, %rax
	je	8f
	movq	%rax, %rsi
	movq	%rax, %rdi
1:	pxor	%xmm0, %xmm0
	leaq	w_find(%rip), %rdx
	movups	%xmm0, (%rdx)
	movups	%xmm0, 16(%rdx)
	movups	%xmm0, 32(%rdx)
	movups	%xmm0, 48(%rdx)
	movq	%rsi, %rcx
	call	win_kind
	leaq	w_find(%rip), %rdx		/* those that are no files have no number: what they are is it */
	movl	%eax, 48(%rdx)
	movl	$0x2190, %ecx			/* a console, crw--w---- */
	cmpl	$3, %eax
	je	3f
	movl	$0x1180, %ecx
	cmpl	$4, %eax
	je	3f
	movq	%rsi, %rcx
	leaq	w_find(%rip), %rdx
	WCALL	info
	movl	$0x81a4, %ecx			/* -rw-r--r-- */
	leaq	w_find(%rip), %rdx
	testl	$16, (%rdx)
	je	2f
	movl	$0x41c0, %ecx			/* drwx------: what others may do is said in another way here, and /tmp is only of this user */
	jmp	3f
2:	testl	$1, (%rdx)
	je	3f
	movl	$0x8124, %ecx
3:	movl	%ecx, 64(%rsp)
	testq	%rdi, %rdi
	je	4f
	movq	%rdi, %rcx
	WCALL	close
	cmpl	$0x41c0, 64(%rsp)		/* those that run end in .exe */
	je	4f
	leaq	w_path(%rip), %rcx
41:	cmpw	$0, (%rcx)
	leaq	2(%rcx), %rcx
	jne	41b
	movabsq	$0x0065007800650020|0x2e, %rax
	movq	-10(%rcx), %rdx
	movabsq	$0x0020002000200000, %r8
	orq	%r8, %rdx
	movabsq	$0x006500780065002e, %rax
	cmpq	%rax, %rdx
	jne	4f
	orl	$0x49, 64(%rsp)
4:	movl	64(%rsp), %eax
	jmp	9f
8:	call	win_err
9:	addq	$88, %rsp
	popq	%rdi
	popq	%rsi
	ret
w_statat:					/* r12 folder r13 path r14 where */
	call	win_at
	movq	%r13, %r12
	movq	%r14, %r13
w_stat:	cmpb	$0, (%r12)
	je	w_enoent
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_stdin(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	jne	11f
	xorl	%r12d, %r12d
	jmp	w_fstat
11:
	movq	%r12, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	xorl	%ecx, %ecx
	jmp	1f
w_fstat:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	(%rax), %rcx
1:	subq	$8, %rsp
	call	win_info
	addq	$8, %rsp
	testq	%rax, %rax
	js	9f
	movl	%eax, %esi
	movq	%r13, %rdi
	xorl	%eax, %eax
	movl	$18, %ecx
	cld
	rep	stosq
	leaq	w_find(%rip), %rdx
	movl	28(%rdx), %eax
	movq	%rax, (%r13)
	movl	44(%rdx), %eax
	shlq	$32, %rax
	movl	48(%rdx), %ecx
	orq	%rcx, %rax
	movq	%rax, 8(%r13)
	movl	40(%rdx), %eax
	movq	%rax, 16(%r13)
	movl	%esi, 24(%r13)
	movl	$1000, 28(%r13)
	movl	$1000, 32(%r13)
	call	win_size
	movq	%rax, 48(%r13)
	addq	$511, %rax
	shrq	$9, %rax
	movq	%rax, 64(%r13)
	movq	$4096, 56(%r13)
	leaq	w_find(%rip), %rsi
	movq	12(%rsi), %rax
	call	win_time
	movq	%rax, 72(%r13)
	movq	%rdx, 80(%r13)
	movq	20(%rsi), %rax
	call	win_time
	movq	%rax, 88(%r13)
	movq	%rdx, 96(%r13)
	movq	%rax, 104(%r13)
	movq	%rdx, 112(%r13)
	xorl	%eax, %eax
9:	ret
win_size:
	leaq	w_find(%rip), %rcx
	movl	32(%rcx), %eax
	shlq	$32, %rax
	movl	36(%rcx), %ecx
	orq	%rcx, %rax
	ret
w_statx:					/* r12 folder  r13 path  r14 flags  r15 what  then where */
	movq	-40(%rbp), %rsi
	pushq	%rsi
	cmpb	$0, (%r13)
	jne	1f
	testl	$0x1000, %r14d			/* the file itself */
	je	8f
	movl	%r12d, %edi
	call	win_fd
	jc	7f
	movq	(%rax), %rcx
	jmp	2f
7:	popq	%rsi
	jmp	w_badf
8:	popq	%rsi
	jmp	w_enoent
1:	pushq	%rbx
	movq	%r13, %rbx
	leaq	w_stdin(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	jne	11f
	xorl	%edi, %edi
	call	win_fd
	jc	7b
	movq	(%rax), %rcx
	jmp	2f
11:	subq	$8, %rsp
	call	win_at
	movq	%r13, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	addq	$8, %rsp
	xorl	%ecx, %ecx
2:	call	win_info
	popq	%r13
	testq	%rax, %rax
	js	9b
	movl	%eax, %esi
	movq	%r13, %rdi
	xorl	%eax, %eax
	movl	$32, %ecx
	cld
	rep	stosq
	movl	$0xfff, (%r13)
	movl	$4096, 4(%r13)
	leaq	w_find(%rip), %rdx
	movl	40(%rdx), %eax
	movl	%eax, 16(%r13)
	movl	$1000, 20(%r13)
	movl	$1000, 24(%r13)
	movw	%si, 28(%r13)
	movl	44(%rdx), %eax
	shlq	$32, %rax
	movl	48(%rdx), %ecx
	orq	%rcx, %rax
	movq	%rax, 32(%r13)
	movl	28(%rdx), %eax
	movl	%eax, 140(%r13)
	call	win_size
	movq	%rax, 40(%r13)
	addq	$511, %rax
	shrq	$9, %rax
	movq	%rax, 48(%r13)
	leaq	w_find(%rip), %rsi
	movq	12(%rsi), %rax
	call	win_time
	movq	%rax, 64(%r13)
	movl	%edx, 72(%r13)
	movq	4(%rsi), %rax
	call	win_time
	movq	%rax, 80(%r13)
	movl	%edx, 88(%r13)
	movq	20(%rsi), %rax
	call	win_time
	movq	%rax, 96(%r13)
	movl	%edx, 104(%r13)
	movq	%rax, 112(%r13)
	movl	%edx, 120(%r13)
	xorl	%eax, %eax
	ret
w_access:
	cmpb	$0, (%r12)
	je	w_enoent
	movq	%r12, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	WCALL	attr
	addq	$40, %rsp
	cmpl	$-1, %eax
	WE
	testl	$16, %eax			/* x/ and x/. are only good when x is a folder */
	jne	2f
	movq	%r12, %rcx
1:	cmpb	$0, (%rcx)
	leaq	1(%rcx), %rcx
	jne	1b
	cmpb	$'/', -2(%rcx)
	je	3f
	cmpb	$'.', -2(%rcx)
	jne	2f
	leaq	-3(%rcx), %rdx
	cmpq	%r12, %rdx
	jb	2f
	cmpb	$'/', (%rdx)
	jne	2f
3:	movq	$-20, %rax
	ret
2:	testl	$2, %r13d			/* to write: only reading is allowed? */
	je	w_zero
	testl	$16, %eax
	jne	w_zero
	testl	$1, %eax
	je	w_zero
	movq	$-13, %rax
	ret

/* ---- folders and names ------------------------------------------------------------------------------------------------------------ */
	.macro	WPATH1
	movq	%r12, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	.endm
w_unlinkat:
	movl	%r14d, %r15d
	call	win_at
	movq	%r13, %r12
	testl	$0x200, %r15d
	jne	w_rmdir
w_unlink:
	WPATH1
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	WCALL	attr
	cmpl	$-1, %eax
	je	1f
	testl	$16, %eax
	jne	2f
	testl	$1, %eax			/* one that can only be read: Linux asks the folder, not the file */
	je	1f
	leaq	w_path(%rip), %rcx
	movl	$128, %edx
	WCALL	setattr
1:	leaq	w_path(%rip), %rcx
	WCALL	delete
	addq	$40, %rsp
	testl	%eax, %eax
	WE
	xorl	%eax, %eax
	ret
2:	addq	$40, %rsp
	jmp	w_isdir
w_rmdir:
	WPATH1
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	WCALL	rmdir
	jmp	3f
w_mkdir:
	WPATH1
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	xorl	%edx, %edx
	WCALL	mkdir
3:	addq	$40, %rsp
	testl	%eax, %eax
	WE
	xorl	%eax, %eax
	ret
w_chdir:
	WPATH1
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	WCALL	chdir
	jmp	3b
w_linkc:
	WPATH1
	movq	%r13, %rdi
	leaq	w_path2(%rip), %rsi
	call	win_path
	subq	$40, %rsp
	leaq	w_path2(%rip), %rcx
	leaq	w_path(%rip), %rdx
	xorl	%r8d, %r8d
	WCALL	link
	jmp	3b
w_rename:
	WPATH1
	movq	%r13, %rdi
	leaq	w_path2(%rip), %rsi
	call	win_path
	subq	$40, %rsp
	leaq	w_path(%rip), %rcx
	leaq	w_path2(%rip), %rdx
	movl	$3, %r8d			/* in the place of another one, and to another disk */
	WCALL	move
	testl	%eax, %eax
	jne	3b
	WCALL	error
	cmpl	$5, %eax
	jne	8f
	/* a program that runs cannot be written over, but it can have another name: it goes to the side, and the next time it is gone */
	leaq	w_path2(%rip), %rcx
	WCALL	attr
	cmpl	$-1, %eax
	je	8f
	testl	$16, %eax
	jne	8f
	leaq	w_path2(%rip), %rsi
	leaq	w_find_name(%rip), %rdi
1:	movw	(%rsi), %ax
	addq	$2, %rsi
	movw	%ax, (%rdi)
	addq	$2, %rdi
	testw	%ax, %ax
	jne	1b
	movabsq	$0x0064006c006f002e, %rax	/* .old */
	movq	%rax, -2(%rdi)
	movw	$0, 6(%rdi)
	leaq	w_find_name(%rip), %rcx
	WCALL	delete
	leaq	w_path2(%rip), %rcx
	leaq	w_find_name(%rip), %rdx
	movl	$1, %r8d
	WCALL	move
	testl	%eax, %eax
	je	8f
	leaq	w_path(%rip), %rcx
	leaq	w_path2(%rip), %rdx
	movl	$3, %r8d
	WCALL	move
	jmp	3b
8:	addq	$40, %rsp
	jmp	win_err
	.section .bss.core,"aw",@nobits
w_find_name: .skip 8200
	.text
/* what the folder r12 has goes to r13, r14 bytes at most */
w_dents:
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	movq	%rax, %r15
	cmpl	$2, 8(%rax)
	jne	9f
	subq	$40, %rsp
	xorl	%r12d, %r12d			/* bytes written */
	cmpl	$2, 24(%r15)
	je	.Lwd_end
	cmpl	$1, 24(%r15)
	je	.Lwd_next			/* the last one had no room: it is in w_find of then, that others use: it is asked for again (28) */
	leaq	64(%r15), %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	movq	%rax, %rdi
1:	cmpw	$0, (%rdi)
	leaq	2(%rdi), %rdi
	jne	1b
	movw	$'\\', -2(%rdi)
	movl	$'*', (%rdi)
	leaq	w_path(%rip), %rcx
	leaq	w_find(%rip), %rdx
	WCALL	first
	cmpq	$-1, %rax
	je	.Lwd_end
	movq	%rax, 16(%r15)
	movl	$1, 24(%r15)
.Lwd_one:
	leaq	w_find+44(%rip), %rcx
	leaq	w_utf(%rip), %rdi
	movl	$2048, %esi
	call	win_utf
	leaq	20+7(%rax), %rdx
	andq	$-8, %rdx
	leaq	(%r12,%rdx), %rcx
	cmpq	%r14, %rcx
	ja	.Lwd_full
	leaq	(%r13,%r12), %rdi
	incl	28(%r15)
	movl	28(%r15), %ecx
	movq	%rcx, (%rdi)
	movq	%rcx, 8(%rdi)
	movw	%dx, 16(%rdi)
	movb	$8, 18(%rdi)
	testl	$16, w_find(%rip)
	je	2f
	movb	$4, 18(%rdi)
2:	addq	%rdx, %r12
	leaq	w_utf(%rip), %rsi
	addq	$19, %rdi
	leaq	1(%rax), %rcx
	cld
	rep	movsb
.Lwd_next:
	movq	16(%r15), %rcx
	leaq	w_find(%rip), %rdx
	WCALL	next
	testl	%eax, %eax
	jne	.Lwd_one
	movq	16(%r15), %rcx
	WCALL	fclose
	movl	$2, 24(%r15)
.Lwd_end:
	movq	%r12, %rax
	addq	$40, %rsp
	ret
.Lwd_full:					/* it is found again: from the first one on, 28 of them have gone */
	movq	16(%r15), %rcx
	WCALL	fclose
	leaq	64(%r15), %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	movq	%rax, %rdi
1:	cmpw	$0, (%rdi)
	leaq	2(%rdi), %rdi
	jne	1b
	movw	$'\\', -2(%rdi)
	movl	$'*', (%rdi)
	leaq	w_path(%rip), %rcx
	leaq	w_find(%rip), %rdx
	WCALL	first
	movq	%rax, 16(%r15)
	movl	28(%r15), %esi
2:	decl	%esi
	jle	.Lwd_end
	movq	16(%r15), %rcx
	leaq	w_find(%rip), %rdx
	WCALL	next
	jmp	2b
9:	movq	$-20, %rax
	ret
w_getcwd:					/* > how many bytes, with the 0 */
	subq	$40, %rsp
	movl	$4000, %ecx
	leaq	w_path(%rip), %rdx
	WCALL	cwd
	addq	$40, %rsp
	movq	%r12, %rdi
	movq	%r13, %rsi
win_say:					/* the path w_path to rdi, rsi bytes of room > rax with its 0 */
	pushq	%rdi
	leaq	w_path(%rip), %rcx
	call	win_utf
	popq	%rdi
	testq	%rax, %rax
	je	1f
	call	win_whole
	incq	%rax
	ret
1:	movq	$-34, %rax
	ret
w_readlink:
	movq	%r12, %rdi
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_self(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	jne	1f
	subq	$40, %rsp
	xorl	%ecx, %ecx
	leaq	w_path(%rip), %rdx
	movl	$4000, %r8d
	WCALL	self
	addq	$40, %rsp
w_said:	leaq	w_utf(%rip), %rdi
	movl	$8192, %esi
	subq	$8, %rsp
	call	win_say
	addq	$8, %rsp
	decq	%rax
	js	2f
	cmpq	%r14, %rax
	cmovaq	%r14, %rax
	movq	%rax, %rcx
	leaq	w_utf(%rip), %rsi
	movq	%r13, %rdi
	cld
	rep	movsb
	ret
1:	leaq	w_fdname(%rip), %rdx		/* /proc/self/fd/N: the whole name of an open file */
	xorl	%ecx, %ecx
11:	movzbl	(%rdx,%rcx), %eax
	testl	%eax, %eax
	je	12f
	cmpb	(%r12,%rcx), %al
	jne	19f
	incl	%ecx
	jmp	11b
12:	xorl	%edi, %edi
13:	movzbl	(%r12,%rcx), %eax
	testl	%eax, %eax
	je	14f
	imull	$10, %edi, %edi
	leal	-'0'(%rdi,%rax), %edi
	incl	%ecx
	jmp	13b
14:	call	win_fd
	jc	w_badf
	movq	(%rax), %rcx
	subq	$40, %rsp
	leaq	w_path(%rip), %rdx
	movl	$4000, %r8d
	xorl	%r9d, %r9d
	WCALL	final
	addq	$40, %rsp
	testl	%eax, %eax
	WE
	leaq	w_path(%rip), %rsi		/* \\?\C:\x, and \\?\UNC\who\x is \\who\x */
	movq	%rsi, %rdi
	cmpl	$'\\'|'\\'<<16, (%rsi)
	jne	16f
	cmpl	$'?'|'\\'<<16, 4(%rsi)
	jne	16f
	addq	$8, %rsi
	cmpl	$'U'|'N'<<16, (%rsi)
	jne	15f
	addq	$6, %rsi
	movw	$'\\', (%rdi)
	addq	$2, %rdi
15:	movw	(%rsi), %ax
	addq	$2, %rsi
	movw	%ax, (%rdi)
	addq	$2, %rdi
	testw	%ax, %ax
	jne	15b
16:	jmp	w_said
19:	subq	$8, %rsp			/* no other is a link */
	xorl	%r13d, %r13d
	call	w_access
	addq	$8, %rsp
	testq	%rax, %rax
	js	2f
	movq	$-22, %rax
2:	ret

/* ---- time ------------------------------------------------------------------------------------------------------------------------- */
win_now:					/* > rax seconds, rdx ns */
	subq	$56, %rsp
	leaq	40(%rsp), %rcx
	WCALL	now
	movq	40(%rsp), %rax
	addq	$56, %rsp
	jmp	win_time
w_clock:
	testl	%r12d, %r12d
	jne	1f
	subq	$8, %rsp
	call	win_now
	addq	$8, %rsp
	jmp	2f
1:	subq	$56, %rsp
	leaq	40(%rsp), %rcx
	WCALL	count
	movq	40(%rsp), %rax
	addq	$56, %rsp
	xorl	%edx, %edx
	divq	w_freq(%rip)
	movq	%rax, %rsi
	movq	%rdx, %rax
	movl	$1000000000, %ecx
	mulq	%rcx
	divq	w_freq(%rip)
	movq	%rax, %rdx
	movq	%rsi, %rax
2:	movq	%rax, (%r13)
	movq	%rdx, 8(%r13)
	xorl	%eax, %eax
	ret
w_timeofday:
	subq	$8, %rsp
	call	win_now
	addq	$8, %rsp
	movq	%rax, (%r12)
	movq	%rdx, %rax
	xorl	%edx, %edx
	movl	$1000, %ecx
	divq	%rcx
	movq	%rax, 8(%r12)
	xorl	%eax, %eax
	ret
w_timec:
	subq	$8, %rsp
	call	win_now
	addq	$8, %rsp
	testq	%r12, %r12
	je	1f
	movq	%rax, (%r12)
1:	ret
w_nanosleep:
	movq	8(%r12), %rax
	addq	$999999, %rax
	xorl	%edx, %edx
	movl	$1000000, %ecx
	divq	%rcx
	imulq	$1000, (%r12), %rcx
	addq	%rax, %rcx
	subq	$40, %rsp
	WCALL	sleep
	addq	$40, %rsp
	xorl	%eax, %eax
	ret
w_utimens:					/* r12 folder or file  r13 path or 0  r14 two times or 0 (now) */
	subq	$104, %rsp
	testq	%r13, %r13
	je	1f
	call	win_at
	movq	%r13, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	leaq	w_path(%rip), %rcx
	movl	$0x100, %edx
	movl	$7, %r8d
	xorl	%r9d, %r9d
	movl	$3, 32(%rsp)
	movl	$0x02000000, 40(%rsp)
	movq	$0, 48(%rsp)
	WCALL	create
	cmpq	$-1, %rax
	je	8f
	movq	%rax, %rsi
	jmp	2f
1:	movl	%r12d, %edi
	call	win_fd
	jc	7f
	movq	(%rax), %rsi
2:	leaq	64(%rsp), %rcx
	WCALL	now
	movq	64(%rsp), %rax
	movq	%rax, 72(%rsp)
	testq	%r14, %r14
	je	4f
	xorl	%edi, %edi
3:	movl	%edi, %ecx
	shll	$4, %ecx
	movq	8(%r14,%rcx), %rax
	cmpq	$0x3fffffff, %rax		/* now */
	je	32f
	cmpq	$0x3ffffffe, %rax		/* as it is */
	jne	31f
	movq	$0, 64(%rsp,%rdi,8)
	jmp	32f
31:	xorl	%edx, %edx
	movl	$100, %r8d
	divq	%r8
	imulq	$10000000, (%r14,%rcx), %rdx
	addq	%rdx, %rax
	movabsq	$116444736000000000, %rdx
	addq	%rdx, %rax
	movq	%rax, 64(%rsp,%rdi,8)
32:	incl	%edi
	cmpl	$2, %edi
	jb	3b
4:	movq	%rsi, %rcx
	xorl	%edx, %edx
	leaq	64(%rsp), %r8
	cmpq	$0, (%r8)
	cmoveq	(%r8), %r8
	leaq	72(%rsp), %r9
	cmpq	$0, (%r9)
	cmoveq	(%r9), %r9
	WCALL	times
	movl	%eax, %edi
	testq	%r13, %r13
	je	5f
	movq	%rsi, %rcx
	WCALL	close
5:	addq	$104, %rsp
	testl	%edi, %edi
	WE
	xorl	%eax, %eax
	ret
7:	addq	$104, %rsp
	jmp	w_badf
8:	addq	$104, %rsp
	jmp	win_err
w_rusage:
	movq	%r13, %rdi
	xorl	%eax, %eax
	movl	$18, %ecx
	cld
	rep	stosq
	ret
w_cpus:						/* a bit for each processor > 8 */
	subq	$104, %rsp
	leaq	40(%rsp), %rcx
	WCALL	sys
	movl	72(%rsp), %ecx
	addq	$104, %rsp
	cmpl	$64, %ecx
	jb	1f
	movl	$63, %ecx
1:	movl	$1, %eax
	shlq	%cl, %rax
	decq	%rax
	movq	%rax, (%r14)
	movl	$8, %eax
	ret
w_random:
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	win_touch
	subq	$40, %rsp
	movq	%r12, %rcx
	movl	%r13d, %edx
	WCALL	rand
	addq	$40, %rsp
	testb	%al, %al
	je	1f
	movq	%r13, %rax
	ret
1:	movq	$-5, %rax
	ret
w_ioctl:					/* is it a terminal, and how big is it */
	movl	%r12d, %edi
	call	win_fd
	jc	w_badf
	cmpl	$3, 8(%rax)
	jne	8f
	movq	(%rax), %rcx
	subq	$88, %rsp
	cmpl	$0x5413, %r13d
	je	1f
	leaq	40(%rsp), %rdx
	WCALL	cmode
	jmp	2f
1:	leaq	40(%rsp), %rdx
	WCALL	csize
	testl	%eax, %eax
	je	2f
	movzwl	40+16(%rsp), %ecx		/* the window: left top right bottom at 10 */
	subw	40+12(%rsp), %cx
	incl	%ecx
	movw	%cx, (%r14)
	movzwl	40+14(%rsp), %ecx
	subw	40+10(%rsp), %cx
	incl	%ecx
	movw	%cx, 2(%r14)
	movl	$0, 4(%r14)
2:	addq	$88, %rsp
	testl	%eax, %eax
	jne	w_zero
8:	movq	$-25, %rax
	ret

/* ---- memory --------------------------------------------------------------------------------------------------------------------------- */
	.section .rodata
w_prots: .byte	1, 2, 4, 4, 32, 32, 64, 64	/* nothing, r, w, rw, x, rx, wx, rwx */
	.text
w_mmap:						/* r12 where  r13 how much  r14 what is allowed  r15 flags  then the file */
	testl	$0x20, %r15d
	je	w_mapfile
	movq	%r13, %rsi
	addq	$4095, %rsi
	andq	$-4096, %rsi
	je	8f
	leaq	w_prots(%rip), %rax
	movl	%r14d, %edi
	andl	$7, %edi
	movzbl	(%rax,%rdi), %edi
	testl	$0x100000, %r15d		/* there, or nowhere */
	jne	1f
	testl	$0x10, %r15d
	jne	5f
	andq	$-65536, %r12			/* better there; or where Windows likes */
1:	subq	$40, %rsp
	movq	%r12, %rcx
	movq	%rsi, %rdx
	movl	$0x3000, %r8d
	movl	%edi, %r9d
	cmpq	$64<<20, %rsi			/* so much: only the place */
	jb	2f
	movl	$0x2000, %r8d
2:	WCALL	alloc
	addq	$40, %rsp
	testq	%rax, %rax
	jne	3f
	testl	$0x100000, %r15d
	jne	win_err
	testq	%r12, %r12
	je	win_err
	xorl	%r12d, %r12d
	jmp	1b
3:	cmpq	$64<<20, %rsi
	jb	4f
	movl	w_regn(%rip), %ecx
	cmpl	$WREG, %ecx
	jae	8f
	incl	w_regn(%rip)
	shlq	$4, %rcx
	leaq	w_reg(%rip), %rdx
	addq	%rcx, %rdx
	addq	%rax, %rsi
	movq	%rsi, 8(%rdx)
	movq	%rax, (%rdx)
4:	ret
5:	subq	$40, %rsp			/* over what there is: it is made new */
	movq	%r12, %rcx
	movq	%rsi, %rdx
	movl	$0x4000, %r8d
	WCALL	free
	movq	%r12, %rcx
	movq	%rsi, %rdx
	movl	$0x1000, %r8d
	movl	%edi, %r9d
	WCALL	alloc
	addq	$40, %rsp
	testq	%rax, %rax
	WE
	ret
8:	movq	$-12, %rax
	ret
/* a file: what it has now is read to memory of ours. One that has to change the file is not here */
w_mapfile:
	movl	-40(%rbp), %edi
	call	win_fd
	jc	w_badf
	testl	$1, %r15d
	je	1f
	testl	$2, %r14d
	je	1f
	movq	$-19, %rax
	ret
1:	pushq	%r14
	pushq	%r15
	orl	$2, %r14d
	orl	$0x20, %r15d
	subq	$8, %rsp
	call	w_mmap
	addq	$8, %rsp
	popq	%r15
	popq	%r14
	testq	%rax, %rax
	js	3f
	pushq	%rax
	pushq	%r14
	movl	-40(%rbp), %r12d
	movq	%r13, %r14
	movq	%rax, %r13
	movq	-48(%rbp), %r15
	subq	$8, %rsp
	call	w_pread
	addq	$8, %rsp
	movq	%r14, %rsi			/* how much */
	popq	%r14
	popq	%r12
	testq	%rax, %rax
	js	4f
	testl	$2, %r14d
	jne	2f
	leaq	w_prots(%rip), %rax
	andl	$7, %r14d
	movzbl	(%rax,%r14), %r8d
	subq	$56, %rsp
	movq	%r12, %rcx
	movq	%rsi, %rdx
	leaq	40(%rsp), %r9
	WCALL	prot
	addq	$56, %rsp
2:	movq	%r12, %rax
3:	ret
4:	ret
w_mprotect:
	leaq	w_prots(%rip), %rax
	movl	%r14d, %edi
	andl	$7, %edi
	movzbl	(%rax,%rdi), %r8d
	subq	$56, %rsp
	movq	%r12, %rcx
	movq	%r13, %rdx
	leaq	40(%rsp), %r9
	WCALL	prot
	addq	$56, %rsp
	testl	%eax, %eax
	WE
	xorl	%eax, %eax
	ret
w_munmap:
	leaq	w_reg(%rip), %rsi		/* a whole one of the big ones is given back; of a part, what is in it */
	movl	w_regn(%rip), %edi
	leaq	(%r12,%r13), %rdx
1:	decl	%edi
	js	3f
	cmpq	(%rsi), %r12
	jb	2f
	cmpq	8(%rsi), %r12
	jb	4f
2:	addq	$16, %rsi
	jmp	1b
3:	xorl	%edx, %edx			/* one of the others: all of it */
	movl	$0x8000, %r8d
	jmp	5f
4:	movq	8(%rsi), %rcx
	addq	$4095, %rdx
	andq	$-4096, %rdx
	cmpq	%rcx, %rdx
	jb	41f
	cmpq	(%rsi), %r12
	jne	41f
	movq	$0, (%rsi)
	movq	$0, 8(%rsi)
	jmp	3b
41:	movq	%r13, %rdx
	movl	$0x4000, %r8d
5:	movq	%r12, %rcx
	subq	$40, %rsp
	WCALL	free
	addq	$40, %rsp
	xorl	%eax, %eax
	ret
w_msync:					/* is it there? */
	subq	$88, %rsp
	movq	%r12, %rcx
	leaq	40(%rsp), %rdx
	movl	$48, %r8d
	WCALL	query
	movl	40+32(%rsp), %ecx
	addq	$88, %rsp
	testq	%rax, %rax
	je	8b
	cmpl	$0x10000, %ecx
	je	8b
	xorl	%eax, %eax
	ret
w_brkc:	cmpq	$0, w_brk0(%rip)
	jne	1f
	pushq	%r12
	subq	$8, %rsp
	subq	$8, %rsp
	movabsq	$0x10000000000, %r12		/* 16 GB of places, below where the images go, as in Linux; or where there is room */
	movabsq	$16<<30, %r13
	movl	$3, %r14d
	movl	$0x100022, %r15d
	call	w_mmap
	testq	%rax, %rax
	jns	11f
	xorl	%r12d, %r12d
	movl	$0x22, %r15d
	call	w_mmap
11:
	addq	$16, %rsp
	popq	%r12
	testq	%rax, %rax
	js	2f
	movq	%rax, w_brk0(%rip)
	movq	%rax, w_brk(%rip)
1:	cmpq	w_brk0(%rip), %r12
	jb	2f
	movabsq	$16<<30, %rcx
	addq	w_brk0(%rip), %rcx
	cmpq	%rcx, %r12
	ja	2f
	movq	%r12, w_brk(%rip)
2:	movq	w_brk(%rip), %rax
	ret
w_sigaction:					/* 0 who  8 flags  16 how it comes back  24 which wait */
	cmpl	$32, %r12d
	jae	3f
	leaq	w_sig(%rip), %rcx
	movq	(%rcx,%r12,8), %rax
	testq	%r13, %r13
	je	1f
	movq	(%r13), %rdx
	movq	%rdx, (%rcx,%r12,8)
1:	testq	%r14, %r14
	je	2f
	movq	%rax, (%r14)
	movq	$0, 8(%r14)
	movq	$0, 16(%r14)
	movq	$0, 24(%r14)
2:	xorl	%eax, %eax
	ret
3:	movq	$-22, %rax
	ret
w_altstack:
	testq	%r12, %r12
	je	w_zero
	movq	(%r12), %rax
	addq	16(%r12), %rax
	andq	$-16, %rax
	movq	%rax, w_alt(%rip)
	xorl	%eax, %eax
	ret

/* ---- pipes, and who has something to say ---------------------------------------------------------------------------------------------- */
w_pipe:						/* r12 two numbers */
	subq	$72, %rsp
	leaq	40(%rsp), %rcx
	leaq	48(%rsp), %rdx
	xorl	%r8d, %r8d
	movl	$65536, %r9d
	WCALL	pipe
	testl	%eax, %eax
	je	8f
	call	win_newfd
	jc	7f
	movq	40(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	$4, 8(%rax)
	movl	%edx, (%r12)
	call	win_newfd
	jc	7f
	movq	48(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	$4, 8(%rax)
	movl	$1, 12(%rax)
	movl	%edx, 4(%r12)
	addq	$72, %rsp
	xorl	%eax, %eax
	ret
7:	addq	$72, %rsp
	jmp	w_many
8:	addq	$72, %rsp
	jmp	win_err
/* r12 rows of 8: 0 file  4 what is asked (1 to read, 4 to write)  6 what there is;  r13 how many  r14 ms, less than 0 no end. Windows cannot wait for a
 * pipe: it is asked again and again, each time a bit later */
w_poll:	subq	$104, %rsp
	xorl	%r15d, %r15d			/* ms that went */
	leaq	72(%rsp), %rcx
	WCALL	now
1:	xorl	%esi, %esi
	xorl	%edi, %edi			/* how many have something */
2:	cmpl	%r13d, %esi
	jge	6f
	movw	$0, 6(%r12,%rsi,8)
	movl	(%r12,%rsi,8), %eax
	testl	%eax, %eax
	js	5f
	pushq	%rdi
	movl	%eax, %edi
	call	win_fd
	popq	%rdi
	movl	$32, %edx			/* it is not open */
	jc	4f
	movzwl	4(%r12,%rsi,8), %edx
	movl	8(%rax), %ecx
	cmpl	$4, %ecx
	je	3f
	cmpl	$5, %ecx
	jne	33f
	movq	(%rax), %rax
	movq	%rax, 80(%rsp)
	xorl	%ecx, %ecx
	testl	$1, %edx
	je	34f
	orl	$0x100, %ecx
34:	testl	$4, %edx
	je	35f
	orl	$0x10, %ecx
35:	movw	%cx, 88(%rsp)
	movw	$0, 90(%rsp)
	leaq	80(%rsp), %rcx
	movl	$1, %edx
	xorl	%r8d, %r8d
	call	*ws_WSAPoll(%rip)
	xorl	%edx, %edx
	testl	%eax, %eax
	jle	4f
	movzwl	90(%rsp), %ecx
	testl	$0x100, %ecx
	je	36f
	orl	$1, %edx
36:	testl	$0x10, %ecx
	je	37f
	orl	$4, %edx
37:	testl	$1, %ecx			/* it went wrong, or the other one is not there: whoever reads or writes will know */
	je	38f
	orl	$8, %edx
38:	testl	$2, %ecx
	je	4f
	orl	$16, %edx
	jmp	4f
33:
	cmpl	$3, %ecx
	jne	31f
	testl	$1, %edx			/* the console: a key */
	je	31f
	movq	(%rax), %rcx
	xorl	%edx, %edx
	WCALL	wait
	movzwl	4(%r12,%rsi,8), %edx
	testl	%eax, %eax
	je	31f
	andl	$-2, %edx
31:	andl	$5, %edx			/* a file is always ready */
	jmp	4f
3:	andl	$4, %edx
	testw	$1, 4(%r12,%rsi,8)
	je	4f
	movl	%edx, 88(%rsp)
	movq	(%rax), %rcx
	xorl	%edx, %edx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	leaq	80(%rsp), %rax
	movl	$0, 80(%rsp)
	movq	%rax, 32(%rsp)
	movq	$0, 40(%rsp)
	WCALL	peek
	movl	88(%rsp), %edx
	testl	%eax, %eax
	jne	32f
	orl	$16, %edx			/* the other side is closed */
	jmp	4f
32:	cmpl	$0, 80(%rsp)
	je	4f
	orl	$1, %edx
4:	testl	%edx, %edx
	je	5f
	movw	%dx, 6(%r12,%rsi,8)
	incl	%edi
5:	incl	%esi
	jmp	2b
6:	movl	%edi, %eax
	testl	%edi, %edi
	jne	9f
	testl	%r14d, %r14d
	je	9f
	js	7f
	leaq	64(%rsp), %rcx
	WCALL	now
	movq	64(%rsp), %rax
	subq	72(%rsp), %rax
	xorl	%edx, %edx
	movl	$10000, %ecx
	divq	%rcx
	movl	%eax, %ecx
	xorl	%eax, %eax
	cmpl	%r14d, %ecx
	jge	9f
7:	incl	%r15d
	xorl	%ecx, %ecx
	cmpl	$20, %r15d
	jb	8f
	movl	$1, %ecx
	cmpl	$200, %r15d
	jb	8f
	movl	$10, %ecx
8:	WCALL	sleep
	jmp	1b
9:	addq	$104, %rsp
	ret
/* a file that has no name for others: it is gone when it is closed */
w_memfd:
	call	win_newfd
	jc	w_many
	movq	%rax, %r14
	movl	%edx, %r15d
	subq	$72, %rsp
	movl	$4000, %ecx
	leaq	w_path(%rip), %rdx
	WCALL	temp
	leaq	w_path(%rip), %rdi
	leaq	(%rdi,%rax,2), %rdi
	WCALL	pid
	movl	%eax, %esi
	movl	$'l'|'y'<<16, (%rdi)
	movl	$'n'|'_'<<16, 4(%rdi)
	addq	$8, %rdi
	call	8f
	movw	$'_', (%rdi)
	addq	$2, %rdi
	incl	w_memn(%rip)
	movl	w_memn(%rip), %esi
	call	8f
	movw	$0, (%rdi)
	leaq	w_path(%rip), %rcx
	movl	$0xc0000000, %edx
	movl	$7, %r8d
	xorl	%r9d, %r9d
	movl	$2, 32(%rsp)
	movl	$0x04000100, 40(%rsp)
	movq	$0, 48(%rsp)
	WCALL	create
	addq	$72, %rsp
	cmpq	$-1, %rax
	WE
	movq	%rax, (%r14)
	movl	$1, 8(%r14)
	movl	$2, 12(%r14)
	movl	%r15d, %eax
	ret
8:	movl	$8, %ecx			/* esi with 8 letters */
81:	roll	$4, %esi
	movl	%esi, %eax
	andl	$15, %eax
	addl	$'a', %eax
	movw	%ax, (%rdi)
	addq	$2, %rdi
	decl	%ecx
	jne	81b
	ret

/* ---- other processes -------------------------------------------------------------------------------------------------------------------- */
	.set	CX, 80				/* of a w_fork: 0 bytes of the stack  8 rbp  16 rbx  24 env_n  32 call_depth  40 bytes of its variables  48 environ
						 * 56 how much memory  64 where the stack was;  then the stack, the variables, the files (64 each) */
w_fork:	movl	w_deep(%rip), %eax
	cmpl	$15, %eax
	jae	w_many
	leaq	-88(%rbp), %rsi			/* from what win_sys keeps on: rbx says where the xmm are, below that */
	cmpq	%rbx, %rsi
	cmovaq	%rbx, %rsi
	movq	w_top(%rip), %r12
	subq	%rsi, %r12			/* bytes of the stack */
	movslq	env_n(%rip), %r13
	imulq	$48, %r13, %r13
	leaq	CX+WFDS*64+4096(%r12,%r13), %r14
	pushq	%rsi
	subq	$32, %rsp
	xorl	%ecx, %ecx
	movq	%r14, %rdx
	movl	$0x3000, %r8d
	movl	$4, %r9d
	WCALL	alloc
	addq	$32, %rsp
	popq	%rsi
	testq	%rax, %rax
	WE
	movq	%rax, %r15
	movq	%r12, (%r15)
	movq	%rbp, 8(%r15)
	movq	%rbx, 16(%r15)
	movslq	env_n(%rip), %rcx
	movq	%rcx, 24(%r15)
	movslq	call_depth(%rip), %rcx
	movq	%rcx, 32(%r15)
	movq	%r13, 40(%r15)
	movq	%rsi, 64(%r15)
	leaq	CX(%r15), %rdi
	movq	%r12, %rcx
	cld
	rep	movsb
	movq	env(%rip), %rsi
	movq	%r13, %rcx
	rep	movsb
	leaq	w_fd(%rip), %rsi
	movl	$WFDS, %edx
1:	movl	$8, %ecx
	rep	movsq
	addq	$WFD-64, %rsi
	decl	%edx
	jne	1b
	xorl	$1, w_envk(%rip)		/* the environment that the first one will find: a copy */
	leaq	w_envs(%rip), %rdi
	cmpl	$0, w_envk(%rip)
	je	2f
	addq	$8*8192, %rdi
2:	movq	%rdi, 48(%r15)
	movq	environ(%rip), %rsi
	movl	$8190, %ecx
3:	movq	(%rsi), %rax
	movq	%rax, (%rdi)
	addq	$8, %rsi
	addq	$8, %rdi
	testq	%rax, %rax
	je	4f
	decl	%ecx
	jne	3b
	movq	$0, (%rdi)
4:	movl	w_deep(%rip), %ecx
	leaq	w_ctx(%rip), %rax
	movq	%r15, (%rax,%rcx,8)
	shlq	$13, %rcx			/* and its folder */
	leaq	w_dirs(%rip), %rdx
	addq	%rcx, %rdx
	movl	$4000, %ecx
	subq	$40, %rsp
	WCALL	cwd
	addq	$40, %rsp
	incl	w_deep(%rip)
	xorl	%eax, %eax			/* this is the new one now */
	ret
/* the new one has ended, eax how (as wait says it): the first one goes on */
win_ended:
	movl	%eax, %r13d
	decl	w_fake(%rip)
	movl	w_fake(%rip), %r12d
	addl	$0x40000000, %r12d		/* a number that nobody has */
	xorl	%r14d, %r14d
/* and here it is r12d, with the handle r14 */
win_back:
	leaq	w_kid(%rip), %rax
	movl	$WKIDS, %ecx
1:	cmpl	$0, 8(%rax)
	je	2f
	addq	$32, %rax
	decl	%ecx
	jne	1b
	jmp	3f
2:	movq	%r14, (%rax)
	movl	%r12d, 8(%rax)
	movl	$0, 12(%rax)
	testq	%r14, %r14
	jne	3f
	movl	$1, 12(%rax)
	movl	%r13d, 16(%rax)
3:	/* what it opened is closed */
	leaq	w_fd(%rip), %rsi
	movl	$WFDS, %edi
4:	cmpl	$0, 8(%rsi)
	je	5f
	movl	36(%rsi), %eax
	cmpl	w_deep(%rip), %eax
	jne	5f
	movl	8(%rsi), %eax
	movl	%eax, w_shutkind(%rip)
	movq	(%rsi), %rcx
	subq	$40, %rsp
	andq	$-16, %rsp
	call	win_shut
	addq	$40, %rsp
5:	addq	$WFD, %rsi
	decl	%edi
	jne	4b
	decl	w_deep(%rip)
	movl	w_deep(%rip), %ecx
	leaq	w_ctx(%rip), %rax
	movq	(%rax,%rcx,8), %r15
	shlq	$13, %rcx
	leaq	w_dirs(%rip), %rax
	addq	%rax, %rcx
	subq	$40, %rsp
	WCALL	chdir
	addq	$40, %rsp
	movq	48(%r15), %rax
	movq	%rax, environ(%rip)
	movq	$0, env_own(%rip)
	movq	24(%r15), %rax
	movl	%eax, env_n(%rip)
	movq	32(%r15), %rax
	movl	%eax, call_depth(%rip)
	movq	(%r15), %rcx
	leaq	CX(%r15,%rcx), %rsi
	movq	env(%rip), %rdi
	movq	40(%r15), %rcx
	cld
	rep	movsb
	leaq	w_fd(%rip), %rdi
	movl	$WFDS, %edx
6:	movl	$8, %ecx
	rep	movsq
	addq	$WFD-64, %rdi
	decl	%edx
	jne	6b
	/* and the stack: nothing may be in it below where it was */
	movq	64(%r15), %rdi
	leaq	-1024(%rdi), %rsp
	andq	$-16, %rsp
	leaq	CX(%r15), %rsi
	movq	(%r15), %rcx
	rep	movsb
	movq	8(%r15), %rbp
	movq	16(%r15), %rbx
	movq	%r15, %rcx
	xorl	%edx, %edx
	movl	$0x8000, %r8d
	subq	$32, %rsp
	WCALL	free
	movslq	%r12d, %rax
	jmp	win_sys_out
/* r12 the path  r13 the arguments  r14 the environment. It only comes back when it cannot be */
w_exec:	subq	$264, %rsp			/* 80 STARTUPINFO (104)  192 what comes back (24)  216 our copies of 0 1 2  240 1 it is the shell */
	movl	$0, 240(%rsp)
	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_again(%rip), %rdx		/* this same program, with what it was started with */
	call	.Lwp_is
	popq	%rbx
	jne	11f
	xorl	%ecx, %ecx
	leaq	w_path(%rip), %rdx
	movl	$4000, %r8d
	WCALL	self
	WCALL	cmd
	leaq	w_cmd(%rip), %rdi
	movl	$32000, %ecx
10:	movw	(%rax), %dx
	movw	%dx, (%rdi)
	addq	$2, %rax
	addq	$2, %rdi
	testw	%dx, %dx
	je	6f
	decl	%ecx
	jne	10b
	movw	$0, -2(%rdi)
	jmp	6f
11:	pushq	%rbx
	movq	%r12, %rbx
	leaq	w_shell(%rip), %rdx
	call	.Lwp_is
	popq	%rbx
	jne	1f
	movl	$1, 240(%rsp)
	leaq	w_path(%rip), %rcx
	movl	$4000, %edx
	WCALL	sysdir
	leaq	w_path(%rip), %rdi
	leaq	(%rdi,%rax,2), %rdi
	leaq	w_cmdexe(%rip), %rsi
	movl	$18, %ecx
	cld
	rep	movsb
	jmp	3f
1:	movq	%r12, %rdi
	leaq	w_path(%rip), %rsi
	call	win_path
	leaq	w_path(%rip), %rcx
	WCALL	attr
	cmpl	$-1, %eax
	je	2f
	testl	$16, %eax
	je	3f
2:	leaq	w_path(%rip), %rdi		/* with .exe */
21:	cmpw	$0, (%rdi)
	leaq	2(%rdi), %rdi
	jne	21b
	movabsq	$0x006500780065002e, %rax
	movq	%rax, -2(%rdi)
	movw	$0, 6(%rdi)
	leaq	w_path(%rip), %rcx
	WCALL	attr
	cmpl	$-1, %eax
	je	8f
	testl	$16, %eax
	jne	8f
3:	/* the arguments in one text, so that the other one reads them as they are */
	leaq	w_cmd(%rip), %rdi
	cmpl	$0, 240(%rsp)
	je	4f
	leaq	w_cmdargs(%rip), %rsi
	movl	$26, %ecx
	cld
	rep	movsb
	movq	16(%r13), %rsi			/* sh -c text */
	call	.Lwx_wide
	movw	$'"', (%rdi)
	movw	$0, 2(%rdi)
	jmp	6f
4:	xorl	%r15d, %r15d
5:	movq	(%r13,%r15,8), %rsi
	testq	%rsi, %rsi
	je	59f
	testl	%r15d, %r15d
	je	51f
	movw	$' ', (%rdi)
	addq	$2, %rdi
51:	call	.Lwx_arg
	incl	%r15d
	jmp	5b
59:	movw	$0, (%rdi)
6:	leaq	w_block(%rip), %rdi		/* the environment: one after another, and two zeros */
	xorl	%r15d, %r15d
61:	movq	(%r14,%r15,8), %rsi
	testq	%rsi, %rsi
	je	63f
	incl	%r15d
	movabsq	$'L'|'Y'<<8|'N'<<16|'_'<<24|'F'<<32|'D'<<40|'S'<<48|'='<<56, %rax
	cmpq	%rax, (%rsi)
	je	61b
	leaq	w_block+262144-70000(%rip), %rax
	cmpq	%rax, %rdi
	jae	61b
	pushq	%rdi
	pushq	%rdi
	call	.Lwx_wide
	popq	%rcx
	popq	%rcx
	addq	$2, %rdi
	movabsq	$'P'|'A'<<16|'T'<<32|'H'<<48, %rax
	cmpq	%rax, (%rcx)
	jne	61b
	cmpw	$'=', 8(%rcx)
	jne	61b
	leaq	10(%rcx), %rcx
	call	.Lwx_paths
	jmp	61b
63:	leaq	w_kinds(%rip), %rsi		/* and which of its three files are connections: the other one could not know */
	movl	$8, %ecx
	cld
	rep	movsw
	leaq	w_fd(%rip), %rsi
	movl	$3, %ecx
64:	movl	8(%rsi), %eax
	addl	$'0', %eax
	movw	%ax, (%rdi)
	addq	$2, %rdi
	addq	$WFD, %rsi
	decl	%ecx
	jne	64b
	movq	$0, w_far(%rip)
	leaq	w_fd(%rip), %rsi		/* a connection goes by another way: what tells of it is made for that process, when it is there */
	cmpl	$5, 8(%rsi)
	je	65f
	cmpl	$5, WFD+8(%rsi)
	je	65f
	cmpl	$5, 2*WFD+8(%rsi)
	jne	68f
65:	leaq	216(%rsp), %rcx			/* reads  224 writes */
	leaq	224(%rsp), %rdx
	leaq	80(%rsp), %r8
	movl	$24, (%r8)
	movq	$0, 8(%r8)
	movl	$1, 16(%r8)
	movl	$8192, %r9d
	pushq	%rdi
	subq	$8, %rsp
	subq	$32, %rsp
	WCALL	pipe
	addq	$32, %rsp
	addq	$8, %rsp
	popq	%rdi
	movq	224(%rsp), %rax
	movq	%rax, w_far(%rip)
	movq	216(%rsp), %rax
	movq	%rax, w_near(%rip)
	movl	$8, %ecx			/* and its number, 8 digits */
66:	roll	$4, %eax
	movl	%eax, %edx
	andl	$15, %edx
	addl	$'A', %edx
	movw	%dx, (%rdi)
	addq	$2, %rdi
	decl	%ecx
	jne	66b
68:	movw	$0, (%rdi)
	addq	$2, %rdi
	movl	$0, (%rdi)
	/* its three files */
	leaq	80(%rsp), %rdi
	xorl	%eax, %eax
	movl	$20, %ecx
	cld
	rep	stosq
	movl	$104, 80(%rsp)
	movl	$0x100, 80+60(%rsp)
	leaq	w_fd(%rip), %rsi
	xorl	%edi, %edi
7:	movq	$0, 216(%rsp,%rdi,8)
	cmpl	$0, 8(%rsi)
	je	71f
	cmpl	$5, 8(%rsi)
	je	71f
	movq	$-1, %rcx
	movq	(%rsi), %rdx
	movq	%rcx, %r8
	leaq	216(%rsp,%rdi,8), %r9
	movl	$0, 32(%rsp)
	movl	$1, 40(%rsp)			/* these go with it, and no others */
	movl	$2, 48(%rsp)
	WCALL	dup
	movq	216(%rsp,%rdi,8), %rax
	movq	%rax, 80+80(%rsp,%rdi,8)
71:	addq	$WFD, %rsi
	incl	%edi
	cmpl	$3, %edi
	jb	7b
	leaq	w_path(%rip), %rcx
	leaq	w_cmd(%rip), %rdx
	xorl	%r8d, %r8d
	xorl	%r9d, %r9d
	movl	$1, 32(%rsp)
	movl	$0x400, 40(%rsp)
	leaq	w_block(%rip), %rax
	movq	%rax, 48(%rsp)
	movq	$0, 56(%rsp)
	leaq	80(%rsp), %rax
	movq	%rax, 64(%rsp)
	leaq	192(%rsp), %rax
	movq	%rax, 72(%rsp)
	WCALL	start
	movl	%eax, %esi
	WCALL	error
	movl	%eax, 244(%rsp)
	xorl	%edi, %edi
72:	movq	216(%rsp,%rdi,8), %rcx
	testq	%rcx, %rcx
	je	73f
	WCALL	close
73:	incl	%edi
	cmpl	$3, %edi
	jb	72b
	cmpq	$0, w_far(%rip)
	je	77f
	leaq	w_fd(%rip), %rdi
	testl	%esi, %esi
	je	76f
74:	cmpl	$5, 8(%rdi)
	jne	75f
	movq	(%rdi), %rcx
	movl	208(%rsp), %edx
	leaq	w_proto(%rip), %r8
	call	*ws_WSADuplicateSocketW(%rip)
	movq	w_far(%rip), %rcx
	leaq	w_proto(%rip), %rdx
	movl	$640, %r8d
	leaq	216(%rsp), %r9
	movq	$0, 32(%rsp)
	WCALL	write
75:	addq	$WFD, %rdi
	leaq	w_fd+3*WFD(%rip), %rax
	cmpq	%rax, %rdi
	jb	74b
76:	movq	w_far(%rip), %rcx
	WCALL	close
	movq	w_near(%rip), %rcx
	WCALL	close
77:	testl	%esi, %esi
	je	9f
	movq	200(%rsp), %rcx
	WCALL	close
	movq	192(%rsp), %r14
	movl	208(%rsp), %r12d
	addq	$264, %rsp
	cmpl	$0, w_deep(%rip)
	jne	win_back
	/* nobody waits for us but who called us: we are that program until it ends */
	subq	$40, %rsp
	movq	%r14, %rcx
	movl	$-1, %edx
	WCALL	wait
	movq	%r14, %rcx
	leaq	32(%rsp), %rdx
	WCALL	code
	movl	32(%rsp), %ecx
	WCALL	exit
8:	addq	$264, %rsp
	movq	$-2, %rax
	ret
9:	movl	244(%rsp), %eax
	addq	$264, %rsp
	movq	$-8, %rax			/* it is no program */
	ret
	.section .rodata
	.balign	2
w_cmdexe: .short '\\','c','m','d','.','e','x','e',0
w_cmdargs: .short 'c','m','d',' ','/','d',' ','/','s',' ','/','c',' '
	.short	'"'
w_shell: .string "/bin/sh"
w_again: .string "/proc/self/again"
	.balign	2
w_kinds: .short	'L','Y','N','_','F','D','S','=',0
	.text
/* the text rsi goes to rdi with 16 bits each letter, and a zero; rdi is where the zero is */
.Lwx_wide:
	pushq	%rsi
	subq	$64, %rsp
	pushq	%rbp
	movq	%rsp, %rbp
	andq	$-16, %rsp
	subq	$64, %rsp
	movl	$65001, %ecx
	xorl	%edx, %edx
	movq	%rsi, %r8
	movl	$-1, %r9d
	movq	%rdi, 32(%rsp)
	movl	$32000, 40(%rsp)
	WCALL	wide
	movq	%rbp, %rsp
	popq	%rbp
	addq	$64, %rsp
	popq	%rsi
	testl	%eax, %eax
	jne	1f
	movw	$0, (%rdi)
	ret
1:	cltq
	leaq	-2(%rdi,%rax,2), %rdi
	ret
/* the argument rsi goes to rdi, between " " when it has to be: \ are doubled before a " */
.Lwx_arg:
	pushq	%r12
	pushq	%r13
	leaq	w_utf(%rip), %r12
	pushq	%rdi
	movq	%r12, %rdi
	cmpb	$'/', (%rsi)			/* /c/x is C:/x for others */
	jne	1f
	movzbl	1(%rsi), %eax
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	ja	1f
	cmpb	$'/', 2(%rsi)
	jne	1f
	movzbl	1(%rsi), %eax
	movw	%ax, (%rdi)
	movw	$':', 2(%rdi)
	addq	$4, %rdi
	addq	$2, %rsi
1:	call	.Lwx_wide
	popq	%rdi
	xorl	%r13d, %r13d			/* does it need them? */
	movq	%r12, %rcx
	cmpw	$0, (%rcx)
	je	3f
2:	movzwl	(%rcx), %eax
	addq	$2, %rcx
	testl	%eax, %eax
	je	4f
	cmpl	$' ', %eax
	je	3f
	cmpl	$9, %eax
	je	3f
	cmpl	$10, %eax
	je	3f
	cmpl	$'"', %eax
	jne	2b
3:	movl	$1, %r13d
	movw	$'"', (%rdi)
	addq	$2, %rdi
4:	xorl	%ecx, %ecx			/* how many \ before this one */
5:	movzwl	(%r12), %eax
	addq	$2, %r12
	testl	%eax, %eax
	je	8f
	cmpl	$'\\', %eax
	je	6f
	cmpl	$'"', %eax
	jne	7f
51:	movw	$'\\', (%rdi)			/* one more for each one, and one for it */
	addq	$2, %rdi
	decl	%ecx
	jns	51b
	jmp	7f
6:	incl	%ecx
	movw	%ax, (%rdi)
	addq	$2, %rdi
	jmp	5b
7:	xorl	%ecx, %ecx
	movw	%ax, (%rdi)
	addq	$2, %rdi
	jmp	5b
8:	testl	%r13d, %r13d
	je	9f
81:	decl	%ecx
	js	82f
	movw	$'\\', (%rdi)
	addq	$2, %rdi
	jmp	81b
82:	movw	$'"', (%rdi)
	addq	$2, %rdi
9:	popq	%r13
	popq	%r12
	ret
/* /c/a:/d/b at rcx, 16 bits each, is c:\a;d:\b */
.Lwx_paths:
1:	cmpw	$'/', (%rcx)
	jne	2f
	movzwl	2(%rcx), %eax
	orl	$32, %eax
	subl	$'a', %eax
	cmpl	$25, %eax
	ja	2f
	movzwl	4(%rcx), %eax
	cmpl	$'/', %eax
	jne	2f
	movzwl	2(%rcx), %eax
	movw	%ax, (%rcx)
	movw	$':', 2(%rcx)
	addq	$4, %rcx
2:	movzwl	(%rcx), %eax
	testl	%eax, %eax
	je	9f
	addq	$2, %rcx
	cmpl	$'/', %eax
	jne	3f
	movw	$'\\', -2(%rcx)
3:	cmpl	$':', %eax
	jne	2b
	movw	$';', -2(%rcx)
	jmp	1b
9:	ret
/* r12 which one (-1 any)  r13 where to say how it ended  r14 1 without waiting */
w_wait:	subq	$8*64+56, %rsp
1:	xorl	%edi, %edi			/* those that still go on */
	xorl	%ecx, %ecx
	leaq	w_kid(%rip), %rsi
2:	movl	8(%rsi), %eax
	testl	%eax, %eax
	je	4f
	testl	%r12d, %r12d
	jle	3f
	cmpl	%r12d, %eax
	jne	4f
3:	cmpl	$1, 12(%rsi)
	je	7f
	cmpl	$64, %edi
	jae	4f
	movq	(%rsi), %rax
	movq	%rax, 40(%rsp,%rdi,8)
	incl	%edi
4:	addq	$32, %rsi
	incl	%ecx
	cmpl	$WKIDS, %ecx
	jb	2b
	movq	$-10, %rax			/* there is none */
	testl	%edi, %edi
	je	9f
	movl	%edi, %ecx
	leaq	40(%rsp), %rdx
	xorl	%r8d, %r8d
	movl	$-1, %r9d
	testl	$1, %r14d
	je	5f
	xorl	%r9d, %r9d
5:	WCALL	waits
	cmpl	$258, %eax
	jne	6f
	xorl	%eax, %eax
	jmp	9f
6:	cmpl	%edi, %eax
	movq	$-10, %rcx
	cmovaeq	%rcx, %rax
	jae	9f
	movq	40(%rsp,%rax,8), %r15
	leaq	w_kid(%rip), %rsi
61:	cmpq	%r15, (%rsi)
	jne	62f
	cmpl	$0, 8(%rsi)
	jne	63f
62:	addq	$32, %rsi
	jmp	61b
63:	movq	%r15, %rcx
	leaq	40(%rsp), %rdx
	WCALL	code
	movl	40(%rsp), %eax
	movzbl	%al, %ecx
	shll	$8, %ecx
	cmpl	$0x40000009, %eax		/* we killed it */
	jne	64f
	movl	$9, %ecx
64:	cmpl	$0xc0000005, %eax
	jne	65f
	movl	$11, %ecx
65:	movl	%ecx, 16(%rsi)
	movl	$1, 12(%rsi)
	movq	%r15, %rcx
	WCALL	close
	movq	$0, (%rsi)
7:	movl	8(%rsi), %eax
	movl	$0, 8(%rsi)
	testq	%r13, %r13
	je	9f
	movl	16(%rsi), %ecx
	movl	%ecx, (%r13)
9:	addq	$8*64+56, %rsp
	ret
w_killc:					/* r12 which one, less than 0 the group that it leads  r13 with what */
	movl	%r12d, %eax
	negl	%eax
	cmovsl	%r12d, %eax
	leaq	w_kid(%rip), %rsi
	movl	$WKIDS, %ecx
1:	cmpl	%eax, 8(%rsi)
	je	2f
	addq	$32, %rsi
	decl	%ecx
	jne	1b
	subq	$40, %rsp
	movl	%eax, %edi
	WCALL	pid
	cmpl	%eax, %edi
	jne	3f
	testl	%r13d, %r13d
	je	4f
	leal	128(%r13), %ecx			/* ourselves */
	WCALL	exit
3:	addq	$40, %rsp
	movq	$-3, %rax
	ret
4:	addq	$40, %rsp
	jmp	w_zero
2:	testl	%r13d, %r13d
	je	w_zero
	cmpl	$1, 12(%rsi)
	je	w_zero
	movq	(%rsi), %rcx
	movl	$0x40000009, %edx
	subq	$40, %rsp
	WCALL	kill
	addq	$40, %rsp
	xorl	%eax, %eax
	ret

/* ---- the network: ws2_32.dll, that is asked for when somebody makes the first connection --------------------------------------------------- */
	.section .rodata
wsn_dll: .string "ws2_32.dll"
wsn_ip:	.string	"iphlpapi.dll"
wsn_ipf: .string "GetNetworkParams"
wsn_cr:	.string	"crypt32.dll"
wsn_open: .string "CertOpenSystemStoreA"
wsn_enum: .string "CertEnumCertificatesInStore"
wsn_root: .string "ROOT"
wsn_all:
	.string	"WSAStartup"
	.string	"WSAGetLastError"
	.string	"socket"
	.string	"connect"
	.string	"accept"
	.string	"send"
	.string	"sendto"
	.string	"recv"
	.string	"recvfrom"
	.string	"shutdown"
	.string	"bind"
	.string	"listen"
	.string	"getsockname"
	.string	"getpeername"
	.string	"setsockopt"
	.string	"getsockopt"
	.string	"ioctlsocket"
	.string	"closesocket"
	.string	"WSAPoll"
	.string	"WSADuplicateSocketW"
	.string	"WSASocketW"
	.byte	0
w_neterrs: .short 10035,11, 10036,115, 10037,114, 10061,111, 10060,110, 10051,101, 10065,113, 10048,98, 10013,13, 10054,104, 10053,103, 10057,107, 10049,99, 10047,97
	.short	10022,22, 10038,88, 10040,90, 10043,93, 10055,105, 10056,106, 10058,108, 10004,4, 10009,9, 10014,14, 10024,24, 0,5
	.section .bss.core,"aw",@nobits
	.balign	8
ws_all:
ws_WSAStartup: .skip 8
ws_WSAGetLastError: .skip 8
ws_socket: .skip 8
ws_connect: .skip 8
ws_accept: .skip 8
ws_send: .skip 8
ws_sendto: .skip 8
ws_recv: .skip 8
ws_recvfrom: .skip 8
ws_shutdown: .skip 8
ws_bind: .skip 8
ws_listen: .skip 8
ws_getsockname: .skip 8
ws_getpeername: .skip 8
ws_setsockopt: .skip 8
ws_getsockopt: .skip 8
ws_ioctlsocket: .skip 8
ws_closesocket: .skip 8
ws_WSAPoll: .skip 8
ws_WSADuplicateSocketW: .skip 8
ws_WSASocketW: .skip 8
w_proto: .skip 640
w_far:	.skip	8				/* the other end of the pipe of w_exec */
ws_there: .skip 8
	.text
/* it is there after this. As any other: rsp a multiple of 16 less 8 */
win_net:
	cmpl	$0, ws_there(%rip)
	jne	9f
	WIN	464
	pushq	%rsi
	pushq	%rdi
	subq	$32, %rsp
	leaq	wsn_dll(%rip), %rcx
	WCALL	load
	movq	%rax, -8(%rbp)
	leaq	wsn_all(%rip), %rsi
	leaq	ws_all(%rip), %rdi
1:	cmpb	$0, (%rsi)
	je	3f
	movq	-8(%rbp), %rcx
	movq	%rsi, %rdx
	WCALL	proc
	movq	%rax, (%rdi)
	addq	$8, %rdi
2:	incq	%rsi
	cmpb	$0, -1(%rsi)
	jne	2b
	jmp	1b
3:	movl	$0x202, %ecx
	leaq	48(%rsp), %rdx
	call	*ws_WSAStartup(%rip)
	movl	$1, ws_there(%rip)
	addq	$32, %rsp
	popq	%rdi
	popq	%rsi
	WOUT
9:	ret
/* what went wrong > rax less than 0 */
win_neterr:
	subq	$40, %rsp
	call	*ws_WSAGetLastError(%rip)
	addq	$40, %rsp
	call	win_neterr1
	negq	%rax
	ret
win_neterr1:					/* eax as Windows says it > eax as Linux does */
	leaq	w_neterrs(%rip), %rdx
1:	movzwl	(%rdx), %ecx
	testl	%ecx, %ecx
	je	2f
	cmpl	%ecx, %eax
	je	2f
	addq	$4, %rdx
	jmp	1b
2:	movzwl	2(%rdx), %eax
	ret
/* the connection r12d > rsi its row, rcx it; CF it is none */
win_conn:
	movl	%r12d, %edi
	call	win_fd
	jc	1f
	cmpl	$5, 8(%rax)
	jne	1f
	movq	%rax, %rsi
	movq	(%rax), %rcx
	clc
	ret
1:	stc
	ret
w_nosock: movq	$-88, %rax
	ret
/* an address, rdi with ecx bytes: 10 is 23 here (IPv6). It goes to w_place > rdx it, r8d its size */
win_place:
	leaq	w_place(%rip), %rdx
	movl	%ecx, %r8d
	cmpl	$128, %ecx
	jbe	1f
	movl	$128, %ecx
1:	pushq	%rsi
	movq	%rdi, %rsi
	movq	%rdx, %rdi
	cld
	rep	movsb
	popq	%rsi
	cmpw	$10, (%rdx)
	jne	2f
	movw	$23, (%rdx)
2:	ret
/* and back: the address of w_place, w_placen bytes, to rdi whose room is at rsi */
win_unplace:
	testq	%rdi, %rdi
	je	3f
	leaq	w_place(%rip), %rdx
	cmpw	$23, (%rdx)
	jne	1f
	movw	$10, (%rdx)
1:	movl	w_placen(%rip), %ecx
	movl	(%rsi), %eax
	movl	%ecx, (%rsi)
	cmpl	%eax, %ecx
	cmoval	%eax, %ecx
	movq	%rdx, %rsi
	cld
	rep	movsb
3:	ret
	.section .bss.core,"aw",@nobits
w_place: .skip	128
w_placen: .skip	8
	.text
w_socket:					/* r12 family  r13 kind and flags  r14 protocol */
	subq	$8, %rsp
	call	win_net
	addq	$8, %rsp
	movl	%r12d, %ecx
	cmpl	$2, %ecx
	je	1f
	cmpl	$10, %ecx
	jne	8f
	movl	$23, %ecx
1:	movl	%r13d, %edx
	andl	$15, %edx
	movl	%r14d, %r8d
	subq	$40, %rsp
	call	*ws_socket(%rip)
	addq	$40, %rsp
win_gotconn:					/* rax a new connection, r13d its flags > its number */
	cmpq	$-1, %rax
	je	win_neterr
	movq	%rax, %rsi
	subq	$8, %rsp
	call	win_ours
	call	win_newfd
	jc	7f
	movq	%rsi, (%rax)
	movl	$5, 8(%rax)
	movl	%r13d, %ecx
	andl	$2048, %ecx
	orl	$2, %ecx
	movl	%ecx, 12(%rax)
	movl	%edx, %r15d
	movq	%rsi, %rcx
	movl	%r13d, %edx
	call	win_waits
	addq	$8, %rsp
	movl	%r15d, %eax
	ret
7:	addq	$8, %rsp
	jmp	w_many
8:	movq	$-97, %rax
	ret
/* the connection rax is not for the programs that we start, as all others here: Windows gives it to them. rax stays */
win_ours:
	pushq	%rax
	subq	$32, %rsp
	movq	%rax, %rcx
	movl	$1, %edx
	xorl	%r8d, %r8d
	WCALL	hinfo
	addq	$32, %rsp
	popq	%rax
	ret
w_connect:					/* r12 it  r13 whom  r14 bytes */
	call	win_conn
	jc	w_nosock
	movq	%rcx, %r15
	movq	%r13, %rdi
	movl	%r14d, %ecx
	call	win_place
	movq	%r15, %rcx
	subq	$40, %rsp
	call	*ws_connect(%rip)
	addq	$40, %rsp
	testl	%eax, %eax
	je	w_zero
	subq	$8, %rsp
	call	win_neterr
	addq	$8, %rsp
	cmpq	$-11, %rax			/* it is being made */
	jne	1f
	movq	$-115, %rax
1:	ret
w_bind:	call	win_conn
	jc	w_nosock
	movq	%rcx, %r15
	movq	%r13, %rdi
	movl	%r14d, %ecx
	call	win_place
	movq	%r15, %rcx
	subq	$40, %rsp
	call	*ws_bind(%rip)
	jmp	win_netret
w_listen:
	call	win_conn
	jc	w_nosock
	movl	%r13d, %edx
	subq	$40, %rsp
	call	*ws_listen(%rip)
	jmp	win_netret
w_shutdown:
	call	win_conn
	jc	w_nosock
	movl	%r13d, %edx
	subq	$40, %rsp
	call	*ws_shutdown(%rip)
win_netret:
	addq	$40, %rsp
	testl	%eax, %eax
	je	w_zero
	jmp	win_neterr
w_accept:					/* r12 it  r13 where to say who  r14 room  r15 flags of accept4 (rax 288) */
	call	win_conn
	jc	w_nosock
	movl	$128, w_placen(%rip)
	leaq	w_place(%rip), %rdx
	leaq	w_placen(%rip), %r8
	subq	$40, %rsp
	call	*ws_accept(%rip)
	addq	$40, %rsp
	cmpq	$-1, %rax
	je	win_neterr
	pushq	%rax
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	win_unplace
	popq	%rax
	xorl	%r13d, %r13d
	jmp	win_gotconn
w_getsockname:
	call	win_conn
	jc	w_nosock
	leaq	ws_getsockname(%rip), %r9
	jmp	1f
w_getpeername:
	call	win_conn
	jc	w_nosock
	leaq	ws_getpeername(%rip), %r9
1:	movl	$128, w_placen(%rip)
	leaq	w_place(%rip), %rdx
	leaq	w_placen(%rip), %r8
	subq	$40, %rsp
	call	*(%r9)
	addq	$40, %rsp
	testl	%eax, %eax
	jne	win_neterr
	movq	%r13, %rdi
	movq	%r14, %rsi
	call	win_unplace
	xorl	%eax, %eax
	ret
w_sendto:					/* r12 it  r13 from  r14 how much  r15 flags  and whom, his bytes */
	call	win_conn
	jc	w_nosock
	movq	%rcx, %r15
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	win_touch
	cmpl	$44, w_nr(%rip)
	jne	1f
	movq	-40(%rbp), %rdi
	testq	%rdi, %rdi
	je	1f
	movl	-48(%rbp), %ecx
	call	win_place
	subq	$56, %rsp
	movq	%rdx, 32(%rsp)
	movl	%r8d, 40(%rsp)
	movq	%r15, %rcx
	movq	%r13, %rdx
	movl	%r14d, %r8d
	xorl	%r9d, %r9d
	call	*ws_sendto(%rip)
	addq	$56, %rsp
	jmp	2f
1:	movq	%r15, %rcx
	movq	%r13, %rdx
	movl	$1<<30, %r8d
	cmpq	%r8, %r14
	cmovbq	%r14, %r8
	xorl	%r9d, %r9d
	subq	$40, %rsp
	call	*ws_send(%rip)
	addq	$40, %rsp
2:	cmpl	$-1, %eax
	je	3f
	cltq
	ret
3:	subq	$8, %rsp
	call	win_neterr
	addq	$8, %rsp
	cmpq	$-108, %rax			/* it was closed */
	je	4f
	ret
4:	movq	$-32, %rax
	ret
w_recvfrom:					/* r12 it  r13 where  r14 how much  r15 flags: 2 it stays there, 64 it does not wait */
	call	win_conn
	jc	w_nosock
	movq	%rcx, %rdi
	movq	%rsi, %r12
	movq	%r13, %rsi
	movq	%r14, %rdx
	call	win_touch
	testl	$64, %r15d
	je	1f
	testl	$2048, 12(%r12)
	jne	1f
	movq	%rdi, %rcx
	movl	$2048, %edx
	subq	$8, %rsp
	call	win_waits
	addq	$8, %rsp
1:	movl	$128, w_placen(%rip)
	subq	$56, %rsp
	leaq	w_place(%rip), %rax
	movq	%rax, 32(%rsp)
	leaq	w_placen(%rip), %rax
	movq	%rax, 40(%rsp)
	movq	%rdi, %rcx
	movq	%r13, %rdx
	movl	$1<<30, %r8d
	cmpq	%r8, %r14
	cmovbq	%r14, %r8
	movl	%r15d, %r9d
	andl	$2, %r9d
	call	*ws_recvfrom(%rip)
	addq	$56, %rsp
	movslq	%eax, %rsi
	cmpq	$-1, %rsi
	jne	2f
	subq	$8, %rsp
	call	win_neterr
	addq	$8, %rsp
	movq	%rax, %rsi
2:	testl	$64, %r15d			/* and as it was */
	je	3f
	testl	$2048, 12(%r12)
	jne	3f
	movq	%rdi, %rcx
	xorl	%edx, %edx
	subq	$8, %rsp
	call	win_waits
	addq	$8, %rsp
3:	cmpl	$45, w_nr(%rip)
	jne	4f
	testq	%rsi, %rsi
	js	4f
	pushq	%rsi
	movq	-40(%rbp), %rdi
	movq	-48(%rbp), %rsi
	call	win_unplace
	popq	%rsi
4:	movq	%rsi, %rax
	ret
	.section .bss.core,"aw",@nobits
w_nr:	.skip	8				/* which call it is */
	.text
/* 1 is 0xffff for what is of all of them, and there each thing has another number. What Windows has not is taken as done */
w_setsockopt:					/* r12 it  r13 level  r14 which  r15 where it is, and its bytes */
	call	win_conn
	jc	w_nosock
	movl	%r13d, %edx
	movl	%r14d, %r8d
	cmpl	$1, %r13d
	jne	1f
	movl	$0xffff, %edx
	movl	$8, %r8d			/* SO_KEEPALIVE */
	cmpl	$9, %r14d
	je	2f
	movl	$0x1002, %r8d
	cmpl	$8, %r14d
	je	2f
	movl	$0x1001, %r8d
	cmpl	$7, %r14d
	je	2f
	jmp	w_zero				/* SO_REUSEADDR lets another one take our port here: not that */
1:	cmpl	$6, %r13d
	jne	3f
	cmpl	$1, %r14d			/* TCP_NODELAY */
	jne	w_zero
2:	movq	%r15, %r9
	subq	$56, %rsp
	movl	-40(%rbp), %eax
	movl	%eax, 32(%rsp)
	call	*ws_setsockopt(%rip)
	addq	$56, %rsp
	testl	%eax, %eax
	je	w_zero
	jmp	win_neterr
3:	cmpl	$41, %r13d			/* only IPv6 */
	jne	w_zero
	cmpl	$26, %r14d
	jne	w_zero
	movl	$27, %r8d
	jmp	2b
w_getsockopt:
	call	win_conn
	jc	w_nosock
	cmpl	$1, %r13d
	jne	8f
	movl	$0x1007, %r8d			/* SO_ERROR */
	cmpl	$4, %r14d
	je	1f
	movl	$0x1008, %r8d			/* SO_TYPE */
	cmpl	$3, %r14d
	jne	8f
1:	movl	$0xffff, %edx
	subq	$56, %rsp
	leaq	40(%rsp), %r9
	movl	$4, 48(%rsp)
	movl	$0, 40(%rsp)
	leaq	48(%rsp), %rax
	movq	%rax, 32(%rsp)
	call	*ws_getsockopt(%rip)
	movl	40(%rsp), %edi
	addq	$56, %rsp
	testl	%eax, %eax
	jne	win_neterr
	cmpl	$4, %r14d
	jne	2f
	testl	%edi, %edi
	je	2f
	movl	%edi, %eax
	call	win_neterr1
	movl	%eax, %edi
2:	movl	%edi, (%r15)
	movq	-40(%rbp), %rax
	movl	$4, (%rax)
	xorl	%eax, %eax
	ret
8:	movq	$-92, %rax
	ret
/* two that talk to each other: Windows has them only as a connection of this computer with itself */
w_socketpair:					/* r15 two numbers */
	subq	$152, %rsp			/* 48 the place  64 its bytes  72 who waits  80 one  88 the other  96 who came */
	call	win_net
	movl	$2, %ecx
	movl	$1, %edx
	movl	$6, %r8d
	call	*ws_socket(%rip)
	movq	%rax, 72(%rsp)
	cmpq	$-1, %rax
	je	8f
	movq	$0, 48(%rsp)
	movq	$0, 56(%rsp)
	movw	$2, 48(%rsp)
	movl	$0x0100007f, 52(%rsp)
	movq	%rax, %rcx
	leaq	48(%rsp), %rdx
	movl	$16, %r8d
	call	*ws_bind(%rip)
	testl	%eax, %eax
	jne	8f
	movq	72(%rsp), %rcx
	movl	$1, %edx
	call	*ws_listen(%rip)
	movl	$16, 64(%rsp)
	movq	72(%rsp), %rcx
	leaq	48(%rsp), %rdx
	leaq	64(%rsp), %r8
	call	*ws_getsockname(%rip)
	movl	$2, %ecx
	movl	$1, %edx
	movl	$6, %r8d
	call	*ws_socket(%rip)
	movq	%rax, 80(%rsp)
	movq	%rax, %rcx
	leaq	48(%rsp), %rdx
	movl	$16, %r8d
	call	*ws_connect(%rip)
	testl	%eax, %eax
	jne	8f
	movl	$16, 64(%rsp)
	movq	80(%rsp), %rcx			/* where ours comes from: who is let in has to come from there */
	leaq	48(%rsp), %rdx
	leaq	64(%rsp), %r8
	call	*ws_getsockname(%rip)
1:	movl	$16, 64(%rsp)
	movq	72(%rsp), %rcx
	leaq	96(%rsp), %rdx
	leaq	64(%rsp), %r8
	call	*ws_accept(%rip)
	movq	%rax, 88(%rsp)
	cmpq	$-1, %rax
	je	8f
	movq	48(%rsp), %rcx
	cmpq	%rcx, 96(%rsp)
	je	2f
	movq	%rax, %rcx
	call	*ws_closesocket(%rip)
	jmp	1b
2:	movq	72(%rsp), %rcx
	call	*ws_closesocket(%rip)
	movq	80(%rsp), %rax
	call	win_ours
	movq	88(%rsp), %rax
	call	win_ours
	movl	$1, 104(%rsp)			/* what is written leaves at once */
	.irp	k, 80, 88
	movq	\k(%rsp), %rcx
	movl	$6, %edx
	movl	$1, %r8d
	leaq	104(%rsp), %r9
	movl	$4, 32(%rsp)
	call	*ws_setsockopt(%rip)
	.endr
	call	win_newfd
	jc	7f
	movq	80(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	$5, 8(%rax)
	movl	$2, 12(%rax)
	movl	%edx, (%r15)
	call	win_newfd
	jc	7f
	movq	88(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	$5, 8(%rax)
	movl	$2, 12(%rax)
	movl	%edx, 4(%r15)
	addq	$152, %rsp
	xorl	%eax, %eax
	ret
7:	addq	$152, %rsp
	jmp	w_many
8:	addq	$152, %rsp
	jmp	win_neterr

/* ---- what Linux has in /etc: who answers names, and whom we trust ------------------------------------------------------------------------------ */
/* the bytes from r13 on, r14 of them, as a file that is read from its beginning > rax its number */
win_asfile:
	pushq	%r13
	pushq	%r14
	subq	$8, %rsp
	call	w_memfd
	addq	$8, %rsp
	popq	%r14
	popq	%r13
	testq	%rax, %rax
	js	9f
	pushq	%rax
	movl	%eax, %r12d
	call	w_write
	xorl	%r13d, %r13d
	xorl	%r14d, %r14d
	call	w_lseek
	popq	%rax
9:	ret
w_openresolv:
	subq	$56, %rsp
	leaq	wsn_ip(%rip), %rcx
	WCALL	load
	movq	%rax, %rcx
	leaq	wsn_ipf(%rip), %rdx
	WCALL	proc
	leaq	w_text(%rip), %r15
	testq	%rax, %rax
	je	4f
	leaq	w_utf(%rip), %rcx
	leaq	40(%rsp), %rdx
	movl	$131072, 40(%rsp)
	call	*%rax
	testl	%eax, %eax
	jne	4f
	leaq	w_utf+272(%rip), %rsi
1:	cmpb	$0, 8(%rsi)
	je	3f
	leaq	w_nameserver(%rip), %rdx
2:	movb	(%rdx), %al
	incq	%rdx
	movb	%al, (%r15)
	incq	%r15
	testb	%al, %al
	jne	2b
	decq	%r15
	leaq	8(%rsi), %rdx
21:	movb	(%rdx), %al
	incq	%rdx
	movb	%al, (%r15)
	incq	%r15
	testb	%al, %al
	jne	21b
	movb	$10, -1(%r15)
3:	movq	(%rsi), %rsi
	testq	%rsi, %rsi
	je	4f
	leaq	w_text+7000(%rip), %rax
	cmpq	%rax, %r15
	jb	1b
4:	addq	$56, %rsp
	leaq	w_text(%rip), %r13
	movq	%r15, %r14
	subq	%r13, %r14
	jmp	win_asfile
/* the certificates that this computer trusts, as a file with all of them */
w_openroots:
	subq	$72, %rsp
	leaq	wsn_cr(%rip), %rcx
	WCALL	load
	movq	%rax, 40(%rsp)
	testq	%rax, %rax
	je	8f
	movq	%rax, %rcx
	leaq	wsn_enum(%rip), %rdx
	WCALL	proc
	movq	%rax, 48(%rsp)
	movq	40(%rsp), %rcx
	leaq	wsn_open(%rip), %rdx
	WCALL	proc
	testq	%rax, %rax
	je	8f
	xorl	%ecx, %ecx
	leaq	wsn_root(%rip), %rdx
	call	*%rax
	testq	%rax, %rax
	je	8f
	movq	%rax, 56(%rsp)
	xorl	%ecx, %ecx			/* 8 MB: there are some hundred, of 1 or 2 KB */
	movl	$8<<20, %edx
	movl	$0x3000, %r8d
	movl	$4, %r9d
	WCALL	alloc
	testq	%rax, %rax
	je	8f
	movq	%rax, %r13
	movq	%rax, %rdi
	xorl	%esi, %esi
1:	movq	56(%rsp), %rcx
	movq	%rsi, %rdx
	pushq	%rdi
	subq	$40, %rsp
	call	*96(%rsp)
	addq	$40, %rsp
	popq	%rdi
	movq	%rax, %rsi
	testq	%rax, %rax
	je	7f
	cmpl	$65536, 16(%rsi)		/* 0 kind  8 where  16 bytes */
	ja	1b
	leaq	7<<20(%r13), %rax
	cmpq	%rax, %rdi
	jae	7f
	leaq	w_pembegin(%rip), %rdx
	call	5f
	movq	8(%rsi), %r8			/* base64, 48 bytes each line */
	movl	16(%rsi), %r9d
	xorl	%r10d, %r10d
2:	testl	%r9d, %r9d
	jle	4f
	movzbl	(%r8), %eax
	shll	$16, %eax
	cmpl	$1, %r9d
	je	3f
	movzbl	1(%r8), %ecx
	shll	$8, %ecx
	orl	%ecx, %eax
	cmpl	$2, %r9d
	je	3f
	movzbl	2(%r8), %ecx
	orl	%ecx, %eax
3:	leaq	w_b64(%rip), %rdx
	movl	%eax, %ecx
	shrl	$18, %ecx
	movb	(%rdx,%rcx), %cl
	movb	%cl, (%rdi)
	movl	%eax, %ecx
	shrl	$12, %ecx
	andl	$63, %ecx
	movb	(%rdx,%rcx), %cl
	movb	%cl, 1(%rdi)
	movl	%eax, %ecx
	shrl	$6, %ecx
	andl	$63, %ecx
	movb	(%rdx,%rcx), %cl
	movb	%cl, 2(%rdi)
	andl	$63, %eax
	movb	(%rdx,%rax), %cl
	movb	%cl, 3(%rdi)
	cmpl	$3, %r9d
	jae	31f
	movb	$'=', 3(%rdi)
	cmpl	$2, %r9d
	je	31f
	movb	$'=', 2(%rdi)
31:	addq	$4, %rdi
	addq	$3, %r8
	subl	$3, %r9d
	incl	%r10d
	cmpl	$16, %r10d
	jb	2b
	xorl	%r10d, %r10d
	movb	$10, (%rdi)
	incq	%rdi
	jmp	2b
4:	leaq	w_pemend(%rip), %rdx
	call	5f
	jmp	1b
5:	movb	(%rdx), %al			/* a text */
	incq	%rdx
	movb	%al, (%rdi)
	incq	%rdi
	testb	%al, %al
	jne	5b
	decq	%rdi
	ret
7:	addq	$72, %rsp
	movq	%rdi, %r14
	subq	%r13, %r14
	pushq	%r13
	call	win_asfile
	popq	%rcx
	pushq	%rax
	xorl	%edx, %edx
	movl	$0x8000, %r8d
	subq	$32, %rsp
	WCALL	free
	addq	$32, %rsp
	popq	%rax
	ret
8:	addq	$72, %rsp
	jmp	w_enoent
	.section .rodata
w_nameserver: .string "nameserver "
w_pembegin: .string "-----BEGIN CERTIFICATE-----\n"
w_pemend: .string "\n-----END CERTIFICATE-----\n"
w_b64:	.ascii	"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	.text
