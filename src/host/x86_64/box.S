/* box.S — Box: one place with a value, that all who have the box see (#1251).
 *
 * The value is a record with no fields (6) whose name is sp_box, and whose 24 is its cell: 40 bytes, as a variable has them. Nobody else has what a variable
 * alone has (jit.S, words.S), so a list in a box is changed where it is, and its numbers are together, as those of a variable. Who asks for all that is in
 * the box gets it as any other value (nat_unpack), and from then on it is of both: the next change makes a copy for the box.
 * 40 of the cell is 1 while it is being written out: a box may have itself.
 */
	.section	.note.GNU-stack,"",@progbits
	.text

/* rdi a value that has to be a box, ecx of the function rsi > rax its cell. rdi, rsi and rdx stay */
	.macro	CELL reg, name
	movq	24(\reg), %rax
	leaq	sp_box(%rip), %rcx
	cmpq	%rcx, 16(\reg)
	leaq	\name(%rip), %r8
	jne	bx_not
	.endm
bx_not:						/* r8 the function. What it got is at rsi */
	movl	(%rsi), %edi
	movq	16(%rsi), %rsi
	andq	$-16, %rsp
	pushq	%r8
	pushq	%r8
	cmpl	$6, %edi
	je	1f
	call	kg_kind
	movq	%rax, %rsi
1:	popq	%rdx
	popq	%rdx
	movq	%rsi, %rcx
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	leaq	bx_noteb(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* rdi gets a box with the value rsi */
	.globl	nat_box
	.type	nat_box, @function
nat_box:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rdi, %rbx
	movq	%rsi, %r12
	movl	$48, %edi
	call	al_aalloc
	movups	(%r12), %xmm0
	movups	16(%r12), %xmm1
	movq	32(%r12), %rcx
	movups	%xmm0, (%rax)
	movups	%xmm1, 16(%rax)
	movq	%rcx, 32(%rax)
	movq	$0, 40(%rax)
	movl	$6, (%rbx)
	movq	$0, 8(%rbx)
	leaq	sp_box(%rip), %rcx
	movq	%rcx, 16(%rbx)
	movq	%rax, 24(%rbx)
	movq	$0, 32(%rbx)
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
/* rdi gets what is in the box rsi, all of it */
	.globl	nat_boxget
	.type	nat_boxget, @function
nat_boxget:
	CELL	%rsi, n_by_box_get
	pushq	%rdi
	pushq	%rax
	subq	$8, %rsp
nat_boxget1:
	cmpl	$43, (%rax)			/* it is as only a variable has it */
	jbe	1f
	movq	%rax, %rdi
	call	nat_unpack
1:	addq	$8, %rsp
	popq	%rax
	popq	%rdi
	movups	(%rax), %xmm0
	movups	16(%rax), %xmm1
	movq	32(%rax), %rcx
	movups	%xmm0, (%rdi)
	movups	%xmm1, 16(%rdi)
	movq	%rcx, 32(%rdi)
	ret
/* rdi gets what is in the cell rsi, as any value */
	.globl	nat_cellval
	.type	nat_cellval, @function
nat_cellval:
	movq	%rsi, %rax
	pushq	%rdi
	pushq	%rax
	subq	$8, %rsp
	jmp	nat_boxget1
/* the box rsi has the value rdx from now on. rdi gets nothing, as in the ones that follow */
	.globl	nat_boxset
	.type	nat_boxset, @function
nat_boxset:
	CELL	%rsi, n_by_box_set
	movups	(%rdx), %xmm0
	movups	16(%rdx), %xmm1
	movq	32(%rdx), %rcx
	movups	%xmm0, (%rax)
	movups	%xmm1, 16(%rax)
	movq	%rcx, 32(%rax)
bx_none:
	pxor	%xmm0, %xmm0
	movups	%xmm0, (%rdi)
	movups	%xmm0, 16(%rdi)
	movq	$0, 32(%rdi)
	ret
/* rdi gets what the list, the map or the Bytes of the box rsi have at rdx */
	.globl	nat_boxat
	.type	nat_boxat, @function
nat_boxat:
	CELL	%rsi, n_by_box_at
	movl	(%rax), %ecx
	movq	%rax, %rsi
	cmpl	$44, %ecx			/* numbers together: the ones that a program asks for most */
	jne	2f
	cmpl	$1, (%rdx)
	jne	9f
	movq	8(%rdx), %rdx
	movslq	32(%rax), %rcx
	cmpq	%rcx, %rdx
	jae	nat_get
	movq	24(%rax), %rcx
	movq	(%rcx,%rdx,8), %rcx
	movq	$1, (%rdi)
	movq	%rcx, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	ret
2:	cmpl	$12, %ecx
	je	nat_mapat
	cmpl	$48, %ecx
	je	nat_mapat
	cmpl	$1, (%rdx)
	jne	9f
	cmpl	$6, %ecx
	je	3f
	movq	8(%rdx), %rdx
	jmp	nat_get
3:	leaq	sp_bytes(%rip), %rcx
	cmpq	%rcx, 16(%rax)
	jne	9f
	pushq	%rdi
	movq	%rax, %rdi
	movq	8(%rdx), %rsi
	call	nat_byat
	popq	%rdi
	movq	$1, (%rdi)
	movq	%rax, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	ret
9:	leaq	n_by_box_at(%rip), %rsi
bx_bad:						/* rsi the function: that is no place of what the box has */
	leaq	bx_place(%rip), %rdi
	xorl	%eax, %eax
	andq	$-16, %rsp
	call	al_die
/* the list, the map or the Bytes of the box rsi get rcx at rdx */
	.globl	nat_boxput
	.type	nat_boxput, @function
nat_boxput:
	CELL	%rsi, n_by_box_put
	pushq	%rdi
	movq	24(%rsi), %rdi			/* CELL took rcx */
	movq	%r9, %rcx
	movl	(%rdi), %eax
	cmpl	$44, %eax
	jne	2f
	cmpl	$1, (%rdx)			/* a number in a list of numbers that is ours */
	jne	4f
	cmpl	$1, (%rcx)
	jne	4f
	cmpq	$1, 16(%rdi)
	jne	4f
	movq	8(%rdx), %rsi
	movslq	32(%rdi), %rax
	cmpq	%rax, %rsi
	jae	4f
	movq	8(%rcx), %rax
	movq	24(%rdi), %rcx
	movq	%rax, (%rcx,%rsi,8)
	popq	%rdi
	jmp	bx_none
2:	cmpl	$12, %eax
	je	3f
	cmpl	$48, %eax
	je	3f
	cmpl	$6, %eax
	je	5f
4:	cmpl	$1, (%rdx)
	jne	9f
	cmpl	$4, %eax
	je	41f
	cmpl	$44, %eax
	jb	9f
41:	movq	8(%rdx), %rax
	movslq	32(%rdi), %rsi
	cmpq	%rsi, %rax
	jae	8f
	movq	%rdx, %rsi
	movq	%rcx, %rdx
	call	nat_listput
	popq	%rdi
	jmp	bx_none
3:	movq	%rdx, %rsi
	movq	%rcx, %rdx
	call	nat_mapput
	popq	%rdi
	jmp	bx_none
5:	leaq	sp_bytes(%rip), %rax
	cmpq	%rax, 16(%rdi)
	jne	9f
	cmpl	$1, (%rdx)
	jne	9f
	cmpl	$1, (%rcx)
	jne	9f
	movq	8(%rdx), %rdx
	movq	8(%rcx), %rcx
	movq	%rdi, %rsi
	call	nat_byput
	popq	%rdi
	jmp	bx_none
8:	movq	%rax, %rdi			/* a place that is not there is never nothing */
	jmp	get_out
9:	leaq	n_by_box_put(%rip), %rsi
	jmp	bx_bad
/* map_get(m, k) and map_or(m, k, other) of the map that is in the box rsi */
	.globl	nat_boxfind, nat_boxor
	.type	nat_boxfind, @function
nat_boxfind:
	CELL	%rsi, n_by_box_find
	movq	%rax, %rsi
	jmp	nat_mapget
	.type	nat_boxor, @function
nat_boxor:
	CELL	%rsi, n_by_box_or
	movq	%rax, %rsi
	movq	%r9, %rcx
	jmp	nat_mapor
/* the list of the box rsi gets one more, rdx */
	.globl	nat_boxpush
	.type	nat_boxpush, @function
nat_boxpush:
	CELL	%rsi, n_by_box_push
	pushq	%rdi
	movq	%rax, %rdi
	movq	%rdx, %rsi
	call	nat_push
	popq	%rdi
	jmp	bx_none
/* rdi gets how many things what is in the box rsi has */
	.globl	nat_boxlen
	.type	nat_boxlen, @function
nat_boxlen:
	CELL	%rsi, n_by_box_len
	pushq	%rdi
	movq	%rax, %rdi
	call	nat_len
	popq	%rdi
	movq	$1, (%rdi)
	movq	%rax, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	$0, 24(%rdi)
	movq	$0, 32(%rdi)
	ret

/* Three that compiled code calls for a number, as it then goes on with numbers alone: the box at rdi, rsi a place > rax. fe_surface.S calls box_at and box_get
 * box//at and box//get where --check knows that an I comes */
	.globl	nat_boxati, nat_boxgeti, nat_boxleni
	.type	nat_boxati, @function
nat_boxati:
	movq	24(%rdi), %rax
	leaq	sp_box(%rip), %rcx
	cmpq	%rcx, 16(%rdi)
	jne	8f
	cmpl	$44, (%rax)
	jne	2f
	movslq	32(%rax), %rcx
	cmpq	%rcx, %rsi
	jae	1f
	movq	24(%rax), %rax
	movq	(%rax,%rsi,8), %rax
	ret
1:	movq	%rsi, %rdi
	movq	%rcx, %rsi
	andq	$-16, %rsp
	jmp	get_out
2:	cmpl	$4, (%rax)
	jne	8f
	movslq	32(%rax), %rcx
	cmpq	%rcx, %rsi
	jae	1b
	leaq	(%rsi,%rsi,4), %rcx
	shlq	$3, %rcx
	addq	24(%rax), %rcx
	cmpl	$1, (%rcx)
	jne	9f
	movq	8(%rcx), %rax
	ret
8:	subq	$104, %rsp			/* the slow way, that says what is wrong too */
	movq	$1, 8(%rsp)
	movq	%rsi, 16(%rsp)
	leaq	8(%rsp), %rdx
	movq	%rdi, %rsi
	leaq	56(%rsp), %rdi
	call	nat_boxat
	leaq	56(%rsp), %rcx
	cmpl	$1, (%rcx)
	jne	9f
	movq	64(%rsp), %rax
	addq	$104, %rsp
	ret
	.type	nat_boxgeti, @function
nat_boxgeti:
	movq	24(%rdi), %rax
	leaq	sp_box(%rip), %rcx
	cmpq	%rcx, 16(%rdi)
	jne	7f
	movq	%rax, %rcx
	cmpl	$1, (%rcx)
	jne	9f
	movq	8(%rcx), %rax
	ret
7:	movq	%rdi, %rsi
	jmp	nat_boxget			/* it is no box */
9:	movl	(%rcx), %edi			/* something that --check could not see, as what comes from JSON, went in where an I has to be */
	andq	$-16, %rsp
	call	kg_kind
	movq	%rax, %rsi
	leaq	bx_noint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.type	nat_boxleni, @function
nat_boxleni:
	movq	%rdi, %rsi
	CELL	%rsi, n_by_box_len
	movq	%rax, %rdi
	jmp	nat_len

/* the same as functions: the arguments to the stack, and one of those */
	.macro	BOXF name, n, nat
	.globl	h_\name
h_\name:
	movl	$\n, %edi
	leaq	\nat(%rip), %rax
	subq	$8, %rsp
	call	sp_need
	addq	$8, %rsp
	leaq	\nat(%rip), %rax
	movl	$\n, %ecx
	jmp	bx_call
	.endm
	BOXF	box, 1, nat_box
	BOXF	box_get, 1, nat_boxget
	BOXF	box_set, 2, nat_boxset
	BOXF	box_at, 2, nat_boxat
	BOXF	box_put, 3, nat_boxput
	BOXF	box_push, 2, nat_boxpush
	BOXF	box_len, 1, nat_boxlen
	BOXF	box_ati, 2, nat_boxat
	BOXF	box_geti, 1, nat_boxget
	BOXF	box_find, 2, nat_boxfind
	BOXF	box_or, 3, nat_boxor
bx_call:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$128, %rsp
	movq	%rax, %r14
	movl	%ecx, %ebp
	xorl	%ebx, %ebx
1:	movl	%ebx, %edi
	leaq	(%rbx,%rbx,4), %rdx
	leaq	(%rsp,%rdx,8), %rdx
	call	sp_eval
	incl	%ebx
	cmpl	%ebp, %ebx
	jb	1b
	movq	%r15, %rdi
	movq	%rsp, %rsi
	leaq	40(%rsp), %rdx
	leaq	80(%rsp), %rcx
	movq	%rcx, %r9
	call	*%r14
	addq	$128, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret

	.section .rodata
	.globl	sp_box
sp_box:	.string	"Box"
bx_noint: .string "E319: the box has to have an I there, and it has %s"
bx_noteb: .string "E319: `%s` takes a box as argument 1, and here it gets %s"
bx_place: .string "E319: `%s` takes the place of a list or of Bytes, an I, or the name of a map, and here the box has something else"
	.globl	n_by_box
n_by_box: .string "box"
	.globl	n_by_box_get
n_by_box_get: .string "box_get"
	.globl	n_by_box_set
n_by_box_set: .string "box_set"
	.globl	n_by_box_at
n_by_box_at: .string "box_at"
	.globl	n_by_box_put
n_by_box_put: .string "box_put"
	.globl	n_by_box_push
n_by_box_push: .string "box_push"
	.globl	n_by_box_len
n_by_box_len: .string "box_len"
	.globl	n_by_box_find, n_by_box_or, n_by_box_ati, n_by_box_geti
n_by_box_ati: .string "box//at"
n_by_box_geti: .string "box//get"
n_by_box_find: .string "box_find"
n_by_box_or: .string "box_or"
