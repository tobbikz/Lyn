/* What win.S asks of Lyn, for a program in assembly that is not Lyn: `lyn as` puts both after the files that it is given when the program is for Windows. It is not
 * in src/lyn.txt */
	.globl	env, env_n, env_own, environ, call_depth, self_off, lyn_root
	.bss
	.balign	8
env:	.skip	8
env_n:	.skip	8
env_own: .skip	8
environ: .skip	8
call_depth: .skip 8
	.data
	.balign	8
self_off: .quad	1				/* it is not Lyn: it has no commands */
	.text
lyn_root:
	leaq	wal_none(%rip), %rax
	ret
	.section .rodata
wal_none: .string ""
