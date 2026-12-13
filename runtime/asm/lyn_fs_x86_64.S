/* F-ASM-101 — freestanding Lyn entry (x86_64 Linux, no libc).
 * Syscalls: write(1)=1, exit(60). AT&T syntax.
 * --version | -V | version → "lyn 1.0.0\n"; else usage, exit 2.
 */
	.global _start

	.section .rodata
ver_msg:
	.ascii	"lyn 1.0.0\n"
	.set	ver_len, . - ver_msg
usage_msg:
	.ascii	"lyn (freestanding F-ASM-101)\n"
	.ascii	"  lyn --version\n"
	.ascii	"  (hosted: lyn-hosted …)\n"
	.set	usage_len, . - usage_msg
s_version:
	.asciz	"--version"
s_V:
	.asciz	"-V"
s_verword:
	.asciz	"version"

	.text
/* write(fd=rdi, buf=rsi, len=rdx) */
sys_write:
	movl	$1, %eax
	syscall
	ret

/* exit(code=rdi) — noreturn */
sys_exit:
	movl	$60, %eax
	syscall

/* cmp_cstr: %rsi = a, %rdi = b; returns ZF set if equal. Clobbers %al/%cl. */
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

_start:
	movq	%rsp, %rbp
	movl	(%rbp), %eax			/* argc */
	cmpl	$2, %eax
	jl	do_usage
	movq	16(%rbp), %r12			/* argv[1] */
	testq	%r12, %r12
	jz	do_usage

	movq	%r12, %rsi
	leaq	s_version(%rip), %rdi
	call	cmp_cstr
	je	do_version

	movq	%r12, %rsi
	leaq	s_V(%rip), %rdi
	call	cmp_cstr
	je	do_version

	movq	%r12, %rsi
	leaq	s_verword(%rip), %rdi
	call	cmp_cstr
	je	do_version
	jmp	do_usage

do_version:
	movl	$1, %edi
	leaq	ver_msg(%rip), %rsi
	movl	$ver_len, %edx
	call	sys_write
	xorl	%edi, %edi
	call	sys_exit

do_usage:
	movl	$1, %edi
	leaq	usage_msg(%rip), %rsi
	movl	$usage_len, %edx
	call	sys_write
	movl	$2, %edi
	call	sys_exit
