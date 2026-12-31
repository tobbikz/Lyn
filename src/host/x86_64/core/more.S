/* What is left: order, folders, names of files, reasons of errors, and the functions that a program can ask for by name (ffi_sym). */
	.section .note.GNU-stack,"",@progbits
	.text
	.macro	FN name
	.globl	\name
	.type	\name, @function
	.balign	16
\name:
	.endm

/* qsort: what, how many, size of each, who compares. Two halves in order, and then together: equal ones keep their places */
	FN	qsort
	cmpq	$2, %rsi
	jb	1f
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movq	%rdx, %r12
	movq	%rcx, %r13
	imulq	%rdx, %rsi
	movq	%rsi, %rdi
	call	malloc
	movq	%rax, %r14
	movq	%rbx, %rdi
	movq	%rbp, %rsi
	call	qs_go
	movq	%r14, %rdi
	call	free
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
1:	ret
/* rdi what, rsi how many. r12 size, r13 who compares, r14 as much room */
qs_go:	cmpq	$2, %rsi
	jb	9f
	pushq	%rbx
	pushq	%rbp
	pushq	%r15
	subq	$48, %rsp			/* 0 the first  8 its end  16 where they start  24 how many bytes; at a multiple of 16 for who compares (#604) */
	movq	%rdi, %rbx
	movq	%rsi, %rbp
	movq	%rdi, 16(%rsp)
	shrq	$1, %rsi
	movq	%rsi, %r15
	call	qs_go
	movq	%r15, %rax
	imulq	%r12, %rax
	leaq	(%rbx,%rax), %rdi
	movq	%rdi, 8(%rsp)
	movq	%rbp, %rsi
	subq	%r15, %rsi
	call	qs_go
	imulq	%r12, %rbp
	movq	%rbp, 24(%rsp)
	addq	%rbx, %rbp			/* rbp the end of the second, r15 its next, rbx the next of the first */
	movq	8(%rsp), %r15
	movq	%r14, (%rsp)			/* (rsp) where the next one goes */
	/* already in order? */
	movq	%r15, %rdi
	subq	%r12, %rdi
	movq	%r15, %rsi
	call	*%r13
	testl	%eax, %eax
	jle	8f
2:	cmpq	8(%rsp), %rbx
	jae	4f
	cmpq	%rbp, %r15
	jae	5f
	movq	%rbx, %rdi
	movq	%r15, %rsi
	call	*%r13
	testl	%eax, %eax
	jg	3f
	movq	%rbx, %rsi
	addq	%r12, %rbx
	jmp	31f
3:	movq	%r15, %rsi
	addq	%r12, %r15
31:	movq	(%rsp), %rdi
	addq	%r12, (%rsp)
	cmpq	$16, %r12
	jne	32f
	movdqu	(%rsi), %xmm0
	movdqu	%xmm0, (%rdi)
	jmp	2b
32:	movq	%r12, %rdx
	call	memcpy
	jmp	2b
4:	movq	%r15, %rsi			/* what is left of the second is in its place */
	movq	(%rsp), %rdx
	subq	%r14, %rdx
	jmp	6f
5:	movq	(%rsp), %rdi
	movq	%rbx, %rsi
	movq	8(%rsp), %rdx
	subq	%rbx, %rdx
	call	memcpy
	movq	24(%rsp), %rdx
6:	movq	16(%rsp), %rdi
	movq	%r14, %rsi
	call	memcpy
8:	addq	$48, %rsp
	popq	%r15
	popq	%rbp
	popq	%rbx
9:	ret

/* ---- folders: 0 number  8 next record  16 how many bytes  32 records (32768) --------------------------------------------- */
	FN	opendir
	movl	$0x90000, %esi			/* DIRECTORY CLOEXEC */
	call	open
	testl	%eax, %eax
	js	1f
	pushq	%rax
	movl	$32+32768, %edi
	call	malloc
	popq	%rcx
	movl	%ecx, (%rax)
	movq	$0, 8(%rax)
	movq	$0, 16(%rax)
	ret
1:	xorl	%eax, %eax
	ret
	FN	readdir
	pushq	%rdi
	movq	8(%rdi), %rax
	cmpq	16(%rdi), %rax
	jb	1f
	leaq	32(%rdi), %rsi
	movl	$32768, %edx
	movl	(%rdi), %edi
	call	getdents64
	movq	(%rsp), %rdi
	testq	%rax, %rax
	jle	2f
	movq	%rax, 16(%rdi)
	movq	$0, 8(%rdi)
	xorl	%eax, %eax
1:	leaq	32(%rdi,%rax), %rax
	movzwl	16(%rax), %ecx
	addq	%rcx, 8(%rdi)
	popq	%rdi
	ret
2:	xorl	%eax, %eax
	popq	%rdi
	ret
	FN	closedir
	pushq	%rdi
	movl	(%rdi), %edi
	call	close
	popq	%rdi
	pushq	%rax
	call	free
	popq	%rax
	ret
	FN	alphasort
	movq	(%rdi), %rdi
	movq	(%rsi), %rsi
	addq	$19, %rdi
	addq	$19, %rsi
	jmp	strcmp
	FN	scandir				/* path, where the list goes, who chooses, who compares > eax how many */
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%r15
	subq	$24, %rsp
	movq	%rsi, (%rsp)
	movq	%rdx, %r13
	movq	%rcx, 8(%rsp)
	call	opendir
	movq	%rax, %rbx
	testq	%rax, %rax
	je	7f
	xorl	%r12d, %r12d			/* r12 the list, ebp how many, r15 room */
	xorl	%ebp, %ebp
	xorl	%r15d, %r15d
1:	movq	%rbx, %rdi
	call	readdir
	movq	%rax, %r14
	testq	%rax, %rax
	je	4f
	testq	%r13, %r13
	je	2f
	movq	%rax, %rdi
	call	*%r13
	testl	%eax, %eax
	je	1b
2:	cmpq	%r15, %rbp
	jb	3f
	leaq	32(%r15,%r15), %r15
	movq	%r12, %rdi
	leaq	(,%r15,8), %rsi
	call	realloc
	movq	%rax, %r12
3:	movzwl	16(%r14), %edi
	call	malloc
	movq	%rax, (%r12,%rbp,8)
	incq	%rbp
	movq	%rax, %rdi
	movq	%r14, %rsi
	movzwl	16(%r14), %edx
	call	memcpy
	jmp	1b
4:	movq	%rbx, %rdi
	call	closedir
	movq	8(%rsp), %rcx
	testq	%rcx, %rcx
	je	5f
	movq	%r12, %rdi
	movq	%rbp, %rsi
	movl	$8, %edx
	call	qsort
5:	testq	%r12, %r12
	jne	6f
	movl	$8, %edi
	call	malloc
	movq	%rax, %r12
6:	movq	(%rsp), %rax
	movq	%r12, (%rax)
	movl	%ebp, %eax
	jmp	8f
7:	movl	$-1, %eax
8:	addq	$24, %rsp
	popq	%r15
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbp
	popq	%rbx
	ret

	FN	mkdtemp				/* ...XXXXXX: until one is new */
	pushq	%rbx
	pushq	%r12
	subq	$24, %rsp
	movq	%rdi, %rbx
	call	strlen
	leaq	-6(%rbx,%rax), %r12
1:	movq	%rsp, %rdi
	movl	$8, %esi
	xorl	%edx, %edx
	call	getrandom
	xorl	%ecx, %ecx
2:	movzbl	(%rsp,%rcx), %eax
	andl	$31, %eax
	addl	$'a', %eax
	cmpl	$'z', %eax
	jbe	3f
	subl	$'z'+1-'0', %eax
3:	movb	%al, (%r12,%rcx)
	incl	%ecx
	cmpl	$6, %ecx
	jb	2b
	movq	%rbx, %rdi
	movl	$0700, %esi
	call	mkdir
	testl	%eax, %eax
	je	4f
	cmpl	$17, errno(%rip)
	je	1b
	xorl	%ebx, %ebx
4:	movq	%rbx, %rax
	addq	$24, %rsp
	popq	%r12
	popq	%rbx
	ret

	FN	realpath			/* the system says it: what /proc/self/fd has of a file that is open only by name */
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$48, %rsp
	movq	%rsi, %r12
	movl	$0x280000, %esi			/* PATH CLOEXEC */
	call	open
	movl	%eax, %ebx
	testl	%eax, %eax
	js	8f
	testq	%r12, %r12
	jne	1f
	movl	$4097, %edi
	call	malloc
	movq	%rax, %r12
1:	movq	%rsp, %rdi
	movl	$40, %esi
	leaq	rp_fd(%rip), %rdx
	movl	%ebx, %ecx
	xorl	%eax, %eax
	call	snprintf
	movq	%rsp, %rdi
	movq	%r12, %rsi
	movl	$4095, %edx
	call	readlink
	movq	%rax, %r13
	movl	%ebx, %edi
	call	close
	testq	%r13, %r13
	js	8f
	movb	$0, (%r12,%r13)
	movq	%r12, %rax
	jmp	9f
8:	xorl	%eax, %eax
9:	addq	$48, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

	FN	strerror
	leaq	er_all(%rip), %rax
	leal	-1(%rdi), %ecx
	cmpl	$133, %ecx
	jae	2f
1:	testl	%ecx, %ecx
	je	3f
11:	cmpb	$0, (%rax)
	leaq	1(%rax), %rax
	jne	11b
	decl	%ecx
	jmp	1b
3:	cmpb	$0, (%rax)
	je	2f
	ret
2:	movl	%edi, %ecx
	leaq	er_ok(%rip), %rax
	testl	%edi, %edi
	je	4f
	subq	$8, %rsp
	leaq	er_room(%rip), %rdi
	movl	$40, %esi
	leaq	er_other(%rip), %rdx
	xorl	%eax, %eax
	call	snprintf
	leaq	er_room(%rip), %rax
	addq	$8, %rsp
4:	ret
	FN	htonl
	FN	ntohl
	movl	%edi, %eax
	bswapl	%eax
	ret
	FN	htons
	FN	ntohs
	movzwl	%di, %eax
	xchgb	%al, %ah
	ret

/* rdi a name > rax the function, 0 when we have none by that name */
	FN	own_sym
	pushq	%rbx
	pushq	%rbp
	pushq	%r12
	movq	%rdi, %rbx
	xorl	%ebp, %ebp			/* they are in order: halves */
	movl	$(own_end-own_tab)/16, %r12d
1:	cmpl	%r12d, %ebp
	jae	3f
	leal	(%rbp,%r12), %eax
	shrl	$1, %eax
	pushq	%rax
	shlq	$4, %rax
	leaq	own_tab(%rip), %rcx
	movq	(%rcx,%rax), %rsi
	movq	%rbx, %rdi
	call	strcmp
	popq	%rcx
	testl	%eax, %eax
	je	4f
	js	2f
	leal	1(%rcx), %ebp
	jmp	1b
2:	movl	%ecx, %r12d
	jmp	1b
3:	xorl	%eax, %eax
	jmp	5f
4:	shlq	$4, %rcx
	leaq	own_tab(%rip), %rax
	movq	8(%rax,%rcx), %rax
5:	popq	%r12
	popq	%rbp
	popq	%rbx
	ret
	.section .bss.core,"aw",@nobits
er_room: .skip	40
	.section .rodata
rp_fd:	.string	"/proc/self/fd/%d"
er_ok:	.string	"Success"
er_other: .string "Unknown error %d"
er_all:
	.string	"Operation not permitted"
	.string	"No such file or directory"
	.string	"No such process"
	.string	"Interrupted system call"
	.string	"Input/output error"
	.string	"No such device or address"
	.string	"Argument list too long"
	.string	"Exec format error"
	.string	"Bad file descriptor"
	.string	"No child processes"
	.string	"Resource temporarily unavailable"
	.string	"Cannot allocate memory"
	.string	"Permission denied"
	.string	"Bad address"
	.string	"Block device required"
	.string	"Device or resource busy"
	.string	"File exists"
	.string	"Invalid cross-device link"
	.string	"No such device"
	.string	"Not a directory"
	.string	"Is a directory"
	.string	"Invalid argument"
	.string	"Too many open files in system"
	.string	"Too many open files"
	.string	"Inappropriate ioctl for device"
	.string	"Text file busy"
	.string	"File too large"
	.string	"No space left on device"
	.string	"Illegal seek"
	.string	"Read-only file system"
	.string	"Too many links"
	.string	"Broken pipe"
	.string	"Numerical argument out of domain"
	.string	"Numerical result out of range"
	.string	"Resource deadlock avoided"
	.string	"File name too long"
	.string	"No locks available"
	.string	"Function not implemented"
	.string	"Directory not empty"
	.string	"Too many levels of symbolic links"
	.string	""
	.string	"No message of desired type"
	.string	"Identifier removed"
	.string	"Channel number out of range"
	.string	"Level 2 not synchronized"
	.string	"Level 3 halted"
	.string	"Level 3 reset"
	.string	"Link number out of range"
	.string	"Protocol driver not attached"
	.string	"No CSI structure available"
	.string	"Level 2 halted"
	.string	"Invalid exchange"
	.string	"Invalid request descriptor"
	.string	"Exchange full"
	.string	"No anode"
	.string	"Invalid request code"
	.string	"Invalid slot"
	.string	""
	.string	"Bad font file format"
	.string	"Device not a stream"
	.string	"No data available"
	.string	"Timer expired"
	.string	"Out of streams resources"
	.string	"Machine is not on the network"
	.string	"Package not installed"
	.string	"Object is remote"
	.string	"Link has been severed"
	.string	"Advertise error"
	.string	"Srmount error"
	.string	"Communication error on send"
	.string	"Protocol error"
	.string	"Multihop attempted"
	.string	"RFS specific error"
	.string	"Bad message"
	.string	"Value too large for defined data type"
	.string	"Name not unique on network"
	.string	"File descriptor in bad state"
	.string	"Remote address changed"
	.string	"Can not access a needed shared library"
	.string	"Accessing a corrupted shared library"
	.string	".lib section in a.out corrupted"
	.string	"Attempting to link in too many shared libraries"
	.string	"Cannot exec a shared library directly"
	.string	"Invalid or incomplete multibyte or wide character"
	.string	"Interrupted system call should be restarted"
	.string	"Streams pipe error"
	.string	"Too many users"
	.string	"Socket operation on non-socket"
	.string	"Destination address required"
	.string	"Message too long"
	.string	"Protocol wrong type for socket"
	.string	"Protocol not available"
	.string	"Protocol not supported"
	.string	"Socket type not supported"
	.string	"Operation not supported"
	.string	"Protocol family not supported"
	.string	"Address family not supported by protocol"
	.string	"Address already in use"
	.string	"Cannot assign requested address"
	.string	"Network is down"
	.string	"Network is unreachable"
	.string	"Network dropped connection on reset"
	.string	"Software caused connection abort"
	.string	"Connection reset by peer"
	.string	"No buffer space available"
	.string	"Transport endpoint is already connected"
	.string	"Transport endpoint is not connected"
	.string	"Cannot send after transport endpoint shutdown"
	.string	"Too many references: cannot splice"
	.string	"Connection timed out"
	.string	"Connection refused"
	.string	"Host is down"
	.string	"No route to host"
	.string	"Operation already in progress"
	.string	"Operation now in progress"
	.string	"Stale file handle"
	.string	"Structure needs cleaning"
	.string	"Not a XENIX named type file"
	.string	"No XENIX semaphores available"
	.string	"Is a named type file"
	.string	"Remote I/O error"
	.string	"Disk quota exceeded"
	.string	"No medium found"
	.string	"Wrong medium type"
	.string	"Operation canceled"
	.string	"Required key not available"
	.string	"Key has expired"
	.string	"Key has been revoked"
	.string	"Key was rejected by service"
	.string	"Owner died"
	.string	"State not recoverable"
	.string	"Operation not possible due to RF-kill"
	.string	"Memory page has hardware error"
	.balign	8
own_tab:
	.quad	N___errno_location, __errno_location
	.quad	N__exit, _exit
	.quad	N_abort, abort
	.quad	N_accept, accept
	.quad	N_accept4, accept4
	.quad	N_access, access
	.quad	N_alarm, alarm
	.quad	N_alphasort, alphasort
	.quad	N_atof, atof
	.quad	N_atoi, atoi
	.quad	N_atol, atol
	.quad	N_atoll, atoll
	.quad	N_bind, bind
	.quad	N_calloc, calloc
	.quad	N_chdir, chdir
	.quad	N_chmod, chmod
	.quad	N_chown, chown
	.quad	N_chroot, chroot
	.quad	N_clearerr, clearerr
	.quad	N_clock_gettime, clock_gettime
	.quad	N_clock_nanosleep, clock_nanosleep
	.quad	N_close, close
	.quad	N_closedir, closedir
	.quad	N_connect, connect
	.quad	N_copy_file_range, copy_file_range
	.quad	N_dprintf, dprintf
	.quad	N_dup, dup
	.quad	N_dup2, dup2
	.quad	N_environ, environ
	.quad	N_epoll_create1, epoll_create1
	.quad	N_epoll_ctl, epoll_ctl
	.quad	N_epoll_wait, epoll_wait
	.quad	N_execl, execl
	.quad	N_execv, execv
	.quad	N_execve, execve
	.quad	N_execvp, execvp
	.quad	N_exit, exit
	.quad	N_explicit_bzero, explicit_bzero
	.quad	N_fchdir, fchdir
	.quad	N_fchmod, fchmod
	.quad	N_fclose, fclose
	.quad	N_fcntl, fcntl
	.quad	N_fdatasync, fdatasync
	.quad	N_fdopen, fdopen
	.quad	N_feof, feof
	.quad	N_ferror, ferror
	.quad	N_fflush, fflush
	.quad	N_fgetc, fgetc
	.quad	N_fgets, fgets
	.quad	N_fileno, fileno
	.quad	N_flock, flock
	.quad	N_fopen, fopen
	.quad	N_fork, fork
	.quad	N_fprintf, fprintf
	.quad	N_fputc, fputc
	.quad	N_fputs, fputs
	.quad	N_fread, fread
	.quad	N_free, free
	.quad	N_fseek, fseek
	.quad	N_fstat, fstat
	.quad	N_fstatat, fstatat
	.quad	N_fsync, fsync
	.quad	N_ftell, ftell
	.quad	N_ftruncate, ftruncate
	.quad	N_futimens, futimens
	.quad	N_fwrite, fwrite
	.quad	N_getc, getc
	.quad	N_getcwd, getcwd
	.quad	N_getdents64, getdents64
	.quad	N_getegid, getegid
	.quad	N_getentropy, getentropy
	.quad	N_getenv, getenv
	.quad	N_geteuid, geteuid
	.quad	N_getgid, getgid
	.quad	N_getpagesize, getpagesize
	.quad	N_getpeername, getpeername
	.quad	N_getpgid, getpgid
	.quad	N_getpid, getpid
	.quad	N_getppid, getppid
	.quad	N_getrandom, getrandom
	.quad	N_getrlimit, getrlimit
	.quad	N_getrusage, getrusage
	.quad	N_getsockname, getsockname
	.quad	N_getsockopt, getsockopt
	.quad	N_gettid, gettid
	.quad	N_gettimeofday, gettimeofday
	.quad	N_getuid, getuid
	.quad	N_gmtime, gmtime
	.quad	N_gmtime_r, gmtime_r
	.quad	N_grantpt, grantpt
	.quad	N_htonl, htonl
	.quad	N_htons, htons
	.quad	N_ioctl, ioctl
	.quad	N_isatty, isatty
	.quad	N_kill, kill
	.quad	N_link, link
	.quad	N_listen, listen
	.quad	N_localtime, localtime
	.quad	N_localtime_r, localtime_r
	.quad	N_lseek, lseek
	.quad	N_lstat, lstat
	.quad	N_madvise, madvise
	.quad	N_malloc, malloc
	.quad	N_malloc_usable_size, malloc_usable_size
	.quad	N_memchr, memchr
	.quad	N_memcmp, memcmp
	.quad	N_memcpy, memcpy
	.quad	N_memfd_create, memfd_create
	.quad	N_memmem, memmem
	.quad	N_memmove, memmove
	.quad	N_mempcpy, mempcpy
	.quad	N_memrchr, memrchr
	.quad	N_memset, memset
	.quad	N_mkdir, mkdir
	.quad	N_mkdirat, mkdirat
	.quad	N_mkdtemp, mkdtemp
	.quad	N_mktime, mktime
	.quad	N_mmap, mmap
	.quad	N_mount, mount
	.quad	N_mprotect, mprotect
	.quad	N_mremap, mremap
	.quad	N_msync, msync
	.quad	N_munmap, munmap
	.quad	N_nanosleep, nanosleep
	.quad	N_ntohl, ntohl
	.quad	N_ntohs, ntohs
	.quad	N_open, open
	.quad	N_open_memstream, open_memstream
	.quad	N_openat, openat
	.quad	N_opendir, opendir
	.quad	N_pclose, pclose
	.quad	N_pipe, pipe
	.quad	N_pipe2, pipe2
	.quad	N_poll, poll
	.quad	N_popen, popen
	.quad	N_posix_openpt, posix_openpt
	.quad	N_prctl, prctl
	.quad	N_pread, pread
	.quad	N_printf, printf
	.quad	N_ptsname, ptsname
	.quad	N_putc, putc
	.quad	N_putchar, putchar
	.quad	N_putenv, putenv
	.quad	N_puts, puts
	.quad	N_pwrite, pwrite
	.quad	N_qsort, qsort
	.quad	N_raise, raise
	.quad	N_read, read
	.quad	N_readdir, readdir
	.quad	N_readlink, readlink
	.quad	N_readlinkat, readlinkat
	.quad	N_readv, readv
	.quad	N_realloc, realloc
	.quad	N_realpath, realpath
	.quad	N_recv, recv
	.quad	N_recvfrom, recvfrom
	.quad	N_recvmsg, recvmsg
	.quad	N_rename, rename
	.quad	N_rewind, rewind
	.quad	N_rmdir, rmdir
	.quad	N_sbrk, sbrk
	.quad	N_scandir, scandir
	.quad	N_send, send
	.quad	N_sendfile, sendfile
	.quad	N_sendmsg, sendmsg
	.quad	N_sendto, sendto
	.quad	N_setenv, setenv
	.quad	N_setitimer, setitimer
	.quad	N_setpgid, setpgid
	.quad	N_setrlimit, setrlimit
	.quad	N_setsid, setsid
	.quad	N_setsockopt, setsockopt
	.quad	N_setvbuf, setvbuf
	.quad	N_shutdown, shutdown
	.quad	N_sigaction, sigaction
	.quad	N_sigaltstack, sigaltstack
	.quad	N_signal, signal
	.quad	N_signalfd4, signalfd4
	.quad	N_sigprocmask, sigprocmask
	.quad	N_sleep, sleep
	.quad	N_snprintf, snprintf
	.quad	N_socket, socket
	.quad	N_socketpair, socketpair
	.quad	N_sprintf, sprintf
	.quad	N_stat, stat
	.quad	N_statx, statx
	.quad	N_stderr, stderr
	.quad	N_stdin, stdin
	.quad	N_stdout, stdout
	.quad	N_stpcpy, stpcpy
	.quad	N_strcasecmp, strcasecmp
	.quad	N_strcat, strcat
	.quad	N_strchr, strchr
	.quad	N_strchrnul, strchrnul
	.quad	N_strcmp, strcmp
	.quad	N_strcpy, strcpy
	.quad	N_strcspn, strcspn
	.quad	N_strdup, strdup
	.quad	N_strerror, strerror
	.quad	N_strftime, strftime
	.quad	N_strlen, strlen
	.quad	N_strncasecmp, strncasecmp
	.quad	N_strncmp, strncmp
	.quad	N_strncpy, strncpy
	.quad	N_strndup, strndup
	.quad	N_strnlen, strnlen
	.quad	N_strrchr, strrchr
	.quad	N_strspn, strspn
	.quad	N_strstr, strstr
	.quad	N_strtod, strtod
	.quad	N_strtol, strtol
	.quad	N_strtoll, strtoll
	.quad	N_strtoul, strtoul
	.quad	N_strtoull, strtoull
	.quad	N_symlink, symlink
	.quad	N_syscall, syscall
	.quad	N_sysconf, sysconf
	.quad	N_sysinfo, sysinfo
	.quad	N_system, system
	.quad	N_time, time
	.quad	N_timegm, timegm
	.quad	N_truncate, truncate
	.quad	N_umask, umask
	.quad	N_umount2, umount2
	.quad	N_uname, uname
	.quad	N_ungetc, ungetc
	.quad	N_unlink, unlink
	.quad	N_unlinkat, unlinkat
	.quad	N_unlockpt, unlockpt
	.quad	N_unsetenv, unsetenv
	.quad	N_unshare, unshare
	.quad	N_usleep, usleep
	.quad	N_utimensat, utimensat
	.quad	N_wait, wait
	.quad	N_wait4, wait4
	.quad	N_waitpid, waitpid
	.quad	N_win_call, ui_call
	.quad	N_win_dll, ui_dll
	.quad	N_win_events, ui_events
	.quad	N_win_proc, ui_proc
	.quad	N_win_window, ui_window
	.quad	N_write, write
	.quad	N_writev, writev
own_end:
N___errno_location:	.string	"__errno_location"
N__exit:	.string	"_exit"
N_abort:	.string	"abort"
N_accept:	.string	"accept"
N_accept4:	.string	"accept4"
N_access:	.string	"access"
N_alarm:	.string	"alarm"
N_alphasort:	.string	"alphasort"
N_atof:	.string	"atof"
N_atoi:	.string	"atoi"
N_atol:	.string	"atol"
N_atoll:	.string	"atoll"
N_bind:	.string	"bind"
N_calloc:	.string	"calloc"
N_chdir:	.string	"chdir"
N_chmod:	.string	"chmod"
N_chown:	.string	"chown"
N_chroot:	.string	"chroot"
N_clearerr:	.string	"clearerr"
N_clock_gettime:	.string	"clock_gettime"
N_clock_nanosleep:	.string	"clock_nanosleep"
N_close:	.string	"close"
N_closedir:	.string	"closedir"
N_connect:	.string	"connect"
N_copy_file_range:	.string	"copy_file_range"
N_dprintf:	.string	"dprintf"
N_dup:	.string	"dup"
N_dup2:	.string	"dup2"
N_environ:	.string	"environ"
N_epoll_create1:	.string	"epoll_create1"
N_epoll_ctl:	.string	"epoll_ctl"
N_epoll_wait:	.string	"epoll_wait"
N_execl:	.string	"execl"
N_execv:	.string	"execv"
N_execve:	.string	"execve"
N_execvp:	.string	"execvp"
N_exit:	.string	"exit"
N_explicit_bzero:	.string	"explicit_bzero"
N_fchdir:	.string	"fchdir"
N_fchmod:	.string	"fchmod"
N_fclose:	.string	"fclose"
N_fcntl:	.string	"fcntl"
N_fdatasync:	.string	"fdatasync"
N_fdopen:	.string	"fdopen"
N_feof:	.string	"feof"
N_ferror:	.string	"ferror"
N_fflush:	.string	"fflush"
N_fgetc:	.string	"fgetc"
N_fgets:	.string	"fgets"
N_fileno:	.string	"fileno"
N_flock:	.string	"flock"
N_fopen:	.string	"fopen"
N_fork:	.string	"fork"
N_fprintf:	.string	"fprintf"
N_fputc:	.string	"fputc"
N_fputs:	.string	"fputs"
N_fread:	.string	"fread"
N_free:	.string	"free"
N_fseek:	.string	"fseek"
N_fstat:	.string	"fstat"
N_fstatat:	.string	"fstatat"
N_fsync:	.string	"fsync"
N_ftell:	.string	"ftell"
N_ftruncate:	.string	"ftruncate"
N_futimens:	.string	"futimens"
N_fwrite:	.string	"fwrite"
N_getc:	.string	"getc"
N_getcwd:	.string	"getcwd"
N_getdents64:	.string	"getdents64"
N_getegid:	.string	"getegid"
N_getentropy:	.string	"getentropy"
N_getenv:	.string	"getenv"
N_geteuid:	.string	"geteuid"
N_getgid:	.string	"getgid"
N_getpagesize:	.string	"getpagesize"
N_getpeername:	.string	"getpeername"
N_getpgid:	.string	"getpgid"
N_getpid:	.string	"getpid"
N_getppid:	.string	"getppid"
N_getrandom:	.string	"getrandom"
N_getrlimit:	.string	"getrlimit"
N_getrusage:	.string	"getrusage"
N_getsockname:	.string	"getsockname"
N_getsockopt:	.string	"getsockopt"
N_gettid:	.string	"gettid"
N_gettimeofday:	.string	"gettimeofday"
N_getuid:	.string	"getuid"
N_gmtime:	.string	"gmtime"
N_gmtime_r:	.string	"gmtime_r"
N_grantpt:	.string	"grantpt"
N_htonl:	.string	"htonl"
N_htons:	.string	"htons"
N_ioctl:	.string	"ioctl"
N_isatty:	.string	"isatty"
N_kill:	.string	"kill"
N_link:	.string	"link"
N_listen:	.string	"listen"
N_localtime:	.string	"localtime"
N_localtime_r:	.string	"localtime_r"
N_lseek:	.string	"lseek"
N_lstat:	.string	"lstat"
N_madvise:	.string	"madvise"
N_malloc:	.string	"malloc"
N_malloc_usable_size:	.string	"malloc_usable_size"
N_memchr:	.string	"memchr"
N_memcmp:	.string	"memcmp"
N_memcpy:	.string	"memcpy"
N_memfd_create:	.string	"memfd_create"
N_memmem:	.string	"memmem"
N_memmove:	.string	"memmove"
N_mempcpy:	.string	"mempcpy"
N_memrchr:	.string	"memrchr"
N_memset:	.string	"memset"
N_mkdir:	.string	"mkdir"
N_mkdirat:	.string	"mkdirat"
N_mkdtemp:	.string	"mkdtemp"
N_mktime:	.string	"mktime"
N_mmap:	.string	"mmap"
N_mount:	.string	"mount"
N_mprotect:	.string	"mprotect"
N_mremap:	.string	"mremap"
N_msync:	.string	"msync"
N_munmap:	.string	"munmap"
N_nanosleep:	.string	"nanosleep"
N_ntohl:	.string	"ntohl"
N_ntohs:	.string	"ntohs"
N_open:	.string	"open"
N_open_memstream:	.string	"open_memstream"
N_openat:	.string	"openat"
N_opendir:	.string	"opendir"
N_pclose:	.string	"pclose"
N_pipe:	.string	"pipe"
N_pipe2:	.string	"pipe2"
N_poll:	.string	"poll"
N_popen:	.string	"popen"
N_posix_openpt:	.string	"posix_openpt"
N_prctl:	.string	"prctl"
N_pread:	.string	"pread"
N_printf:	.string	"printf"
N_ptsname:	.string	"ptsname"
N_putc:	.string	"putc"
N_putchar:	.string	"putchar"
N_putenv:	.string	"putenv"
N_puts:	.string	"puts"
N_pwrite:	.string	"pwrite"
N_qsort:	.string	"qsort"
N_raise:	.string	"raise"
N_read:	.string	"read"
N_readdir:	.string	"readdir"
N_readlink:	.string	"readlink"
N_readlinkat:	.string	"readlinkat"
N_readv:	.string	"readv"
N_realloc:	.string	"realloc"
N_realpath:	.string	"realpath"
N_recv:	.string	"recv"
N_recvfrom:	.string	"recvfrom"
N_recvmsg:	.string	"recvmsg"
N_rename:	.string	"rename"
N_rewind:	.string	"rewind"
N_rmdir:	.string	"rmdir"
N_sbrk:	.string	"sbrk"
N_scandir:	.string	"scandir"
N_send:	.string	"send"
N_sendfile:	.string	"sendfile"
N_sendmsg:	.string	"sendmsg"
N_sendto:	.string	"sendto"
N_setenv:	.string	"setenv"
N_setitimer:	.string	"setitimer"
N_setpgid:	.string	"setpgid"
N_setrlimit:	.string	"setrlimit"
N_setsid:	.string	"setsid"
N_setsockopt:	.string	"setsockopt"
N_setvbuf:	.string	"setvbuf"
N_shutdown:	.string	"shutdown"
N_sigaction:	.string	"sigaction"
N_sigaltstack:	.string	"sigaltstack"
N_signal:	.string	"signal"
N_signalfd4:	.string	"signalfd4"
N_sigprocmask:	.string	"sigprocmask"
N_sleep:	.string	"sleep"
N_snprintf:	.string	"snprintf"
N_socket:	.string	"socket"
N_socketpair:	.string	"socketpair"
N_sprintf:	.string	"sprintf"
N_stat:	.string	"stat"
N_statx:	.string	"statx"
N_stderr:	.string	"stderr"
N_stdin:	.string	"stdin"
N_stdout:	.string	"stdout"
N_stpcpy:	.string	"stpcpy"
N_strcasecmp:	.string	"strcasecmp"
N_strncasecmp:	.string	"strncasecmp"
N_strcat:	.string	"strcat"
N_strchr:	.string	"strchr"
N_strchrnul:	.string	"strchrnul"
N_strcmp:	.string	"strcmp"
N_strcpy:	.string	"strcpy"
N_strcspn:	.string	"strcspn"
N_strdup:	.string	"strdup"
N_strerror:	.string	"strerror"
N_strftime:	.string	"strftime"
N_strlen:	.string	"strlen"
N_strncmp:	.string	"strncmp"
N_strncpy:	.string	"strncpy"
N_strndup:	.string	"strndup"
N_strnlen:	.string	"strnlen"
N_strrchr:	.string	"strrchr"
N_strspn:	.string	"strspn"
N_strstr:	.string	"strstr"
N_strtod:	.string	"strtod"
N_strtol:	.string	"strtol"
N_strtoll:	.string	"strtoll"
N_strtoul:	.string	"strtoul"
N_strtoull:	.string	"strtoull"
N_symlink:	.string	"symlink"
N_syscall:	.string	"syscall"
N_sysconf:	.string	"sysconf"
N_sysinfo:	.string	"sysinfo"
N_system:	.string	"system"
N_time:	.string	"time"
N_timegm:	.string	"timegm"
N_truncate:	.string	"truncate"
N_umask:	.string	"umask"
N_umount2:	.string	"umount2"
N_uname:	.string	"uname"
N_ungetc:	.string	"ungetc"
N_unlink:	.string	"unlink"
N_unlinkat:	.string	"unlinkat"
N_unlockpt:	.string	"unlockpt"
N_unsetenv:	.string	"unsetenv"
N_unshare:	.string	"unshare"
N_usleep:	.string	"usleep"
N_utimensat:	.string	"utimensat"
N_wait:	.string	"wait"
N_wait4:	.string	"wait4"
N_waitpid:	.string	"waitpid"
N_win_call:	.string	"win_call"
N_win_dll:	.string	"win_dll"
N_win_events:	.string	"win_events"
N_win_proc:	.string	"win_proc"
N_win_window:	.string	"win_window"
N_write:	.string	"write"
N_writev:	.string	"writev"
	.globl	core_data_end, core_bss_end
	.section .data.core,"aw"
	.balign	16
core_data_end:
	.section .bss.core,"aw",@nobits
	.balign	16
core_bss_end:
