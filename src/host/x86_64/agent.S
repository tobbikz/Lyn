/* F-AG-08 handshake + F-AG-09 provenance (pure asm).
 * Linked from build_lyn_fs.sh; handlers registered in spine.S sp_tab.
 *
 * Val (40 B): tag(4)+pad(4)+d0(8)+d1(8)+d2(8)+cnt(4)+pad(4)
 * Record (tag 6): d1=marker, d2=fields, cnt=nfields
 * Field (48 B): name_ptr(8) + Val(40)
 * Str val: tag=2, d1=ptr   Int val: tag=1, d0=val
 * Ctor (tag 8): d1=variant_name, d2=payload*, cnt=n
 *
 * Spine dispatch: r15=output Val*, r14=fn_name, r13=args, r12=nargs
 * sp_eval: rdi=idx, rdx=dest_Val*
 */
	.text

/* ═══════════════════════════════════════════════════ helpers ═══════ */

/* ag_rec_field(rdi=fields, esi=nfields, rdx=name) → rax=Val* or 0 */
	.type	ag_rec_field, @function
ag_rec_field:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	subq	$8, %rsp
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rdx, %r13
	xorl	%eax, %eax
.Lrf_lp:
	cmpl	%r12d, %eax
	jge	.Lrf_no
	movl	%eax, (%rsp)
	movslq	%eax, %rcx
	imulq	$48, %rcx, %rcx
	movq	(%rbx,%rcx), %rdi
	movq	%r13, %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lrf_yes
	movl	(%rsp), %eax
	addl	$1, %eax
	jmp	.Lrf_lp
.Lrf_yes:
	movl	(%rsp), %eax
	movslq	%eax, %rcx
	imulq	$48, %rcx, %rcx
	leaq	8(%rbx,%rcx), %rax
	jmp	.Lrf_out
.Lrf_no:
	xorl	%eax, %eax
.Lrf_out:
	addq	$8, %rsp
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* is the value rdi a record rsi? > ZF. The others are kept but rax rcx rdx */
	.type	ag_is, @function
ag_is:
	cmpl	$6, (%rdi)
	jne	9f
	movq	16(%rdi), %rdi
1:	movzbl	(%rdi), %eax
	cmpb	(%rsi), %al
	jne	9f
	incq	%rdi
	incq	%rsi
	testb	%al, %al
	jne	1b
9:	ret

/* ag_field_str(rdi=Val*) → rax=char* */
	.type	ag_field_str, @function
ag_field_str:
	testq	%rdi, %rdi			/* it has no such field */
	je	1f
	cmpl	$2, (%rdi)
	jne	1f
	movq	16(%rdi), %rax
	ret
1:	leaq	ag_empty(%rip), %rax
	ret

/* ag_field_int(rdi=Val*) → rax=i64 */
	.type	ag_field_int, @function
ag_field_int:
	testq	%rdi, %rdi
	je	1f
	cmpl	$1, (%rdi)
	jne	1f
	movq	8(%rdi), %rax
	ret
1:	xorl	%eax, %eax
	ret

/* ag_fnv1a(rdi=cstr) → rax=u64 */
	.type	ag_fnv1a, @function
ag_fnv1a:
	movabsq	$0xcbf29ce484222325, %rax
	movabsq	$0x100000001b3, %rcx
1:	movzbl	(%rdi), %edx
	testb	%dl, %dl
	je	2f
	xorq	%rdx, %rax
	imulq	%rcx, %rax
	addq	$1, %rdi
	jmp	1b
2:	ret

/* ag_json_str(rdi=json, rsi=needle like "\"key\":\"") → rax=arena str */
	.type	ag_json_str, @function
ag_json_str:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	movq	%rsi, %rbx
	call	strstr@PLT
	testq	%rax, %rax
	je	.Ljs_e
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	strlen@PLT
	addq	%rax, %r12
	movq	%r12, %rdi
	movl	$34, %esi
	call	strchr@PLT
	testq	%rax, %rax
	je	.Ljs_e
	movq	%rax, %r13
	subq	%r12, %r13
	leaq	1(%r13), %rdi
	call	al_aalloc
	movq	%rax, %rbx
	movq	%rbx, %rdi
	movq	%r12, %rsi
	movq	%r13, %rdx
	call	memcpy@PLT
	movb	$0, (%rbx,%r13)
	movq	%rbx, %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret
.Ljs_e:
	leaq	ag_empty(%rip), %rax
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ag_json_int(rdi=json, rsi=needle like "\"step\":") → rax=i64 */
	.type	ag_json_int, @function
ag_json_int:
	pushq	%rbx
	pushq	%r12
	subq	$8, %rsp
	movq	%rsi, %rbx
	call	strstr@PLT
	testq	%rax, %rax
	je	1f
	movq	%rax, %r12
	movq	%rbx, %rdi
	call	strlen@PLT
	addq	%rax, %r12
	movq	%r12, %rdi
	call	atoi@PLT
	movslq	%eax, %rax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret
1:	xorl	%eax, %eax
	addq	$8, %rsp
	popq	%r12
	popq	%rbx
	ret

/* ag_split_comma(rdi=str, rsi=out[]) → eax=count.  Modifies str. */
	.type	ag_split_comma, @function
ag_split_comma:
	xorl	%eax, %eax
	cmpb	$0, (%rdi)
	je	2f
	movq	%rdi, (%rsi)
	movl	$1, %eax
1:	movzbl	(%rdi), %ecx
	testb	%cl, %cl
	je	2f
	cmpb	$44, %cl
	jne	3f
	movb	$0, (%rdi)
	addq	$1, %rdi
	cmpb	$0, (%rdi)
	je	2f
	movslq	%eax, %rcx
	movq	%rdi, (%rsi,%rcx,8)
	addl	$1, %eax
	jmp	1b
3:	addq	$1, %rdi
	jmp	1b
2:	ret

/* ag_cap_intersect(rdi=caps_a, rsi=caps_b) → rax=arena str or 0 */
	.type	ag_cap_intersect, @function
ag_cap_intersect:
	pushq	%rbx
	pushq	%r12
	pushq	%r13
	pushq	%r14
	pushq	%rbp
	subq	$416, %rsp
	/*  0:arr_a[16]  128:arr_b[16]  256:res[16]  384:na  388:nb  392:nres  396:scratch */
	movq	%rsi, %r12
	call	al_astr
	movq	%rax, %rbx
	movq	%r12, %rdi
	call	al_astr
	movq	%rax, %r12
	movq	%rbx, %rdi
	leaq	(%rsp), %rsi
	call	ag_split_comma
	movl	%eax, 384(%rsp)
	movq	%r12, %rdi
	leaq	128(%rsp), %rsi
	call	ag_split_comma
	movl	%eax, 388(%rsp)
	xorl	%ebp, %ebp
	xorl	%r14d, %r14d
.Lci_a:
	cmpl	384(%rsp), %r14d
	jge	.Lci_sort
	movslq	%r14d, %rax
	movq	(%rsp,%rax,8), %r13
	xorl	%ecx, %ecx
.Lci_b:
	cmpl	388(%rsp), %ecx
	jge	.Lci_nx
	movl	%ecx, 396(%rsp)
	movslq	%ecx, %rax
	movq	128(%rsp,%rax,8), %rsi
	movq	%r13, %rdi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lci_m
	movl	396(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Lci_b
.Lci_m:
	movslq	%ebp, %rax
	movq	%r13, 256(%rsp,%rax,8)
	addl	$1, %ebp
.Lci_nx:
	addl	$1, %r14d
	jmp	.Lci_a
.Lci_sort:
	testl	%ebp, %ebp
	je	.Lci_emp
.Lci_pass:
	xorl	%r14d, %r14d
	xorl	%ecx, %ecx
.Lci_cmp:
	leal	1(%ecx), %edx
	cmpl	%ebp, %edx
	jge	.Lci_pend
	movl	%ecx, 396(%rsp)
	movslq	%ecx, %rax
	movq	256(%rsp,%rax,8), %rdi
	movslq	%edx, %rax
	movq	256(%rsp,%rax,8), %rsi
	call	strcmp@PLT
	movl	396(%rsp), %ecx
	leal	1(%ecx), %edx
	testl	%eax, %eax
	jle	.Lci_nosw
	movslq	%ecx, %rax
	movq	256(%rsp,%rax,8), %rdi
	movslq	%edx, %rax
	movq	256(%rsp,%rax,8), %rsi
	movslq	%ecx, %rax
	movq	%rsi, 256(%rsp,%rax,8)
	movslq	%edx, %rax
	movq	%rdi, 256(%rsp,%rax,8)
	movl	$1, %r14d
.Lci_nosw:
	addl	$1, %ecx
	jmp	.Lci_cmp
.Lci_pend:
	testl	%r14d, %r14d
	jne	.Lci_pass
	movl	$256, %edi
	call	al_aalloc
	movq	%rax, %rbx
	movb	$0, (%rbx)
	xorl	%ecx, %ecx
.Lci_j:
	cmpl	%ebp, %ecx
	jge	.Lci_jd
	testl	%ecx, %ecx
	je	.Lci_jnc
	movq	%rbx, %rdi
	leaq	ag_comma(%rip), %rsi
	movl	%ecx, 396(%rsp)
	call	strcat@PLT
	movl	396(%rsp), %ecx
.Lci_jnc:
	movslq	%ecx, %rax
	movq	256(%rsp,%rax,8), %rsi
	movq	%rbx, %rdi
	movl	%ecx, 396(%rsp)
	call	strcat@PLT
	movl	396(%rsp), %ecx
	addl	$1, %ecx
	jmp	.Lci_j
.Lci_jd:
	movq	%rbx, %rdi
	call	al_astr
	jmp	.Lci_ret
.Lci_emp:
	xorl	%eax, %eax
.Lci_ret:
	addq	$416, %rsp
	popq	%rbp
	popq	%r14
	popq	%r13
	popq	%r12
	popq	%rbx
	ret

/* ag_pv_hash_str(rdi=fields, esi=nfields) → rax=arena decimal hash string */
	.type	ag_pv_hash_str, @function
ag_pv_hash_str:
	pushq	%rbx
	pushq	%r12
	subq	$88, %rsp
	/* 0:va7(parent) 8:va8(step) 16:src 24:agt 32:rsn 40:par 48:step 56:buf 64:hash 72:dbuf */
	movq	%rdi, %rbx
	movl	%esi, %r12d
	movq	%rbx, %rdi
	movl	%r12d, %esi
	leaq	ag_f_source(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 16(%rsp)
	movq	%rbx, %rdi
	movl	%r12d, %esi
	leaq	ag_f_agent(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 24(%rsp)
	movq	%rbx, %rdi
	movl	%r12d, %esi
	leaq	ag_f_reason(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 32(%rsp)
	movq	%rbx, %rdi
	movl	%r12d, %esi
	leaq	ag_f_parent(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 40(%rsp)
	movq	%rbx, %rdi
	movl	%r12d, %esi
	leaq	ag_f_step(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_int
	movq	%rax, 48(%rsp)
	movl	$256, %edi
	call	al_aalloc
	movq	%rax, 56(%rsp)
	/* variadic stack args */
	movq	40(%rsp), %rax
	movq	%rax, (%rsp)
	movq	48(%rsp), %rax
	movq	%rax, 8(%rsp)
	/* snprintf(buf, 256, fmt, src, agt, rsn, par, step) */
	movq	56(%rsp), %rdi
	movl	$256, %esi
	leaq	ag_ph_fmt(%rip), %rdx
	movq	16(%rsp), %rcx
	movq	24(%rsp), %r8
	movq	32(%rsp), %r9
	xorl	%eax, %eax
	call	al_snprintf
	movq	56(%rsp), %rdi
	call	ag_fnv1a
	movq	%rax, 64(%rsp)
	movl	$24, %edi
	call	al_aalloc
	movq	%rax, 72(%rsp)
	movq	72(%rsp), %rdi
	movl	$24, %esi
	leaq	ag_llu_fmt(%rip), %rdx
	movq	64(%rsp), %rcx
	xorl	%eax, %eax
	call	al_snprintf
	movq	72(%rsp), %rdi
	call	al_astr
	addq	$88, %rsp
	popq	%r12
	popq	%rbx
	ret

/* ag_hs_fill(rdi=fields_buf, rsi=ptrs[6] {phase,from,to,caps,nonce,note}) — leaf filler */
	.type	ag_hs_fill, @function
ag_hs_fill:
	/* field 0: phase — 48 bytes at offset 0 */
	leaq	ag_f_phase(%rip), %rax
	movq	%rax, 0(%rdi)
	movq	$2, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	0(%rsi), %rax
	movq	%rax, 24(%rdi)
	movq	$0, 32(%rdi)
	movq	$0, 40(%rdi)
	/* field 1: from */
	leaq	ag_f_from(%rip), %rax
	movq	%rax, 48(%rdi)
	movq	$2, 56(%rdi)
	movq	$0, 64(%rdi)
	movq	8(%rsi), %rax
	movq	%rax, 72(%rdi)
	movq	$0, 80(%rdi)
	movq	$0, 88(%rdi)
	/* field 2: to */
	leaq	ag_f_to(%rip), %rax
	movq	%rax, 96(%rdi)
	movq	$2, 104(%rdi)
	movq	$0, 112(%rdi)
	movq	16(%rsi), %rax
	movq	%rax, 120(%rdi)
	movq	$0, 128(%rdi)
	movq	$0, 136(%rdi)
	/* field 3: caps */
	leaq	ag_f_caps(%rip), %rax
	movq	%rax, 144(%rdi)
	movq	$2, 152(%rdi)
	movq	$0, 160(%rdi)
	movq	24(%rsi), %rax
	movq	%rax, 168(%rdi)
	movq	$0, 176(%rdi)
	movq	$0, 184(%rdi)
	/* field 4: nonce */
	leaq	ag_f_nonce(%rip), %rax
	movq	%rax, 192(%rdi)
	movq	$2, 200(%rdi)
	movq	$0, 208(%rdi)
	movq	32(%rsi), %rax
	movq	%rax, 216(%rdi)
	movq	$0, 224(%rdi)
	movq	$0, 232(%rdi)
	/* field 5: note */
	leaq	ag_f_note(%rip), %rax
	movq	%rax, 240(%rdi)
	movq	$2, 248(%rdi)
	movq	$0, 256(%rdi)
	movq	40(%rsi), %rax
	movq	%rax, 264(%rdi)
	movq	$0, 272(%rdi)
	movq	$0, 280(%rdi)
	ret

/* ag_hs_rec(rdi=fields_buf) — write Handshake record header to *r15 */
	.type	ag_hs_rec, @function
ag_hs_rec:
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	ag_m_hs(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%rdi, 24(%r15)
	movl	$6, 32(%r15)
	ret

/* ag_hs_get — extract Str field from record kept in rbx/ebp.
 * rdx=name on entry.  rax=char* on exit. */
	.type	ag_hs_get, @function
ag_hs_get:
	movq	%rbx, %rdi
	movl	%ebp, %esi
	call	ag_rec_field
	testq	%rax, %rax
	je	1f
	movq	%rax, %rdi
	jmp	ag_field_str
1:	leaq	ag_empty(%rip), %rax
	ret

/* ═══════════════════════════════════════════════════════════════════
 * F-AG-08  HANDSHAKE handlers
 * ═══════════════════════════════════════════════════════════════════ */

/* handshake_hello(from, caps) → Handshake record */
	.globl	h_hs_hello
	.type	h_hs_hello, @function
h_hs_hello:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$48, %rsp
	/* 0-47: 6-string pointer array */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rbx		/* from */
	movl	$1, %edi
	call	sp_args
	movq	%rax, %rbp		/* caps */
	leaq	ag_s_hello(%rip), %rax
	movq	%rax, (%rsp)		/* [0] phase = "hello" */
	movq	%rbx, 8(%rsp)		/* [1] from */
	leaq	ag_empty(%rip), %rax
	movq	%rax, 16(%rsp)		/* [2] to = "" */
	movq	%rbp, 24(%rsp)		/* [3] caps */
	leaq	ag_empty(%rip), %rax
	movq	%rax, 32(%rsp)		/* [4] nonce = "" */
	movq	%rax, 40(%rsp)		/* [5] note = "" */
	movl	$288, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	leaq	(%rsp), %rsi
	call	ag_hs_fill
	movq	%r14, %rdi
	call	ag_hs_rec
	addq	$48, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
	.size	h_hs_hello, .-h_hs_hello

/* handshake_ack(hs, to) → Handshake{phase:"ack"} */
	.globl	h_hs_ack
	.type	h_hs_ack, @function
h_hs_ack:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$128, %rsp
	/* 0-39:val  48:to  56:from  64:caps  72:nonce  80-127:6str */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	call	sp_args
	movq	%rax, 48(%rsp)		/* to */
	leaq	(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Lak_bad
	movq	24(%rsp), %rbx		/* d2=fields */
	movl	32(%rsp), %ebp		/* cnt */
	leaq	ag_f_from(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 56(%rsp)
	leaq	ag_f_caps(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 64(%rsp)
	leaq	ag_f_nonce(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 72(%rsp)
	leaq	ag_s_ack(%rip), %rax
	movq	%rax, 80(%rsp)		/* phase */
	movq	56(%rsp), %rax
	movq	%rax, 88(%rsp)		/* from */
	movq	48(%rsp), %rax
	movq	%rax, 96(%rsp)		/* to */
	movq	64(%rsp), %rax
	movq	%rax, 104(%rsp)		/* caps */
	movq	72(%rsp), %rax
	movq	%rax, 112(%rsp)		/* nonce */
	leaq	ag_empty(%rip), %rax
	movq	%rax, 120(%rsp)		/* note */
	movl	$288, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	leaq	80(%rsp), %rsi
	call	ag_hs_fill
	movq	%r14, %rdi
	call	ag_hs_rec
	addq	$128, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
.Lak_bad:
	leaq	ag_e_needhs(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	h_hs_ack, .-h_hs_ack

/* handshake_nack(hs, reason) → Handshake{phase:"nack", note:reason} */
	.globl	h_hs_nack
	.type	h_hs_nack, @function
h_hs_nack:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$128, %rsp
	/* 0-39:val  48:reason  56:from  64:caps  72:nonce  80-127:6str */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	call	sp_args
	movq	%rax, 48(%rsp)		/* reason */
	leaq	(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Lnk_bad
	movq	24(%rsp), %rbx
	movl	32(%rsp), %ebp
	leaq	ag_f_from(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 56(%rsp)
	leaq	ag_f_caps(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 64(%rsp)
	leaq	ag_f_nonce(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 72(%rsp)
	leaq	ag_s_nack(%rip), %rax
	movq	%rax, 80(%rsp)		/* phase = "nack" */
	movq	56(%rsp), %rax
	movq	%rax, 88(%rsp)		/* from */
	leaq	ag_empty(%rip), %rax
	movq	%rax, 96(%rsp)		/* to = "" */
	movq	64(%rsp), %rax
	movq	%rax, 104(%rsp)		/* caps */
	movq	72(%rsp), %rax
	movq	%rax, 112(%rsp)		/* nonce */
	movq	48(%rsp), %rax
	movq	%rax, 120(%rsp)		/* note = reason */
	movl	$288, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	leaq	80(%rsp), %rsi
	call	ag_hs_fill
	movq	%r14, %rdi
	call	ag_hs_rec
	addq	$128, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
.Lnk_bad:
	leaq	ag_e_needhs(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	h_hs_nack, .-h_hs_nack

/* handshake_ok(val) → Bool: is a Handshake record? */
	.globl	h_hs_ok
	.type	h_hs_ok, @function
h_hs_ok:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	/* 8-47: Val (40B) */
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	cmpl	$6, 8(%rsp)
	jne	.Lok_no
	movq	24(%rsp), %rdi		/* d1=marker */
	leaq	ag_m_hs(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Lok_no
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lok_no:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool
	.size	h_hs_ok, .-h_hs_ok

/* handshake_done(val) → Bool: is Handshake with phase=="ack"? */
	.globl	h_hs_done
	.type	h_hs_done, @function
h_hs_done:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Ldn_no
	movq	32(%rsp), %rdi		/* d2=fields */
	movl	40(%rsp), %esi		/* cnt */
	leaq	ag_f_phase(%rip), %rdx
	call	ag_rec_field
	testq	%rax, %rax
	je	.Ldn_no
	cmpl	$2, (%rax)
	jne	.Ldn_no
	movq	16(%rax), %rdi		/* d1=string */
	leaq	ag_s_ack(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	jne	.Ldn_no
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Ldn_no:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool
	.size	h_hs_done, .-h_hs_done

/* handshake_wire(hs) → Str: JSON serialisation */
	.globl	h_hs_wire
	.type	h_hs_wire, @function
h_hs_wire:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$144, %rsp
	/* 0-23:variadic  24-63:val  72:phase 80:from 88:to 96:caps 104:nonce 112:note 120:buf */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	24(%rsp), %rdx
	call	sp_eval
	leaq	24(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Lwi_bad
	movq	48(%rsp), %rbx		/* d2=fields */
	movl	56(%rsp), %ebp		/* cnt */
	leaq	ag_f_phase(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 72(%rsp)
	leaq	ag_f_from(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 80(%rsp)
	leaq	ag_f_to(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 88(%rsp)
	leaq	ag_f_caps(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 96(%rsp)
	leaq	ag_f_nonce(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 104(%rsp)
	leaq	ag_f_note(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 112(%rsp)
	movl	$512, %edi
	call	al_aalloc
	movq	%rax, 120(%rsp)
	/* variadic: caps, nonce, note */
	movq	96(%rsp), %rax
	movq	%rax, (%rsp)
	movq	104(%rsp), %rax
	movq	%rax, 8(%rsp)
	movq	112(%rsp), %rax
	movq	%rax, 16(%rsp)
	movq	120(%rsp), %rdi
	movl	$512, %esi
	leaq	ag_hw_fmt(%rip), %rdx
	movq	72(%rsp), %rcx		/* phase */
	movq	80(%rsp), %r8		/* from */
	movq	88(%rsp), %r9		/* to */
	xorl	%eax, %eax
	call	al_snprintf
	movq	120(%rsp), %rdi		/* arena-allocated buf */
	addq	$144, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	jmp	sp_str
.Lwi_bad:
	leaq	ag_e_needhs(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	h_hs_wire, .-h_hs_wire

/* handshake_parse(json_str) → Handshake record */
	.globl	h_hs_parse
	.type	h_hs_parse, @function
h_hs_parse:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$48, %rsp
	/* 0-47: 6-string ptrs */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, %rbx
	movq	%rbx, %rdi
	leaq	ag_j_phase(%rip), %rsi
	call	ag_json_str
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_from(%rip), %rsi
	call	ag_json_str
	movq	%rax, 8(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_to(%rip), %rsi
	call	ag_json_str
	movq	%rax, 16(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_caps(%rip), %rsi
	call	ag_json_str
	movq	%rax, 24(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_nonce(%rip), %rsi
	call	ag_json_str
	movq	%rax, 32(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_note(%rip), %rsi
	call	ag_json_str
	movq	%rax, 40(%rsp)
	movl	$288, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	leaq	(%rsp), %rsi
	call	ag_hs_fill
	movq	%r14, %rdi
	call	ag_hs_rec
	addq	$48, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
	.size	h_hs_parse, .-h_hs_parse

/* handshake_negotiate(a, b) → Option<Handshake>: Some(ack) or None */
	.globl	h_hs_neg
	.type	h_hs_neg, @function
h_hs_neg:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$208, %rsp
	/* 0-39:valA  48-87:valB  88:a.caps 96:b.caps 104:a.from 112:b.from
	   120:isect  128-175:6str  176+:scratch */
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	movl	$1, %edi
	leaq	48(%rsp), %rdx
	call	sp_eval
	leaq	(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Lng_none
	leaq	48(%rsp), %rdi
	leaq	ag_m_hs(%rip), %rsi
	call	ag_is
	jne	.Lng_none
	/* extract a.caps, a.from */
	movq	24(%rsp), %rbx
	movl	32(%rsp), %ebp
	leaq	ag_f_caps(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 88(%rsp)
	leaq	ag_f_from(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 104(%rsp)
	/* extract b.caps, b.from */
	movq	72(%rsp), %rbx
	movl	80(%rsp), %ebp
	leaq	ag_f_caps(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 96(%rsp)
	leaq	ag_f_from(%rip), %rdx
	call	ag_hs_get
	movq	%rax, 112(%rsp)
	/* intersect caps */
	movq	88(%rsp), %rdi
	movq	96(%rsp), %rsi
	call	ag_cap_intersect
	testq	%rax, %rax
	je	.Lng_none
	cmpb	$0, (%rax)
	je	.Lng_none
	movq	%rax, 120(%rsp)
	/* build ack record — 6-string array at 128 */
	leaq	ag_s_ack(%rip), %rax
	movq	%rax, 128(%rsp)		/* phase = "ack" */
	movq	104(%rsp), %rax
	movq	%rax, 136(%rsp)		/* from = a.from */
	movq	112(%rsp), %rax
	movq	%rax, 144(%rsp)		/* to = b.from */
	movq	120(%rsp), %rax
	movq	%rax, 152(%rsp)		/* caps = isect */
	leaq	ag_empty(%rip), %rax
	movq	%rax, 160(%rsp)		/* nonce = "" */
	movq	%rax, 168(%rsp)		/* note = "" */
	movl	$288, %edi
	call	al_aalloc
	movq	%rax, %r14		/* fields buf */
	movq	%r14, %rdi
	leaq	128(%rsp), %rsi
	call	ag_hs_fill
	/* alloc payload Val (40 B) for the record inside Some */
	movl	$40, %edi
	call	al_aalloc
	movq	%rax, %rbx		/* payload Val* */
	movl	$6, (%rbx)
	movl	$0, 4(%rbx)
	movq	$0, 8(%rbx)
	leaq	ag_m_hs(%rip), %rax
	movq	%rax, 16(%rbx)
	movq	%r14, 24(%rbx)
	movl	$6, 32(%rbx)
	movl	$0, 36(%rbx)
	/* write Some(record) to r15 */
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	ag_s_some(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%rbx, 24(%r15)
	movl	$1, 32(%r15)
	addq	$208, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
.Lng_none:
	movl	$8, (%r15)
	movq	$0, 8(%r15)
	leaq	ag_s_none(%rip), %rax
	movq	%rax, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	addq	$208, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
	.size	h_hs_neg, .-h_hs_neg


/* ═══════════════════════════════════════════════════════════════════
 * F-AG-09  PROVENANCE handlers
 * ═══════════════════════════════════════════════════════════════════ */

/* ag_pv_rec(rdi=fields_buf) — write Provenance record header to *r15 */
	.type	ag_pv_rec, @function
ag_pv_rec:
	movl	$6, (%r15)
	movq	$0, 8(%r15)
	leaq	ag_m_pv(%rip), %rax
	movq	%rax, 16(%r15)
	movq	%rdi, 24(%r15)
	movl	$5, 32(%r15)
	ret

/* ag_pv_fill — write 5 provenance fields into fields_buf.
 * rdi=buf, rsi=src, rdx=agt, rcx=rsn, r8=par, r9=step(int) */
	.type	ag_pv_fill, @function
ag_pv_fill:
	/* field 0: source (Str) */
	leaq	ag_f_source(%rip), %rax
	movq	%rax, 0(%rdi)
	movq	$2, 8(%rdi)
	movq	$0, 16(%rdi)
	movq	%rsi, 24(%rdi)
	movq	$0, 32(%rdi)
	movq	$0, 40(%rdi)
	/* field 1: agent (Str) */
	leaq	ag_f_agent(%rip), %rax
	movq	%rax, 48(%rdi)
	movq	$2, 56(%rdi)
	movq	$0, 64(%rdi)
	movq	%rdx, 72(%rdi)
	movq	$0, 80(%rdi)
	movq	$0, 88(%rdi)
	/* field 2: reason (Str) */
	leaq	ag_f_reason(%rip), %rax
	movq	%rax, 96(%rdi)
	movq	$2, 104(%rdi)
	movq	$0, 112(%rdi)
	movq	%rcx, 120(%rdi)
	movq	$0, 128(%rdi)
	movq	$0, 136(%rdi)
	/* field 3: parent (Str) */
	leaq	ag_f_parent(%rip), %rax
	movq	%rax, 144(%rdi)
	movq	$2, 152(%rdi)
	movq	$0, 160(%rdi)
	movq	%r8, 168(%rdi)
	movq	$0, 176(%rdi)
	movq	$0, 184(%rdi)
	/* field 4: step (Int) */
	leaq	ag_f_step(%rip), %rax
	movq	%rax, 192(%rdi)
	movq	$1, 200(%rdi)
	movq	%r9, 208(%rdi)
	movq	$0, 216(%rdi)
	movq	$0, 224(%rdi)
	movq	$0, 232(%rdi)
	ret

/* provenance(source, agent, reason, parent, step) → Provenance record */
	.globl	h_pv_new
	.type	h_pv_new, @function
h_pv_new:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$48, %rsp
	/* 0:src 8:agt 16:rsn 24:par 32:step 40:pad */
	movl	$5, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, (%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, 8(%rsp)
	movl	$2, %edi
	call	sp_args
	movq	%rax, 16(%rsp)
	movl	$3, %edi
	call	sp_args
	movq	%rax, 24(%rsp)
	movl	$4, %edi
	call	sp_argi
	movq	%rax, 32(%rsp)
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	movq	16(%rsp), %rcx
	movq	24(%rsp), %r8
	movq	32(%rsp), %r9
	call	ag_pv_fill
	movq	%r14, %rdi
	call	ag_pv_rec
	addq	$48, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
	.size	h_pv_new, .-h_pv_new

/* provenance_ok(val) → Bool: is Provenance with non-empty source? */
	.globl	h_pv_ok
	.type	h_pv_ok, @function
h_pv_ok:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	leaq	ag_m_pv(%rip), %rsi
	call	ag_is
	jne	.Lpok_no
	movq	32(%rsp), %rdi		/* d2=fields */
	movl	40(%rsp), %esi		/* cnt */
	leaq	ag_f_source(%rip), %rdx
	call	ag_rec_field
	testq	%rax, %rax
	je	.Lpok_no
	cmpl	$2, (%rax)
	jne	.Lpok_no
	movq	16(%rax), %rdi
	cmpb	$0, (%rdi)
	je	.Lpok_no
	movl	$1, %edi
	addq	$56, %rsp
	jmp	sp_bool
.Lpok_no:
	xorl	%edi, %edi
	addq	$56, %rsp
	jmp	sp_bool
	.size	h_pv_ok, .-h_pv_ok

/* provenance_hash(pv) → Str: FNV-1a hash as decimal string */
	.globl	h_pv_hash
	.type	h_pv_hash, @function
h_pv_hash:
	movl	$1, %edi
	call	sp_need
	subq	$56, %rsp
	xorl	%edi, %edi
	leaq	8(%rsp), %rdx
	call	sp_eval
	leaq	8(%rsp), %rdi
	leaq	ag_m_pv(%rip), %rsi
	call	ag_is
	jne	.Lph_bad
	movq	32(%rsp), %rdi		/* d2=fields */
	movl	40(%rsp), %esi		/* cnt */
	addq	$56, %rsp
	jmp	.Lph_tail
.Lph_bad:
	addq	$56, %rsp
	leaq	ag_e_needpv(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lph_tail:
	call	ag_pv_hash_str
	movq	%rax, %rdi
	jmp	sp_str
	.size	h_pv_hash, .-h_pv_hash

/* provenance_extend(pv, source, agent, reason) → Provenance (step+1, parent=hash) */
	.globl	h_pv_extend
	.type	h_pv_extend, @function
h_pv_extend:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$96, %rsp
	/* 0-39:val  48:src 56:agt 64:rsn 72:step 80:hash 88:pad */
	movl	$4, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	(%rsp), %rdx
	call	sp_eval
	leaq	(%rsp), %rdi
	leaq	ag_m_pv(%rip), %rsi
	call	ag_is
	jne	.Lpe_bad
	movl	$1, %edi
	call	sp_args
	movq	%rax, 48(%rsp)
	movl	$2, %edi
	call	sp_args
	movq	%rax, 56(%rsp)
	movl	$3, %edi
	call	sp_args
	movq	%rax, 64(%rsp)
	/* get old step */
	movq	24(%rsp), %rdi		/* d2=fields */
	movl	32(%rsp), %esi		/* cnt */
	leaq	ag_f_step(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_int
	addq	$1, %rax
	movq	%rax, 72(%rsp)
	/* hash parent */
	movq	24(%rsp), %rdi
	movl	32(%rsp), %esi
	call	ag_pv_hash_str
	movq	%rax, 80(%rsp)
	/* build child */
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	movq	48(%rsp), %rsi
	movq	56(%rsp), %rdx
	movq	64(%rsp), %rcx
	movq	80(%rsp), %r8
	movq	72(%rsp), %r9
	call	ag_pv_fill
	movq	%r14, %rdi
	call	ag_pv_rec
	addq	$96, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
.Lpe_bad:
	leaq	ag_e_needpv(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	h_pv_extend, .-h_pv_extend

/* provenance_wire(pv) → Str: JSON serialisation */
	.globl	h_pv_wire
	.type	h_pv_wire, @function
h_pv_wire:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$128, %rsp
	/* 0-15:variadic  16-55:val  64:src 72:agt 80:rsn 88:par 96:step 104:buf */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	leaq	16(%rsp), %rdx
	call	sp_eval
	leaq	16(%rsp), %rdi
	leaq	ag_m_pv(%rip), %rsi
	call	ag_is
	jne	.Lpw_bad
	movq	40(%rsp), %rbx		/* d2=fields */
	movl	48(%rsp), %ebp		/* cnt */
	movq	%rbx, %rdi
	movl	%ebp, %esi
	leaq	ag_f_source(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 64(%rsp)
	movq	%rbx, %rdi
	movl	%ebp, %esi
	leaq	ag_f_agent(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 72(%rsp)
	movq	%rbx, %rdi
	movl	%ebp, %esi
	leaq	ag_f_reason(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 80(%rsp)
	movq	%rbx, %rdi
	movl	%ebp, %esi
	leaq	ag_f_parent(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_str
	movq	%rax, 88(%rsp)
	movq	%rbx, %rdi
	movl	%ebp, %esi
	leaq	ag_f_step(%rip), %rdx
	call	ag_rec_field
	movq	%rax, %rdi
	call	ag_field_int
	movq	%rax, 96(%rsp)
	movl	$512, %edi
	call	al_aalloc
	movq	%rax, 104(%rsp)
	/* variadic: parent, step */
	movq	88(%rsp), %rax
	movq	%rax, (%rsp)
	movq	96(%rsp), %rax
	movq	%rax, 8(%rsp)
	movq	104(%rsp), %rdi
	movl	$512, %esi
	leaq	ag_pv_wfmt(%rip), %rdx
	movq	64(%rsp), %rcx
	movq	72(%rsp), %r8
	movq	80(%rsp), %r9
	xorl	%eax, %eax
	call	al_snprintf
	movq	104(%rsp), %rdi
	addq	$128, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	jmp	sp_str
.Lpw_bad:
	leaq	ag_e_needpv(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	h_pv_wire, .-h_pv_wire

/* provenance_parse(json_str) → Provenance record */
	.globl	h_pv_parse
	.type	h_pv_parse, @function
h_pv_parse:
	pushq	%rbx
	pushq	%rbp
	pushq	%r14
	subq	$48, %rsp
	/* 0:src 8:agt 16:rsn 24:par 32:step 40:pad */
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	movq	%rax, %rdi
	call	al_astr
	movq	%rax, %rbx
	movq	%rbx, %rdi
	leaq	ag_j_source(%rip), %rsi
	call	ag_json_str
	movq	%rax, (%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_agent(%rip), %rsi
	call	ag_json_str
	movq	%rax, 8(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_reason(%rip), %rsi
	call	ag_json_str
	movq	%rax, 16(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_parent(%rip), %rsi
	call	ag_json_str
	movq	%rax, 24(%rsp)
	movq	%rbx, %rdi
	leaq	ag_j_step(%rip), %rsi
	call	ag_json_int
	movq	%rax, 32(%rsp)
	movl	$240, %edi
	call	al_aalloc
	movq	%rax, %r14
	movq	%r14, %rdi
	movq	(%rsp), %rsi
	movq	8(%rsp), %rdx
	movq	16(%rsp), %rcx
	movq	24(%rsp), %r8
	movq	32(%rsp), %r9
	call	ag_pv_fill
	movq	%r14, %rdi
	call	ag_pv_rec
	addq	$48, %rsp
	popq	%r14
	popq	%rbp
	popq	%rbx
	ret
	.size	h_pv_parse, .-h_pv_parse


/* ═══════════════════════════════════════════════════ rodata ═══════ */
	.section	.rodata
ag_m_hs:	.string	"Handshake"
ag_m_pv:	.string	"Provenance"
ag_f_phase:	.string	"phase"
ag_f_from:	.string	"from"
ag_f_to:	.string	"to"
ag_f_caps:	.string	"caps"
ag_f_nonce:	.string	"nonce"
ag_f_note:	.string	"note"
ag_f_source:	.string	"source"
ag_f_agent:	.string	"agent"
ag_f_reason:	.string	"reason"
ag_f_parent:	.string	"parent"
ag_f_step:	.string	"step"
ag_s_hello:	.string	"hello"
ag_s_ack:	.string	"ack"
ag_s_nack:	.string	"nack"
ag_s_some:	.string	"Some"
ag_s_none:	.string	"None"
ag_empty:	.string	""
ag_comma:	.string	","
ag_e_needhs:	.string	"handshake: need Handshake record"
ag_e_needpv:	.string	"provenance: need Provenance record"
ag_hw_fmt:	.string	"{\"lyn_handshake\":1,\"phase\":\"%s\",\"from\":\"%s\",\"to\":\"%s\",\"caps\":\"%s\",\"nonce\":\"%s\",\"note\":\"%s\"}"
ag_ph_fmt:	.string	"%s|%s|%s|%s|%lld"
ag_llu_fmt:	.string	"%llu"
ag_pv_wfmt:	.string	"{\"lyn_provenance\":1,\"source\":\"%s\",\"agent\":\"%s\",\"reason\":\"%s\",\"parent\":\"%s\",\"step\":%lld}"
ag_j_phase:	.string	"\"phase\":\""
ag_j_from:	.string	"\"from\":\""
ag_j_to:	.string	"\"to\":\""
ag_j_caps:	.string	"\"caps\":\""
ag_j_nonce:	.string	"\"nonce\":\""
ag_j_note:	.string	"\"note\":\""
ag_j_source:	.string	"\"source\":\""
ag_j_agent:	.string	"\"agent\":\""
ag_j_reason:	.string	"\"reason\":\""
ag_j_parent:	.string	"\"parent\":\""
ag_j_step:	.string	"\"step\":"

/* sp_tab name strings — referenced from spine.S */
	.globl	n_hs_hello
	.globl	n_hs_ack
	.globl	n_hs_nack
	.globl	n_hs_ok
	.globl	n_hs_done
	.globl	n_hs_wire
	.globl	n_hs_parse
	.globl	n_hs_neg
	.globl	n_pv_new
	.globl	n_pv_ok
	.globl	n_pv_hash
	.globl	n_pv_extend
	.globl	n_pv_wire
	.globl	n_pv_parse
n_hs_hello:	.string	"handshake_hello"
n_hs_ack:	.string	"handshake_ack"
n_hs_nack:	.string	"handshake_nack"
n_hs_ok:	.string	"handshake_ok"
n_hs_done:	.string	"handshake_done"
n_hs_wire:	.string	"handshake_wire"
n_hs_parse:	.string	"handshake_parse"
n_hs_neg:	.string	"handshake_negotiate"
n_pv_new:	.string	"provenance"
n_pv_ok:	.string	"provenance_ok"
n_pv_hash:	.string	"provenance_hash"
n_pv_extend:	.string	"provenance_extend"
n_pv_wire:	.string	"provenance_wire"
n_pv_parse:	.string	"provenance_parse"
	.section	.note.GNU-stack,"",@progbits
