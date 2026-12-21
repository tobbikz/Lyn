/* G2 batch kits — batch_wave2.lyn (F-XC / HF / PH / NS). Linked with spine.S.
 * spine_try dispatches via sp_tab entries patched into spine.S.
 */
	.text
/* Return double bits in rax as Float Val (tag 5). */
	.type	g2_dbl, @function
g2_dbl:
	movl	$5, (%r15)
	movq	%rax, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret

/* Some(Str) — rdi=C string. Builds inner Val then Option. */
	.type	g2_some_str, @function
g2_some_str:
	subq	$24, %rsp
	movq	%rdi, 8(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 16(%rsp)
	movl	$2, (%rax)
	movq	$0, 8(%rax)
	movq	8(%rsp), %rcx
	movq	%rcx, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	16(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$24, %rsp
	ret

/* Some(Int) — rdi=i64 */
	.type	g2_some_int, @function
g2_some_int:
	subq	$24, %rsp
	movq	%rdi, 8(%rsp)
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, 16(%rsp)
	movl	$1, (%rax)
	movq	8(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	$0, 16(%rax)
	movq	$0, 24(%rax)
	movl	$0, 32(%rax)
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_some(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	16(%rsp), %rcx
	movq	%rcx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$24, %rsp
	ret

	.type	g2_none, @function
g2_none:
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	sp_none2(%rip), %rcx
	movq	%rcx, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret
	.globl	h_graft_set
h_graft_set:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2g_ss:
	movq	32(%rsp), %r8
	cmpq	g2_graftx(%rip), %r8
	jge	.g2g_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2g_su
	addq	$1, 32(%rsp)
	jmp	.g2g_ss
.g2g_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2g_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2g_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_graftx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2g_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_graft_get
h_graft_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2g_gs:
	movq	24(%rsp), %r8
	cmpq	g2_graftx(%rip), %r8
	jge	.g2g_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2g_gh
	addq	$1, 24(%rsp)
	jmp	.g2g_gs
.g2g_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_graft(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2g_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_merge_mind
h_merge_mind:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2m_ss:
	movq	32(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2m_su
	addq	$1, 32(%rsp)
	jmp	.g2m_ss
.g2m_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2m_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2m_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_mergex(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2m_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_merge_minds_get
h_merge_minds_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2m_gs:
	movq	24(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2m_gh
	addq	$1, 24(%rsp)
	jmp	.g2m_gs
.g2m_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2m_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_merge_minds_has
h_merge_minds_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2m_hs:
	movq	24(%rsp), %r8
	cmpq	g2_mergex(%rip), %r8
	jge	.g2m_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_merge(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2m_h1
	addq	$1, 24(%rsp)
	jmp	.g2m_hs
.g2m_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2m_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_shape_cast
h_shape_cast:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2sh_ss:
	movq	32(%rsp), %r8
	cmpq	g2_shapex(%rip), %r8
	jge	.g2sh_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2sh_su
	addq	$1, 32(%rsp)
	jmp	.g2sh_ss
.g2sh_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sh_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2sh_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_shapex(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sh_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_shape_of
h_shape_of:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sh_gs:
	movq	24(%rsp), %r8
	cmpq	g2_shapex(%rip), %r8
	jge	.g2sh_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2sh_gh
	addq	$1, 24(%rsp)
	jmp	.g2sh_gs
.g2sh_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_shape(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2sh_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_schema_put
h_schema_put:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2sc_ss:
	movq	32(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2sc_su
	addq	$1, 32(%rsp)
	jmp	.g2sc_ss
.g2sc_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sc_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2sc_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_schemax(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2sc_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_schema_get
h_schema_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sc_gs:
	movq	24(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2sc_gh
	addq	$1, 24(%rsp)
	jmp	.g2sc_gs
.g2sc_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2sc_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_schema_has
h_schema_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2sc_hs:
	movq	24(%rsp), %r8
	cmpq	g2_schemax(%rip), %r8
	jge	.g2sc_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_schema(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2sc_h1
	addq	$1, 24(%rsp)
	jmp	.g2sc_hs
.g2sc_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2sc_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_locality_set
h_locality_set:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2lo_ss:
	movq	32(%rsp), %r8
	cmpq	g2_locx(%rip), %r8
	jge	.g2lo_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2lo_su
	addq	$1, 32(%rsp)
	jmp	.g2lo_ss
.g2lo_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2lo_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2lo_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_locx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2lo_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_locality_get
h_locality_get:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lo_gs:
	movq	24(%rsp), %r8
	cmpq	g2_locx(%rip), %r8
	jge	.g2lo_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2lo_gh
	addq	$1, 24(%rsp)
	jmp	.g2lo_gs
.g2lo_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_loc(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2lo_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_future_promise
h_future_promise:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2fu_ss:
	movq	32(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_sa
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2fu_su
	addq	$1, 32(%rsp)
	jmp	.g2fu_ss
.g2fu_su:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2fu_sa:
	movq	32(%rsp), %r8
	cmpq	$31, %r8
	jg	.g2fu_sf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_futx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2fu_sf:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_future_claim
h_future_claim:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fu_gs:
	movq	24(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_gn
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2fu_gh
	addq	$1, 24(%rsp)
	jmp	.g2fu_gs
.g2fu_gh:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* remove: swap with last */
	movq	g2_futx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_futx(%rip)
	cmpq	%r8, %r9
	je	.g2fu_gr
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
.g2fu_gr:
	movq	32(%rsp), %rdi
	addq	$56, %rsp
	jmp	g2_some_str
.g2fu_gn:
	addq	$56, %rsp
	jmp	g2_none
	.globl	h_future_has
h_future_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fu_hs:
	movq	24(%rsp), %r8
	cmpq	g2_futx(%rip), %r8
	jge	.g2fu_h0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_fut(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2fu_h1
	addq	$1, 24(%rsp)
	jmp	.g2fu_hs
.g2fu_h1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2fu_h0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_metabolic_set
h_metabolic_set:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_metab(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_metabolic_get
h_metabolic_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_metab(%rip), %rdi
	testq	%rdi, %rdi
	jne	1f
	leaq	g2_empty(%rip), %rdi
1:	jmp	sp_str
	.globl	h_devil_advocate
h_devil_advocate:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_devil(%rip)
	movl	$1, g2_devilon(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_devil_advocate_get
h_devil_advocate_get:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, g2_devilon(%rip)
	je	1f
	movq	g2_devil(%rip), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_forget_after
h_forget_after:
	movl	$2, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2f_s:
	movq	32(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2f_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2f_u
	addq	$1, 32(%rsp)
	jmp	.g2f_s
.g2f_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2f_a:
	cmpq	$31, 32(%rsp)
	jg	.g2f_full
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_forgetx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2f_full:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_forget_has
h_forget_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2fh_s:
	movq	24(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2fh0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2fh1
	addq	$1, 24(%rsp)
	jmp	.g2fh_s
.g2fh1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2fh0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_forget_tick
h_forget_tick:
	movl	$0, %edi
	call	sp_need
	subq	$24, %rsp
	movq	$0, 8(%rsp)
.g2ft_s:
	movq	8(%rsp), %r8
	cmpq	g2_forgetx(%rip), %r8
	jge	.g2ft_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdx
	subq	$1, %rdx
	movq	%rdx, 8(%rax)
	cmpq	$0, %rdx
	jg	.g2ft_n
	/* remove entry r8 by swap-with-last */
	movq	g2_forgetx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_forgetx(%rip)
	cmpq	%r8, %r9
	jl	.g2ft_s
	je	.g2ft_s
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_forget(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
	jmp	.g2ft_s
.g2ft_n:
	addq	$1, 8(%rsp)
	jmp	.g2ft_s
.g2ft_d:
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
	.globl	h_resonate_set
h_resonate_set:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2rs_s:
	movq	48(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rs_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2rs_u
	addq	$1, 48(%rsp)
	jmp	.g2rs_s
.g2rs_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rs_a:
	cmpq	$31, 48(%rsp)
	jg	.g2rs_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_resx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rs_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_resonate_get
h_resonate_get:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2rg_s:
	movq	24(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rg0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2rg1
	addq	$1, 24(%rsp)
	jmp	.g2rg_s
.g2rg1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rax
	addq	$40, %rsp
	jmp	g2_dbl
.g2rg0:
	xorl	%eax, %eax
	addq	$40, %rsp
	jmp	g2_dbl

	.globl	h_resonate_couple
h_resonate_couple:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	/* find a */
	movq	$0, 32(%rsp)
	movq	$-1, 40(%rsp)
.g2rc_a:
	movq	32(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rc_af
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movq	32(%rsp), %rax
	movq	%rax, 40(%rsp)
	jmp	.g2rc_af
1:	addq	$1, 32(%rsp)
	jmp	.g2rc_a
.g2rc_af:
	movq	$0, 32(%rsp)
	movq	$-1, 48(%rsp)
.g2rc_b:
	movq	32(%rsp), %r8
	cmpq	g2_resx(%rip), %r8
	jge	.g2rc_bf
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	24(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	movq	32(%rsp), %rax
	movq	%rax, 48(%rsp)
	jmp	.g2rc_bf
1:	addq	$1, 32(%rsp)
	jmp	.g2rc_b
.g2rc_bf:
	cmpq	$-1, 40(%rsp)
	je	.g2rc_bad
	cmpq	$-1, 48(%rsp)
	je	.g2rc_bad
	movq	40(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm0
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm1
	addsd	%xmm1, %xmm0
	movsd	sp_gHalf(%rip), %xmm2
	mulsd	%xmm2, %xmm0
	movq	%xmm0, %rdx
	movq	40(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, 8(%rax)
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_res(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2rc_bad:
	addq	$72, %rsp
	leaq	sp_needstr(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.globl	h_interfere_push
h_interfere_push:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	g2_intfx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2ip_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_intfx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ip_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_interfere_len
h_interfere_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_intfx(%rip), %rdi
	jmp	sp_int

	.globl	h_interfere_resolve
h_interfere_resolve:
	movl	$0, %edi
	call	sp_need
	subq	$40, %rsp
	cmpq	$0, g2_intfx(%rip)
	je	.g2ir_n
	movq	$0, 8(%rsp)
	movq	g2_intf+8(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ir_s:
	movq	24(%rsp), %r8
	cmpq	g2_intfx(%rip), %r8
	jge	.g2ir_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm0
	movsd	16(%rsp), %xmm1
	comisd	%xmm1, %xmm0
	jbe	1f
	movsd	%xmm0, 16(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 8(%rsp)
1:	addq	$1, 24(%rsp)
	jmp	.g2ir_s
.g2ir_d:
	movq	8(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intf(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	addq	$40, %rsp
	jmp	g2_some_str
.g2ir_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_idle_dream
h_idle_dream:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, g2_idle(%rip)
	movq	%rax, %rdi
	jmp	sp_int

	.globl	h_idle_dream_get
h_idle_dream_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_idle(%rip), %rdi
	jmp	sp_int

	.globl	h_time_dilation_set
h_time_dilation_set:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, g2_dil(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_time_dilation_get
h_time_dilation_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_dil(%rip), %rax
	jmp	g2_dbl

	.globl	h_adrenaline_set
h_adrenaline_set:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, g2_adr(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_adrenaline_get
h_adrenaline_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_adr(%rip), %rax
	jmp	g2_dbl

	.globl	h_fractal_set
h_fractal_set:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, g2_frac(%rip)
	movq	%rax, %rdi
	jmp	sp_int

	.globl	h_fractal_get
h_fractal_get:
	movl	$0, %edi
	call	sp_need
	movq	g2_frac(%rip), %rdi
	jmp	sp_int

	.globl	h_attention_fast
h_attention_fast:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	movl	8(%rsp), %eax
	cmpl	$1, %eax
	je	.g2af_i
	cmpl	$3, %eax
	je	.g2af_i
	addq	$56, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2af_i:
	movl	16(%rsp), %eax
	movl	%eax, g2_att(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int

	.globl	h_attention_fast_get
h_attention_fast_get:
	movl	$0, %edi
	call	sp_need
	movl	g2_att(%rip), %edi
	jmp	sp_bool
	.globl	h_parasite_set
h_parasite_set:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2ps_s:
	movq	48(%rsp), %r8
	cmpq	g2_parx(%rip), %r8
	jge	.g2ps_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2ps_u
	addq	$1, 48(%rsp)
	jmp	.g2ps_s
.g2ps_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ps_a:
	cmpq	$31, 48(%rsp)
	jg	.g2ps_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_parx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2ps_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_parasite_trip
h_parasite_trip:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	leaq	32(%rsp), %rdi
	call	sp_gnum
	movq	%xmm0, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2pt_s:
	movq	48(%rsp), %r8
	cmpq	g2_parx(%rip), %r8
	jge	.g2pt0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2pt1
	addq	$1, 48(%rsp)
	jmp	.g2pt_s
.g2pt1:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_par(%rip), %rcx
	addq	%rcx, %rax
	movsd	8(%rax), %xmm1
	movsd	24(%rsp), %xmm0
	xorl	%edi, %edi
	comisd	%xmm1, %xmm0
	jbe	.g2pt_r
	movl	$1, %edi
.g2pt_r:
	addq	$72, %rsp
	jmp	sp_bool
.g2pt0:
	xorl	%edi, %edi
	addq	$72, %rsp
	jmp	sp_bool
	.globl	h_hallucinate_branch
h_hallucinate_branch:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	g2_hallx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2hb_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	$0, 8(%rax)
	addq	$1, g2_hallx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2hb_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_hallucinate_ok
h_hallucinate_ok:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ho_s:
	movq	24(%rsp), %r8
	cmpq	g2_hallx(%rip), %r8
	jge	.g2ho0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2ho1
	addq	$1, 24(%rsp)
	jmp	.g2ho_s
.g2ho1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movl	8(%rax), %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2ho0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_hallucinate_verify
h_hallucinate_verify:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	movl	32(%rsp), %eax
	cmpl	$1, %eax
	je	.g2hv_ok
	cmpl	$3, %eax
	je	.g2hv_ok
	addq	$72, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2hv_ok:
	movl	40(%rsp), %eax
	movl	%eax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2hv_s:
	movq	48(%rsp), %r8
	cmpq	g2_hallx(%rip), %r8
	jge	.g2hv_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2hv_u
	addq	$1, 48(%rsp)
	jmp	.g2hv_s
.g2hv_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_hall(%rip), %rcx
	addq	%rcx, %rax
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
.g2hv_d:
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
	.globl	h_calcify_hit
h_calcify_hit:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ch_s:
	movq	24(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2ch_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2ch_u
	addq	$1, 24(%rsp)
	jmp	.g2ch_s
.g2ch_u:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	addq	$1, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2ch_a:
	cmpq	$31, 24(%rsp)
	jg	.g2ch_f
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	$1, 8(%rax)
	addq	$1, g2_calx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2ch_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_calcify_count
h_calcify_count:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2cc_s:
	movq	24(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2cc0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2cc1
	addq	$1, 24(%rsp)
	jmp	.g2cc_s
.g2cc1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	sp_int
.g2cc0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_calcify_ready
h_calcify_ready:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2cr_s:
	movq	32(%rsp), %r8
	cmpq	g2_calx(%rip), %r8
	jge	.g2cr0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2cr1
	addq	$1, 32(%rsp)
	jmp	.g2cr_s
.g2cr1:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_cal(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rax
	xorl	%edi, %edi
	cmpq	24(%rsp), %rax
	jl	.g2cr_r
	movl	$1, %edi
.g2cr_r:
	addq	$40, %rsp
	jmp	sp_bool
.g2cr0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_lens_push
h_lens_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_lensx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2lp_f
	movslq	%r8d, %rax
	leaq	g2_lens(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_lensx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2lp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_lens_current
h_lens_current:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_lensx(%rip)
	je	1f
	movq	g2_lensx(%rip), %rax
	subq	$1, %rax
	leaq	g2_lens(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none

	.globl	h_lens_pop
h_lens_pop:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_lensx(%rip)
	je	1f
	movq	g2_lensx(%rip), %rax
	subq	$1, %rax
	movq	%rax, g2_lensx(%rip)
	leaq	g2_lens(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_regret_push
h_regret_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_regx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2rp_f
	movslq	%r8d, %rax
	leaq	g2_reg(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_regx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2rp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_regret_len
h_regret_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_regx(%rip), %rdi
	jmp	sp_int

	.globl	h_regret_last
h_regret_last:
	movl	$0, %edi
	call	sp_need
	cmpq	$0, g2_regx(%rip)
	je	1f
	movq	g2_regx(%rip), %rax
	subq	$1, %rax
	leaq	g2_reg(%rip), %rcx
	movq	(%rcx,%rax,8), %rdi
	jmp	g2_some_str
1:	jmp	g2_none
	.globl	h_paradox_set
h_paradox_set:
	movl	$3, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 8(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$2, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	g2_paradox(%rip), %r8
	/* reuse count g2_pdx */
	movq	g2_pdx(%rip), %r8
	cmpq	$15, %r8
	jg	.g2px_f
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	16(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 16(%rax)
	addq	$1, g2_pdx(%rip)
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_int
.g2px_f:
	addq	$56, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_paradox_has
h_paradox_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ph_s:
	movq	24(%rsp), %r8
	cmpq	g2_pdx(%rip), %r8
	jge	.g2ph0
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2ph1
	addq	$1, 24(%rsp)
	jmp	.g2ph_s
.g2ph1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2ph0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_paradox_collapse
h_paradox_collapse:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movl	%eax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2pc_s:
	movq	32(%rsp), %r8
	cmpq	g2_pdx(%rip), %r8
	jge	.g2pc_n
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2pc_h
	addq	$1, 32(%rsp)
	jmp	.g2pc_s
.g2pc_h:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$24, %rax, %rax
	leaq	g2_pd(%rip), %rcx
	addq	%rcx, %rax
	cmpl	$0, 24(%rsp)
	je	.g2pc_a
	movq	16(%rax), %rdi
	jmp	.g2pc_o
.g2pc_a:
	movq	8(%rax), %rdi
.g2pc_o:
	addq	$40, %rsp
	jmp	g2_some_str
.g2pc_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_reflex_arm
h_reflex_arm:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, g2_reflex(%rip)
	movl	$1, g2_reflexon(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int

	.globl	h_reflex_fire
h_reflex_fire:
	movl	$0, %edi
	call	sp_need
	cmpl	$0, g2_reflexon(%rip)
	je	1f
	movq	g2_reflex(%rip), %rdi
	movl	$0, g2_reflexon(%rip)
	jmp	g2_some_str
1:	jmp	g2_none

	.globl	h_reflex_clear
h_reflex_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, g2_reflexon(%rip)
	movq	$0, g2_reflex(%rip)
	movl	$1, %edi
	jmp	sp_int
	.globl	h_scar_share
h_scar_share:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	/* ignore msg; record path */
	movq	g2_scarx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2ss_f
	movslq	%r8d, %rax
	leaq	g2_scars(%rip), %rcx
	movq	16(%rsp), %rdx
	movq	%rdx, (%rcx,%rax,8)
	addq	$1, g2_scarx(%rip)
	addl	$1, sp_scars(%rip)
	movq	16(%rsp), %rdi
	addq	$40, %rsp
	jmp	sp_str
.g2ss_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_scar_has
h_scar_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2shs_s:
	movq	24(%rsp), %r8
	cmpq	g2_scarx(%rip), %r8
	jge	.g2shs0
	leaq	g2_scars(%rip), %rcx
	movq	(%rcx,%r8,8), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2shs1
	addq	$1, 24(%rsp)
	jmp	.g2shs_s
.g2shs1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2shs0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_dream_wall
h_dream_wall:
	movl	$2, %edi
	call	sp_need
	subq	$72, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	leaq	32(%rsp), %rdx
	call	sp_eval
	movl	32(%rsp), %eax
	cmpl	$1, %eax
	je	.g2dw_ok
	cmpl	$3, %eax
	je	.g2dw_ok
	addq	$72, %rsp
	leaq	sp_needint(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.g2dw_ok:
	movl	40(%rsp), %eax
	movl	%eax, 24(%rsp)
	movq	$0, 48(%rsp)
.g2dw_s:
	movq	48(%rsp), %r8
	cmpq	g2_dreamx(%rip), %r8
	jge	.g2dw_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2dw_u
	addq	$1, 48(%rsp)
	jmp	.g2dw_s
.g2dw_u:
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2dw_a:
	cmpq	$31, 48(%rsp)
	jg	.g2dw_f
	movq	48(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movl	24(%rsp), %ecx
	movl	%ecx, 8(%rax)
	addq	$1, g2_dreamx(%rip)
	movl	$1, %edi
	addq	$72, %rsp
	jmp	sp_int
.g2dw_f:
	addq	$72, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_dream_ok
h_dream_ok:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2do_s:
	movq	24(%rsp), %r8
	cmpq	g2_dreamx(%rip), %r8
	jge	.g2do1
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2do_h
	addq	$1, 24(%rsp)
	jmp	.g2do_s
.g2do_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_dream(%rip), %rcx
	addq	%rcx, %rax
	movl	8(%rax), %eax
	xorl	%edi, %edi
	testl	%eax, %eax
	jne	.g2do_r
	movl	$1, %edi
.g2do_r:
	addq	$40, %rsp
	jmp	sp_bool
.g2do1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
	.globl	h_dissent_push
h_dissent_push:
	movl	$1, %edi
	call	sp_need
	subq	$24, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	g2_disx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2dp_f
	movslq	%r8d, %rax
	leaq	g2_dis(%rip), %rcx
	movq	%rdi, (%rcx,%rax,8)
	addq	$1, g2_disx(%rip)
	movl	$1, %edi
	addq	$24, %rsp
	jmp	sp_int
.g2dp_f:
	addq	$24, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_dissent_len
h_dissent_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_disx(%rip), %rdi
	jmp	sp_int

	.globl	h_dissent_quorum
h_dissent_quorum:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	cmpq	$2, g2_disx(%rip)
	jl	1f
	movl	$1, %edi
1:	jmp	sp_bool
	.globl	h_interrupt_push
h_interrupt_push:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 24(%rsp)
	movq	g2_intx(%rip), %r8
	cmpq	$31, %r8
	jg	.g2inp_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_intx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2inp_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_interrupt_len
h_interrupt_len:
	movl	$0, %edi
	call	sp_need
	movq	g2_intx(%rip), %rdi
	jmp	sp_int

	.globl	h_interrupt_pop
h_interrupt_pop:
	movl	$0, %edi
	call	sp_need
	subq	$40, %rsp
	cmpq	$0, g2_intx(%rip)
	je	.g2ipo_n
	movq	$0, 8(%rsp)
	movq	g2_intq(%rip), %rax
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2ipo_s:
	movq	24(%rsp), %r8
	cmpq	g2_intx(%rip), %r8
	jge	.g2ipo_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rax
	cmpq	16(%rsp), %rax
	jle	1f
	movq	%rax, 16(%rsp)
	movq	24(%rsp), %rax
	movq	%rax, 8(%rsp)
1:	addq	$1, 24(%rsp)
	jmp	.g2ipo_s
.g2ipo_d:
	movq	8(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* remove */
	movq	g2_intx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_intx(%rip)
	cmpq	%r8, %r9
	je	.g2ipo_o
	jl	.g2ipo_o
	movslq	%r9d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdx
	movq	8(%rax), %rsi
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_intq(%rip), %rcx
	addq	%rcx, %rax
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
.g2ipo_o:
	movq	32(%rsp), %rdi
	addq	$40, %rsp
	jmp	g2_some_str
.g2ipo_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_proptest_seed
h_proptest_seed:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2prs_s:
	movq	32(%rsp), %r8
	cmpq	g2_prox(%rip), %r8
	jge	.g2prs_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2prs_u
	addq	$1, 32(%rsp)
	jmp	.g2prs_s
.g2prs_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2prs_a:
	cmpq	$31, 32(%rsp)
	jg	.g2prs_f
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_prox(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2prs_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_proptest_count
h_proptest_count:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2prc_s:
	movq	24(%rsp), %r8
	cmpq	g2_prox(%rip), %r8
	jge	.g2prc0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2prc1
	addq	$1, 24(%rsp)
	jmp	.g2prc_s
.g2prc1:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_pro(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	sp_int
.g2prc0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_int
	.globl	h_stream_push
h_stream_push:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 24(%rsp)
	movq	g2_strmx(%rip), %r8
	cmpq	$63, %r8
	jg	.g2stp_f
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_strmx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2stp_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_stream_len
h_stream_len:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	xorl	%eax, %eax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2stl_s:
	movq	32(%rsp), %r8
	cmpq	g2_strmx(%rip), %r8
	jge	.g2stl_d
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	1f
	addq	$1, 24(%rsp)
1:	addq	$1, 32(%rsp)
	jmp	.g2stl_s
.g2stl_d:
	movq	24(%rsp), %rdi
	addq	$40, %rsp
	jmp	sp_int

	.globl	h_stream_take
h_stream_take:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2stt_s:
	movq	24(%rsp), %r8
	cmpq	g2_strmx(%rip), %r8
	jge	.g2stt_n
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2stt_h
	addq	$1, 24(%rsp)
	jmp	.g2stt_s
.g2stt_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	movq	%rdi, 32(%rsp)
	/* shift left from r8 */
.g2stt_mv:
	movq	g2_strmx(%rip), %r9
	subq	$1, %r9
	cmpq	%r9, %r8
	jge	.g2stt_done
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_strm(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rax), %rdx
	movq	24(%rax), %rsi
	movq	%rdx, (%rax)
	movq	%rsi, 8(%rax)
	addq	$1, %r8
	jmp	.g2stt_mv
.g2stt_done:
	movq	g2_strmx(%rip), %r9
	subq	$1, %r9
	movq	%r9, g2_strmx(%rip)
	movq	32(%rsp), %rdi
	addq	$40, %rsp
	jmp	g2_some_int
.g2stt_n:
	addq	$40, %rsp
	jmp	g2_none
	.globl	h_latent_put
h_latent_put:
	movl	$2, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movl	$1, %edi
	call	sp_argi
	movslq	%eax, %rax
	movq	%rax, 24(%rsp)
	movq	$0, 32(%rsp)
.g2lp_s:
	movq	32(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lp_a
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2lp_u
	addq	$1, 32(%rsp)
	jmp	.g2lp_s
.g2lp_u:
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2lp_a:
	cmpq	$31, 32(%rsp)
	jg	.g2lp_f
	movq	32(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	16(%rsp), %rcx
	movq	%rcx, (%rax)
	movq	24(%rsp), %rcx
	movq	%rcx, 8(%rax)
	addq	$1, g2_latx(%rip)
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_int
.g2lp_f:
	addq	$40, %rsp
	leaq	sp_full(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

	.globl	h_latent_has
h_latent_has:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lh_s:
	movq	24(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lh0
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2lh1
	addq	$1, 24(%rsp)
	jmp	.g2lh_s
.g2lh1:
	movl	$1, %edi
	addq	$40, %rsp
	jmp	sp_bool
.g2lh0:
	xorl	%edi, %edi
	addq	$40, %rsp
	jmp	sp_bool

	.globl	h_latent_get
h_latent_get:
	movl	$1, %edi
	call	sp_need
	subq	$40, %rsp
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, 16(%rsp)
	movq	$0, 24(%rsp)
.g2lg_s:
	movq	24(%rsp), %r8
	cmpq	g2_latx(%rip), %r8
	jge	.g2lg_n
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	(%rax), %rdi
	movq	16(%rsp), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.g2lg_h
	addq	$1, 24(%rsp)
	jmp	.g2lg_s
.g2lg_h:
	movq	24(%rsp), %r8
	movslq	%r8d, %rax
	imulq	$16, %rax, %rax
	leaq	g2_lat(%rip), %rcx
	addq	%rcx, %rax
	movq	8(%rax), %rdi
	addq	$40, %rsp
	jmp	g2_some_int
.g2lg_n:
	addq	$40, %rsp
	jmp	g2_none
	.section	.rodata
g2_empty: .string ""
/* name strings for sp_tab (referenced from spine.S) */
	.globl	n_graft_set
n_graft_set: .string "graft_set"
	.globl	n_graft_get
n_graft_get: .string "graft_get"
	.globl	n_forget_after
n_forget_after: .string "forget_after"
	.globl	n_forget_has
n_forget_has: .string "forget_has"
	.globl	n_forget_tick
n_forget_tick: .string "forget_tick"
	.globl	n_resonate_set
n_resonate_set: .string "resonate_set"
	.globl	n_resonate_couple
n_resonate_couple: .string "resonate_couple"
	.globl	n_resonate_get
n_resonate_get: .string "resonate_get"
	.globl	n_interfere_push
n_interfere_push: .string "interfere_push"
	.globl	n_interfere_len
n_interfere_len: .string "interfere_len"
	.globl	n_interfere_resolve
n_interfere_resolve: .string "interfere_resolve"
	.globl	n_idle_dream
n_idle_dream: .string "idle_dream"
	.globl	n_idle_dream_get
n_idle_dream_get: .string "idle_dream_get"
	.globl	n_merge_mind
n_merge_mind: .string "merge_mind"
	.globl	n_merge_minds_has
n_merge_minds_has: .string "merge_minds_has"
	.globl	n_merge_minds_get
n_merge_minds_get: .string "merge_minds_get"
	.globl	n_parasite_set
n_parasite_set: .string "parasite_set"
	.globl	n_parasite_trip
n_parasite_trip: .string "parasite_trip"
	.globl	n_future_promise
n_future_promise: .string "future_promise"
	.globl	n_future_has
n_future_has: .string "future_has"
	.globl	n_future_claim
n_future_claim: .string "future_claim"
	.globl	n_hallucinate_branch
n_hallucinate_branch: .string "hallucinate_branch"
	.globl	n_hallucinate_ok
n_hallucinate_ok: .string "hallucinate_ok"
	.globl	n_hallucinate_verify
n_hallucinate_verify: .string "hallucinate_verify"
	.globl	n_time_dilation_set
n_time_dilation_set: .string "time_dilation_set"
	.globl	n_time_dilation_get
n_time_dilation_get: .string "time_dilation_get"
	.globl	n_devil_advocate
n_devil_advocate: .string "devil_advocate"
	.globl	n_devil_advocate_get
n_devil_advocate_get: .string "devil_advocate_get"
	.globl	n_calcify_hit
n_calcify_hit: .string "calcify_hit"
	.globl	n_calcify_count
n_calcify_count: .string "calcify_count"
	.globl	n_calcify_ready
n_calcify_ready: .string "calcify_ready"
	.globl	n_shape_cast
n_shape_cast: .string "shape_cast"
	.globl	n_shape_of
n_shape_of: .string "shape_of"
	.globl	n_lens_push
n_lens_push: .string "lens_push"
	.globl	n_lens_current
n_lens_current: .string "lens_current"
	.globl	n_lens_pop
n_lens_pop: .string "lens_pop"
	.globl	n_regret_push
n_regret_push: .string "regret_push"
	.globl	n_regret_len
n_regret_len: .string "regret_len"
	.globl	n_regret_last
n_regret_last: .string "regret_last"
	.globl	n_paradox_set
n_paradox_set: .string "paradox_set"
	.globl	n_paradox_has
n_paradox_has: .string "paradox_has"
	.globl	n_paradox_collapse
n_paradox_collapse: .string "paradox_collapse"
	.globl	n_adrenaline_set
n_adrenaline_set: .string "adrenaline_set"
	.globl	n_adrenaline_get
n_adrenaline_get: .string "adrenaline_get"
	.globl	n_fractal_set
n_fractal_set: .string "fractal_set"
	.globl	n_fractal_get
n_fractal_get: .string "fractal_get"
	.globl	n_attention_fast
n_attention_fast: .string "attention_fast"
	.globl	n_attention_fast_get
n_attention_fast_get: .string "attention_fast_get"
	.globl	n_reflex_arm
n_reflex_arm: .string "reflex_arm"
	.globl	n_reflex_fire
n_reflex_fire: .string "reflex_fire"
	.globl	n_reflex_clear
n_reflex_clear: .string "reflex_clear"
	.globl	n_scar_share
n_scar_share: .string "scar_share"
	.globl	n_scar_has
n_scar_has: .string "scar_has"
	.globl	n_dream_wall
n_dream_wall: .string "dream_wall"
	.globl	n_dream_ok
n_dream_ok: .string "dream_ok"
	.globl	n_dissent_push
n_dissent_push: .string "dissent_push"
	.globl	n_dissent_quorum
n_dissent_quorum: .string "dissent_quorum"
	.globl	n_dissent_len
n_dissent_len: .string "dissent_len"
	.globl	n_metabolic_set
n_metabolic_set: .string "metabolic_set"
	.globl	n_metabolic_get
n_metabolic_get: .string "metabolic_get"
	.globl	n_interrupt_push
n_interrupt_push: .string "interrupt_push"
	.globl	n_interrupt_len
n_interrupt_len: .string "interrupt_len"
	.globl	n_interrupt_pop
n_interrupt_pop: .string "interrupt_pop"
	.globl	n_proptest_seed
n_proptest_seed: .string "proptest_seed"
	.globl	n_proptest_count
n_proptest_count: .string "proptest_count"
	.globl	n_schema_put
n_schema_put: .string "schema_put"
	.globl	n_schema_has
n_schema_has: .string "schema_has"
	.globl	n_schema_get
n_schema_get: .string "schema_get"
	.globl	n_locality_set
n_locality_set: .string "locality_set"
	.globl	n_locality_get
n_locality_get: .string "locality_get"
	.globl	n_stream_push
n_stream_push: .string "stream_push"
	.globl	n_stream_len
n_stream_len: .string "stream_len"
	.globl	n_stream_take
n_stream_take: .string "stream_take"
	.globl	n_latent_put
n_latent_put: .string "latent_put"
	.globl	n_latent_has
n_latent_has: .string "latent_has"
	.globl	n_latent_get
n_latent_get: .string "latent_get"

	.bss
	.align 8
g2_graft: .skip 512
g2_graftx: .skip 8
g2_merge: .skip 512
g2_mergex: .skip 8
g2_shape: .skip 512
g2_shapex: .skip 8
g2_schema: .skip 512
g2_schemax: .skip 8
g2_loc: .skip 512
g2_locx: .skip 8
g2_fut: .skip 512
g2_futx: .skip 8
g2_metab: .skip 8
g2_devil: .skip 8
g2_devilon: .skip 4
	.align 8
g2_forget: .skip 512
g2_forgetx: .skip 8
g2_res: .skip 512
g2_resx: .skip 8
g2_intf: .skip 512
g2_intfx: .skip 8
g2_idle: .skip 8
g2_dil: .skip 8
g2_adr: .skip 8
g2_frac: .skip 8
g2_att: .skip 4
	.align 8
g2_par: .skip 512
g2_parx: .skip 8
g2_hall: .skip 512
g2_hallx: .skip 8
g2_cal: .skip 512
g2_calx: .skip 8
g2_lens: .skip 256
g2_lensx: .skip 8
g2_reg: .skip 256
g2_regx: .skip 8
g2_pd: .skip 384
g2_pdx: .skip 8
g2_reflex: .skip 8
g2_reflexon: .skip 4
	.align 8
g2_scars: .skip 256
g2_scarx: .skip 8
g2_dream: .skip 512
g2_dreamx: .skip 8
g2_dis: .skip 256
g2_disx: .skip 8
g2_intq: .skip 512
g2_intx: .skip 8
g2_pro: .skip 512
g2_prox: .skip 8
g2_strm: .skip 1024
g2_strmx: .skip 8
g2_lat: .skip 512
g2_latx: .skip 8
	.section	.note.GNU-stack,"",@progbits
