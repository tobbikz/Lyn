/* F-ASM-101/102 — freestanding Lyn (x86_64 Linux, no libc).
 * Syscalls: read=0 write=1 open=2 close=3 exit=60
 * --version | -V | version
 * --safe-check <file>  (F-SAFE-01 hook: reject "mut ")
 * <file.lyn>           (F-ASM-102: open/read, extract print("…"), write)
 */
	.global _start

	.equ	SYS_READ, 0
	.equ	SYS_WRITE, 1
	.equ	SYS_OPEN, 2
	.equ	SYS_CLOSE, 3
	.equ	SYS_EXIT, 60
	.equ	O_RDONLY, 0
	.equ	BUF_CAP, 8192

	.section .bss
	.align 16
file_buf:
	.space	BUF_CAP

	.section .rodata
ver_msg:
	.ascii	"lyn 1.0.0\n"
	.set	ver_len, . - ver_msg
usage_msg:
	.ascii	"lyn (freestanding F-ASM-102)\n"
	.ascii	"  lyn --version\n"
	.ascii	"  lyn --safe-check <file.lyn>\n"
	.ascii	"  lyn <file.lyn>   # mini print(\"…\") runner\n"
	.ascii	"  (full frontend: lyn-hosted)\n"
	.set	usage_len, . - usage_msg
err_open:
	.ascii	"E: open failed\n"
	.set	err_open_len, . - err_open
err_read:
	.ascii	"E: read failed\n"
	.set	err_read_len, . - err_read
err_print:
	.ascii	"E: no print(\"…\") in file (F-ASM-102 subset)\n"
	.set	err_print_len, . - err_print
err_mut:
	.ascii	"E311: mutable alias/mut forbidden (F-SAFE-01)\n"
	.set	err_mut_len, . - err_mut
ok_safe:
	.ascii	"safe-check ok\n"
	.set	ok_safe_len, . - ok_safe
s_version:
	.asciz	"--version"
s_V:
	.asciz	"-V"
s_verword:
	.asciz	"version"
s_safe:
	.asciz	"--safe-check"
pat_print:
	.ascii	"print(\""
	.set	pat_print_len, . - pat_print
pat_assign:
	.ascii	"= \""
	.set	pat_assign_len, . - pat_assign
pat_mut:
	.ascii	"mut "
	.set	pat_mut_len, . - pat_mut
nl_byte:
	.byte	10

	.text
sys_write:
	movl	$SYS_WRITE, %eax
	syscall
	ret
sys_exit:
	movl	$SYS_EXIT, %eax
	syscall
/* open(path=rdi, flags=rsi, mode=rdx) → rax */
sys_open:
	movl	$SYS_OPEN, %eax
	syscall
	ret
sys_read:
	movl	$SYS_READ, %eax
	syscall
	ret
sys_close:
	movl	$SYS_CLOSE, %eax
	syscall
	ret

cmp_cstr:
1:
	movb	(%rsi), %al
	movb	(%rdi), %cl
	cmpb	%cl, %al
	jne	2f
	testb	%al, %al
	je	2f
	incq	%rsi
	incq	%rdi
	jmp	1b
2:
	ret

/* ends_with_lyn: %rdi = cstr; ZF if ends with .lyn */
ends_with_lyn:
	movq	%rdi, %rsi
1:
	cmpb	$0, (%rsi)
	je	2f
	incq	%rsi
	jmp	1b
2:
	subq	$4, %rsi
	cmpq	%rdi, %rsi
	jb	3f
	cmpb	$'.', (%rsi)
	jne	3f
	cmpb	$'l', 1(%rsi)
	jne	3f
	cmpb	$'y', 2(%rsi)
	jne	3f
	cmpb	$'n', 3(%rsi)
	jne	3f
	xorl	%eax, %eax
	ret
3:
	movl	$1, %eax
	testl	%eax, %eax
	ret

/* find_str: %rdi=pat, %edx=patlen → %rax=0/%r14=after pat, or rax=1 */
find_str:
	leaq	file_buf(%rip), %rsi
	movq	%r13, %rcx
	movslq	%edx, %r10
	cmpq	%r10, %rcx
	jb	fs_fail
fs_loop:
	movq	%rdi, %r9
	movl	%edx, %r11d
	movq	%rsi, %r8
fs_cmp:
	movb	(%r8), %al
	movb	(%r9), %bl
	cmpb	%bl, %al
	jne	fs_next
	incq	%r8
	incq	%r9
	decl	%r11d
	jnz	fs_cmp
	movq	%r8, %r14
	xorl	%eax, %eax
	ret
fs_next:
	incq	%rsi
	decq	%rcx
	cmpq	%r10, %rcx
	jae	fs_loop
fs_fail:
	movl	$1, %eax
	ret

find_print:
	leaq	pat_print(%rip), %rdi
	movl	$pat_print_len, %edx
	call	find_str
	testl	%eax, %eax
	jz	1f
	leaq	pat_assign(%rip), %rdi
	movl	$pat_assign_len, %edx
	call	find_str
1:
	ret

/* find_mut: search for "mut " in buffer; ZF clear if found (eax=1 found) */
find_mut:
	leaq	file_buf(%rip), %rsi
	movq	%r13, %rcx
	cmpq	$pat_mut_len, %rcx
	jb	fm_no
fm_loop:
	leaq	pat_mut(%rip), %rdi
	movl	$pat_mut_len, %edx
	movq	%rsi, %r8
	movq	%rdi, %r9
fm_cmp:
	movb	(%r8), %al
	movb	(%r9), %bl
	cmpb	%bl, %al
	jne	fm_next
	incq	%r8
	incq	%r9
	decl	%edx
	jnz	fm_cmp
	movl	$1, %eax
	ret
fm_next:
	incq	%rsi
	decq	%rcx
	cmpq	$pat_mut_len, %rcx
	jae	fm_loop
fm_no:
	xorl	%eax, %eax
	ret

/* load_file: path in %rdi → file_buf, length %r13; exit on error */
load_file:
	pushq	%rdi
	movq	%rdi, %rdi
	movl	$O_RDONLY, %esi
	xorl	%edx, %edx
	call	sys_open
	popq	%rdi
	cmpq	$0, %rax
	jl	lf_open_fail
	movq	%rax, %r12			/* fd */
	movl	%r12d, %edi
	leaq	file_buf(%rip), %rsi
	movl	$BUF_CAP, %edx
	call	sys_read
	cmpq	$0, %rax
	jl	lf_read_fail
	movq	%rax, %r13			/* nbytes */
	movl	%r12d, %edi
	call	sys_close
	ret
lf_open_fail:
	movl	$2, %edi
	leaq	err_open(%rip), %rsi
	movl	$err_open_len, %edx
	call	sys_write
	movl	$1, %edi
	call	sys_exit
lf_read_fail:
	movl	%r12d, %edi
	call	sys_close
	movl	$2, %edi
	leaq	err_read(%rip), %rsi
	movl	$err_read_len, %edx
	call	sys_write
	movl	$1, %edi
	call	sys_exit

/* emit_print_payload: %r14 → start of string inside quotes; write until " */
emit_print:
	xorl	%edx, %edx
1:
	leaq	file_buf(%rip), %rcx
	addq	%r13, %rcx
	movq	%r14, %rax
	addq	%rdx, %rax
	cmpq	%rcx, %rax
	jae	ep_fail
	movb	(%rax), %al
	cmpb	$0x22, %al			/* '"' */
	je	2f
	incq	%rdx
	jmp	1b
2:
	testq	%rdx, %rdx
	jz	ep_fail
	movl	$1, %edi
	movq	%r14, %rsi
	call	sys_write
	movl	$1, %edi
	leaq	nl_byte(%rip), %rsi
	movl	$1, %edx
	call	sys_write
	ret
ep_fail:
	movl	$2, %edi
	leaq	err_print(%rip), %rsi
	movl	$err_print_len, %edx
	call	sys_write
	movl	$1, %edi
	call	sys_exit

_start:
	movq	%rsp, %rbp
	movl	(%rbp), %eax			/* argc */
	cmpl	$2, %eax
	jl	do_usage
	movq	16(%rbp), %r15			/* argv[1] */

	/* --version family */
	movq	%r15, %rsi
	leaq	s_version(%rip), %rdi
	call	cmp_cstr
	je	do_version
	movq	%r15, %rsi
	leaq	s_V(%rip), %rdi
	call	cmp_cstr
	je	do_version
	movq	%r15, %rsi
	leaq	s_verword(%rip), %rdi
	call	cmp_cstr
	je	do_version

	/* --safe-check <file> */
	movq	%r15, %rsi
	leaq	s_safe(%rip), %rdi
	call	cmp_cstr
	jne	try_lyn_file
	cmpl	$3, (%rbp)
	jl	do_usage
	movq	24(%rbp), %rdi			/* argv[2] */
	call	load_file
	call	find_mut
	testl	%eax, %eax
	jnz	do_mut_fail
	movl	$1, %edi
	leaq	ok_safe(%rip), %rsi
	movl	$ok_safe_len, %edx
	call	sys_write
	xorl	%edi, %edi
	call	sys_exit

try_lyn_file:
	movq	%r15, %rdi
	call	ends_with_lyn
	jnz	do_usage
	movq	%r15, %rdi
	call	load_file
	/* F-SAFE-01 also on run path */
	call	find_mut
	testl	%eax, %eax
	jnz	do_mut_fail
	call	find_print
	testl	%eax, %eax
	jnz	do_print_fail
	call	emit_print
	xorl	%edi, %edi
	call	sys_exit

do_version:
	movl	$1, %edi
	leaq	ver_msg(%rip), %rsi
	movl	$ver_len, %edx
	call	sys_write
	xorl	%edi, %edi
	call	sys_exit

do_mut_fail:
	movl	$2, %edi
	leaq	err_mut(%rip), %rsi
	movl	$err_mut_len, %edx
	call	sys_write
	movl	$1, %edi
	call	sys_exit

do_print_fail:
	movl	$2, %edi
	leaq	err_print(%rip), %rsi
	movl	$err_print_len, %edx
	call	sys_write
	movl	$1, %edi
	call	sys_exit

do_usage:
	movl	$1, %edi
	leaq	usage_msg(%rip), %rsi
	movl	$usage_len, %edx
	call	sys_write
	movl	$2, %edi
	call	sys_exit
	.section	.note.GNU-stack,"",@progbits
