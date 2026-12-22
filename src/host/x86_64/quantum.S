/* quantum.S — CPU state-vector quantum simulator (≤3 qubits)
 * Lyn asm-first: SSE2 complex arithmetic, deterministic measure.
 * State: q_nq qubits, q_amp[8] complex doubles (re,im packed).
 * Errors: E545 cap exceeded, E546 bad qubit id.
 * SysV: handlers entered via spine_try (r15=Val* out, r13=Expr** args,
 *        r12d=nargs). spine_try saves rbx/r12-r15.
 */

	.text

/* ── q_check_qid: validate qubit id in rax ── */
	.globl	q_check_qid
	.type	q_check_qid, @function
q_check_qid:
	testq	%rax, %rax
	js	.Lbadqid
	cmpq	q_nq(%rip), %rax
	jge	.Lbadqid
	ret
.Lbadqid:
	leaq	q_e546(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ── q_bump_gc: increment gate counter ── */
	.type	q_bump_gc, @function
q_bump_gc:
	addq	$1, q_gcnt(%rip)
	ret

/* ── q_argf: eval arg[edi] → xmm0 double (Float tag 5 or Int tag 1) ── */
	.globl	q_argf
	.type	q_argf, @function
q_argf:
	subq	$56, %rsp
	movl	%edi, %edi
	leaq	8(%rsp), %rsi
	movq	%rsi, %rdx
	call	sp_eval
	cmpl	$5, 8(%rsp)
	je	.Lqaf_d
	cmpl	$1, 8(%rsp)
	je	.Lqaf_i
	leaq	q_neednum(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lqaf_i:
	cvtsi2sdq	16(%rsp), %xmm0
	addq	$56, %rsp
	ret
.Lqaf_d:
	movsd	16(%rsp), %xmm0
	addq	$56, %rsp
	ret

/* ── q_apply_gate1: generic single-qubit 2×2 unitary ──
 * edi = qubit id (already validated)
 * rsi = pointer to gate matrix: 8 doubles
 *       [M00_re M00_im M01_re M01_im M10_re M10_im M11_re M11_im]
 * Clobbers caller-saved GPRs + xmm0-xmm7. Preserves rbx/r12-r15/rbp.
 */
	.globl	q_apply_gate1
	.type	q_apply_gate1, @function
q_apply_gate1:
	movq	%rsi, %r8		/* r8  = matrix ptr */
	leaq	q_amp(%rip), %r9	/* r9  = amp base */
	movl	%edi, %ecx
	movl	$1, %r10d
	shll	%cl, %r10d		/* r10 = mask = 1<<qubit */
	movl	q_nq(%rip), %ecx
	movl	$1, %edi
	shll	%cl, %edi		/* edi = dim = 2^nq */
	xorl	%esi, %esi		/* esi = i */
	subq	$16, %rsp		/* scratch for new_a (re,im) */
.Lga1:
	cmpl	%edi, %esi
	jge	.Lga1d
	testl	%r10d, %esi
	jnz	.Lga1s
	/* j = i | mask */
	movl	%esi, %r11d
	orl	%r10d, %r11d
	/* offsets: i*16, j*16 */
	movslq	%esi, %rax
	shlq	$4, %rax		/* rax = i*16 */
	movslq	%r11d, %rdx
	shlq	$4, %rdx		/* rdx = j*16 */
	/* load amplitudes */
	movsd	(%r9,%rax), %xmm0	/* a_re */
	movsd	8(%r9,%rax), %xmm1	/* a_im */
	movsd	(%r9,%rdx), %xmm2	/* b_re */
	movsd	8(%r9,%rdx), %xmm3	/* b_im */
	/* ── new_a_re = M00r·ar - M00i·ai + M01r·br - M01i·bi ── */
	movsd	(%r8), %xmm4
	mulsd	%xmm0, %xmm4
	movsd	8(%r8), %xmm5
	mulsd	%xmm1, %xmm5
	subsd	%xmm5, %xmm4
	movsd	16(%r8), %xmm6
	mulsd	%xmm2, %xmm6
	addsd	%xmm6, %xmm4
	movsd	24(%r8), %xmm7
	mulsd	%xmm3, %xmm7
	subsd	%xmm7, %xmm4
	movsd	%xmm4, (%rsp)		/* save new_a_re */
	/* ── new_a_im = M00r·ai + M00i·ar + M01r·bi + M01i·br ── */
	movsd	(%r8), %xmm5
	mulsd	%xmm1, %xmm5
	movsd	8(%r8), %xmm6
	mulsd	%xmm0, %xmm6
	addsd	%xmm6, %xmm5
	movsd	16(%r8), %xmm7
	mulsd	%xmm3, %xmm7
	addsd	%xmm7, %xmm5
	movsd	24(%r8), %xmm4
	mulsd	%xmm2, %xmm4
	addsd	%xmm4, %xmm5
	movsd	%xmm5, 8(%rsp)		/* save new_a_im */
	/* ── new_b_re = M10r·ar - M10i·ai + M11r·br - M11i·bi ── */
	movsd	32(%r8), %xmm4
	mulsd	%xmm0, %xmm4
	movsd	40(%r8), %xmm5
	mulsd	%xmm1, %xmm5
	subsd	%xmm5, %xmm4
	movsd	48(%r8), %xmm6
	mulsd	%xmm2, %xmm6
	addsd	%xmm6, %xmm4
	movsd	56(%r8), %xmm7
	mulsd	%xmm3, %xmm7
	subsd	%xmm7, %xmm4		/* xmm4 = new_b_re */
	/* ── new_b_im = M10r·ai + M10i·ar + M11r·bi + M11i·br ── */
	movsd	32(%r8), %xmm5
	mulsd	%xmm1, %xmm5
	movsd	40(%r8), %xmm6
	mulsd	%xmm0, %xmm6
	addsd	%xmm6, %xmm5
	movsd	48(%r8), %xmm7
	mulsd	%xmm3, %xmm7
	addsd	%xmm7, %xmm5
	movsd	56(%r8), %xmm6
	mulsd	%xmm2, %xmm6
	addsd	%xmm6, %xmm5		/* xmm5 = new_b_im */
	/* store results */
	movsd	(%rsp), %xmm6
	movsd	%xmm6, (%r9,%rax)	/* amp[i].re */
	movsd	8(%rsp), %xmm7
	movsd	%xmm7, 8(%r9,%rax)	/* amp[i].im */
	movsd	%xmm4, (%r9,%rdx)	/* amp[j].re */
	movsd	%xmm5, 8(%r9,%rdx)	/* amp[j].im */
.Lga1s:
	incl	%esi
	jmp	.Lga1
.Lga1d:
	addq	$16, %rsp
	ret

/* ── q_quota_check: decrement sp_quota if active, die E505 if exhausted ── */
	.type	q_quota_check, @function
q_quota_check:
	movl	sp_qon(%rip), %eax
	testl	%eax, %eax
	je	.Lqq_ok
	movl	sp_quota(%rip), %eax
	testl	%eax, %eax
	jle	.Lqq_die
	subl	$1, %eax
	movl	%eax, sp_quota(%rip)
.Lqq_ok:
	ret
.Lqq_die:
	leaq	q_e505(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
	.size	q_quota_check, .-q_quota_check

/* ═══════════════════ Handlers ═══════════════════ */

/* ── quantum_reset() → Int 0 ── */
	.globl	h_quantum_reset
	.type	h_quantum_reset, @function
h_quantum_reset:
	movl	$0, %edi
	call	sp_need
	call	q_quota_check
	/* clear nq + all 8 amp slots (128 bytes) + gate counter */
	movl	$0, q_nq(%rip)
	movq	$0, q_gcnt(%rip)
	leaq	q_amp(%rip), %rdi
	xorl	%eax, %eax
	movl	$16, %ecx		/* 128 bytes / 8 = 16 qwords */
.Lqr0:
	movq	%rax, (%rdi)
	addq	$8, %rdi
	decl	%ecx
	jnz	.Lqr0
	/* amp[0].re = 1.0 */
	leaq	q_amp(%rip), %rdi
	movsd	q_one(%rip), %xmm0
	movsd	%xmm0, (%rdi)
	xorl	%edi, %edi
	jmp	sp_int

/* ── qalloc() → Int qubit_id ── */
	.globl	h_qalloc
	.type	h_qalloc, @function
h_qalloc:
	movl	$0, %edi
	call	sp_need
	call	q_quota_check
	movl	q_nq(%rip), %eax
	cmpl	$3, %eax
	jge	.Lqcap
	/* first alloc: initialise amp[0]=1+0i if nq==0 */
	testl	%eax, %eax
	jnz	.Lqa1
	leaq	q_amp(%rip), %rcx
	movsd	q_one(%rip), %xmm0
	movsd	%xmm0, (%rcx)
	xorpd	%xmm1, %xmm1
	movsd	%xmm1, 8(%rcx)
.Lqa1:
	movl	%eax, %edi		/* return current nq as qubit id */
	incl	%eax
	movl	%eax, q_nq(%rip)
	jmp	sp_int
.Lqcap:
	leaq	q_e545(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ── h(q) — Hadamard ── */
	.globl	h_h_gate
	.type	h_h_gate, @function
h_h_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_h(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── x(q) — Pauli X ── */
	.globl	h_x_gate
	.type	h_x_gate, @function
h_x_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_x(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── y(q) — Pauli Y ── */
	.globl	h_y_gate
	.type	h_y_gate, @function
h_y_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_y(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── z(q) — Pauli Z ── */
	.globl	h_z_gate
	.type	h_z_gate, @function
h_z_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_z(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── s(q) — S gate (π/2 phase) ── */
	.globl	h_s_gate
	.type	h_s_gate, @function
h_s_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_s(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── t(q) — T gate (π/4 phase) ── */
	.globl	h_t_gate
	.type	h_t_gate, @function
h_t_gate:
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movl	%eax, %edi
	leaq	q_mat_t(%rip), %rsi
	call	q_apply_gate1
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── rx(q, theta) — rotation about X ──
 * Matrix: [[cos(θ/2), -i·sin(θ/2)], [-i·sin(θ/2), cos(θ/2)]]
 */
	.globl	h_rx_gate
	.type	h_rx_gate, @function
h_rx_gate:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* rbx = qubit id */
	movl	$1, %edi
	call	q_argf			/* xmm0 = theta */
	/* θ/2 */
	movsd	q_half(%rip), %xmm1
	mulsd	%xmm1, %xmm0		/* xmm0 = θ/2 */
	/* save θ/2, compute cos and sin */
	subq	$80, %rsp		/* 64 for matrix + 16 scratch */
	movsd	%xmm0, 64(%rsp)	/* save θ/2 */
	call	ma_cos			/* xmm0 = cos(θ/2) */
	movsd	%xmm0, 72(%rsp)	/* save c */
	movsd	64(%rsp), %xmm0
	call	ma_sin			/* xmm0 = sin(θ/2) */
	/* Build matrix on stack: [c,0, 0,-s, 0,-s, c,0] */
	movsd	72(%rsp), %xmm1	/* c */
	/* xmm0 = s */
	/* M00 = (c, 0) */
	movsd	%xmm1, (%rsp)		/* M00_re = c */
	xorpd	%xmm2, %xmm2
	movsd	%xmm2, 8(%rsp)		/* M00_im = 0 */
	/* M01 = (0, -s) */
	movsd	%xmm2, 16(%rsp)	/* M01_re = 0 */
	movsd	%xmm0, %xmm3
	xorpd	%xmm4, %xmm4
	subsd	%xmm3, %xmm4		/* xmm4 = -s */
	movsd	%xmm4, 24(%rsp)	/* M01_im = -s */
	/* M10 = (0, -s) */
	movsd	%xmm2, 32(%rsp)	/* M10_re = 0 */
	movsd	%xmm4, 40(%rsp)	/* M10_im = -s */
	/* M11 = (c, 0) */
	movsd	%xmm1, 48(%rsp)	/* M11_re = c */
	movsd	%xmm2, 56(%rsp)	/* M11_im = 0 */
	/* apply */
	movl	%ebx, %edi
	leaq	(%rsp), %rsi
	call	q_apply_gate1
	addq	$80, %rsp
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── ry(q, theta) — rotation about Y ──
 * Matrix: [[cos(θ/2), -sin(θ/2)], [sin(θ/2), cos(θ/2)]]
 */
	.globl	h_ry_gate
	.type	h_ry_gate, @function
h_ry_gate:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx
	movl	$1, %edi
	call	q_argf
	movsd	q_half(%rip), %xmm1
	mulsd	%xmm1, %xmm0
	subq	$80, %rsp
	movsd	%xmm0, 64(%rsp)
	call	ma_cos
	movsd	%xmm0, 72(%rsp)
	movsd	64(%rsp), %xmm0
	call	ma_sin
	movsd	72(%rsp), %xmm1	/* c */
	/* xmm0 = s */
	xorpd	%xmm2, %xmm2
	xorpd	%xmm4, %xmm4
	subsd	%xmm0, %xmm4		/* xmm4 = -s */
	/* M00 = (c, 0) */
	movsd	%xmm1, (%rsp)
	movsd	%xmm2, 8(%rsp)
	/* M01 = (-s, 0) */
	movsd	%xmm4, 16(%rsp)
	movsd	%xmm2, 24(%rsp)
	/* M10 = (s, 0) */
	movsd	%xmm0, 32(%rsp)
	movsd	%xmm2, 40(%rsp)
	/* M11 = (c, 0) */
	movsd	%xmm1, 48(%rsp)
	movsd	%xmm2, 56(%rsp)
	movl	%ebx, %edi
	leaq	(%rsp), %rsi
	call	q_apply_gate1
	addq	$80, %rsp
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── rz(q, theta) — rotation about Z ──
 * Matrix: [[e^{-iθ/2}, 0], [0, e^{iθ/2}]]
 * e^{±iθ/2} = cos(θ/2) ± i·sin(θ/2)
 */
	.globl	h_rz_gate
	.type	h_rz_gate, @function
h_rz_gate:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx
	movl	$1, %edi
	call	q_argf
	movsd	q_half(%rip), %xmm1
	mulsd	%xmm1, %xmm0
	subq	$80, %rsp
	movsd	%xmm0, 64(%rsp)
	call	ma_cos
	movsd	%xmm0, 72(%rsp)
	movsd	64(%rsp), %xmm0
	call	ma_sin
	movsd	72(%rsp), %xmm1	/* c = cos(θ/2) */
	/* xmm0 = s = sin(θ/2) */
	xorpd	%xmm2, %xmm2
	xorpd	%xmm4, %xmm4
	subsd	%xmm0, %xmm4		/* xmm4 = -s */
	/* M00 = e^{-iθ/2} = (c, -s) */
	movsd	%xmm1, (%rsp)
	movsd	%xmm4, 8(%rsp)
	/* M01 = (0, 0) */
	movsd	%xmm2, 16(%rsp)
	movsd	%xmm2, 24(%rsp)
	/* M10 = (0, 0) */
	movsd	%xmm2, 32(%rsp)
	movsd	%xmm2, 40(%rsp)
	/* M11 = e^{iθ/2} = (c, s) */
	movsd	%xmm1, 48(%rsp)
	movsd	%xmm0, 56(%rsp)
	movl	%ebx, %edi
	leaq	(%rsp), %rsi
	call	q_apply_gate1
	addq	$80, %rsp
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── swap(a,b) — SWAP gate ──
 * For each i where bit_a=0, bit_b=1: swap amp[i] ↔ amp[i^mask_a^mask_b]
 */
	.globl	h_swap
	.type	h_swap, @function
h_swap:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* rbx = qubit a */
	movl	$1, %edi
	call	sp_argi
	call	q_check_qid		/* rax = qubit b */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* a_mask */
	movl	%eax, %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* b_mask */
	movl	q_nq(%rip), %ecx
	movl	$1, %r10d
	shll	%cl, %r10d		/* dim */
	leaq	q_amp(%rip), %r11
	xorl	%esi, %esi
.Lsw:
	cmpl	%r10d, %esi
	jge	.Lswd
	/* only process when bit_a=0 and bit_b=1 */
	testl	%r8d, %esi
	jnz	.Lsws
	testl	%r9d, %esi
	jz	.Lsws
	/* j = i ^ a_mask ^ b_mask (flip both bits) */
	movl	%esi, %edi
	xorl	%r8d, %edi
	xorl	%r9d, %edi
	/* swap amp[i] ↔ amp[j] */
	movslq	%esi, %rax
	shlq	$4, %rax
	movslq	%edi, %rdx
	shlq	$4, %rdx
	movsd	(%r11,%rax), %xmm0
	movsd	8(%r11,%rax), %xmm1
	movsd	(%r11,%rdx), %xmm2
	movsd	8(%r11,%rdx), %xmm3
	movsd	%xmm2, (%r11,%rax)
	movsd	%xmm3, 8(%r11,%rax)
	movsd	%xmm0, (%r11,%rdx)
	movsd	%xmm1, 8(%r11,%rdx)
.Lsws:
	incl	%esi
	jmp	.Lsw
.Lswd:
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── ccx(c1,c2,t) / toffoli — Toffoli gate ──
 * For each i where bit_c1=1 AND bit_c2=1 AND bit_t=0:
 *   swap amp[i] ↔ amp[i | t_mask]
 */
	.globl	h_ccx
	.type	h_ccx, @function
h_ccx:
	movl	$3, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* c1 */
	movl	$1, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, q_tmp(%rip)	/* c2 — save across sp_argi */
	movl	$2, %edi
	call	sp_argi
	call	q_check_qid		/* rax = target */
	/* build masks */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* c1_mask */
	movq	q_tmp(%rip), %rdx
	movl	%edx, %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* c2_mask */
	movl	%eax, %ecx
	movl	$1, %r10d
	shll	%cl, %r10d		/* t_mask */
	/* combine c1|c2 for quick check */
	movl	%r8d, %ebx
	orl	%r9d, %ebx		/* ctrl_mask = c1|c2 */
	movl	q_nq(%rip), %ecx
	movl	$1, %r11d
	shll	%cl, %r11d		/* dim */
	leaq	q_amp(%rip), %rcx	/* rcx = amp base */
	xorl	%esi, %esi
.Lccx:
	cmpl	%r11d, %esi
	jge	.Lccxd
	/* check: both controls set AND target clear */
	movl	%esi, %eax
	andl	%r8d, %eax
	jz	.Lccxs			/* c1 not set → skip */
	movl	%esi, %eax
	andl	%r9d, %eax
	jz	.Lccxs			/* c2 not set → skip */
	testl	%r10d, %esi
	jnz	.Lccxs			/* target set → skip */
	/* j = i | t_mask */
	movl	%esi, %edi
	orl	%r10d, %edi
	/* swap amp[i] ↔ amp[j] */
	movslq	%esi, %rax
	shlq	$4, %rax
	movslq	%edi, %rdx
	shlq	$4, %rdx
	movsd	(%rcx,%rax), %xmm0
	movsd	8(%rcx,%rax), %xmm1
	movsd	(%rcx,%rdx), %xmm2
	movsd	8(%rcx,%rdx), %xmm3
	movsd	%xmm2, (%rcx,%rax)
	movsd	%xmm3, 8(%rcx,%rax)
	movsd	%xmm0, (%rcx,%rdx)
	movsd	%xmm1, 8(%rcx,%rdx)
.Lccxs:
	incl	%esi
	jmp	.Lccx
.Lccxd:
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── cnot(c,t) / cx(c,t) — Controlled-NOT ──
 * For each i where bit_c=1 and bit_t=0: swap amp[i] ↔ amp[i|(1<<t)]
 */
	.globl	h_cnot
	.type	h_cnot, @function
h_cnot:
	/* parity wrapper: body does an even number of 8-byte pushes/subs, so SysV alignment only holds if it is entered with %rsp 16-aligned */
	call	h_cnot_body
	ret
h_cnot_body:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* rbx = control */
	movl	$1, %edi
	call	sp_argi
	call	q_check_qid		/* rax = target */
	cmpq	%rbx, %rax
	je	.Lcn_same
	movq	%rax, q_tmp(%rip)	/* save target */
	/* coupling constraint check */
	movq	q_cpl(%rip), %rdi
	testq	%rdi, %rdi
	je	.Lcn_nocpl
	cmpb	$0, (%rdi)
	je	.Lcn_nocpl
	/* format "ctrl-tgt" and search in coupling string */
	subq	$32, %rsp
	movq	%rsp, %rdi
	movl	$31, %esi
	leaq	q_cplfmt(%rip), %rdx
	movslq	%ebx, %rcx
	movq	q_tmp(%rip), %r8
	xorl	%eax, %eax
	call	al_snprintf
	movq	q_cpl(%rip), %rdi
	movq	%rsp, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jnz	.Lcn_cplok
	/* try reverse: "tgt-ctrl" */
	movq	%rsp, %rdi
	movl	$31, %esi
	leaq	q_cplfmt(%rip), %rdx
	movq	q_tmp(%rip), %rcx
	movslq	%ebx, %r8
	xorl	%eax, %eax
	call	al_snprintf
	movq	q_cpl(%rip), %rdi
	movq	%rsp, %rsi
	call	strstr@PLT
	testq	%rax, %rax
	jnz	.Lcn_cplok
	addq	$32, %rsp
	leaq	q_e546(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lcn_same:
	leaq	q_e546_same(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lcn_cplok:
	addq	$32, %rsp
.Lcn_nocpl:
	movq	q_tmp(%rip), %rax	/* restore target */
	/* setup */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* r8 = c_mask */
	movl	%eax, %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* r9 = t_mask */
	movl	q_nq(%rip), %ecx
	movl	$1, %r10d
	shll	%cl, %r10d		/* r10 = dim */
	leaq	q_amp(%rip), %r11
	xorl	%esi, %esi
.Lcn:
	cmpl	%r10d, %esi
	jge	.Lcnd
	/* must have bit_c set AND bit_t clear */
	testl	%r8d, %esi
	jz	.Lcns
	testl	%r9d, %esi
	jnz	.Lcns
	/* j = i | t_mask */
	movl	%esi, %edi
	orl	%r9d, %edi
	/* swap amp[i] ↔ amp[j]  (16 bytes each) */
	movslq	%esi, %rax
	shlq	$4, %rax
	movslq	%edi, %rdx
	shlq	$4, %rdx
	movsd	(%r11,%rax), %xmm0
	movsd	8(%r11,%rax), %xmm1
	movsd	(%r11,%rdx), %xmm2
	movsd	8(%r11,%rdx), %xmm3
	movsd	%xmm2, (%r11,%rax)
	movsd	%xmm3, 8(%r11,%rax)
	movsd	%xmm0, (%r11,%rdx)
	movsd	%xmm1, 8(%r11,%rdx)
.Lcns:
	incl	%esi
	jmp	.Lcn
.Lcnd:
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── cz(c,t) — Controlled-Z ──
 * For each i where bit_c=1 AND bit_t=1: negate amp[i]
 */
	.globl	h_cz
	.type	h_cz, @function
h_cz:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* rbx = control */
	movl	$1, %edi
	call	sp_argi
	call	q_check_qid		/* rax = target */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* c_mask */
	movl	%eax, %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* t_mask */
	orl	%r8d, %r9d		/* combined mask: both bits must be set */
	movl	q_nq(%rip), %ecx
	movl	$1, %r10d
	shll	%cl, %r10d		/* dim */
	leaq	q_amp(%rip), %r11
	xorl	%esi, %esi
	/* load sign-flip mask: set bit 63 for XOR negate on doubles */
	movsd	q_neg(%rip), %xmm4
.Lcz:
	cmpl	%r10d, %esi
	jge	.Lczd
	movl	%esi, %eax
	andl	%r9d, %eax
	cmpl	%r9d, %eax
	jne	.Lczs
	/* negate amp[i] */
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r11,%rax), %xmm0
	xorpd	%xmm4, %xmm0
	movsd	%xmm0, (%r11,%rax)
	movsd	8(%r11,%rax), %xmm0
	xorpd	%xmm4, %xmm0
	movsd	%xmm0, 8(%r11,%rax)
.Lczs:
	incl	%esi
	jmp	.Lcz
.Lczd:
	call	q_bump_gc
	xorl	%edi, %edi
	jmp	sp_int

/* ── measure(q) → Int 0 or 1 (deterministic) ──
 * p0 = Σ|amp[i]|² (bit_q=0), p1 = Σ|amp[i]|² (bit_q=1).
 * result = p1>p0 ? 1 : 0 (tie→0).  Zero loser subspace, renormalize.
 */
	.globl	h_measure
	.type	h_measure, @function
h_measure:
	movl	$1, %edi
	call	sp_need
	/* check E547: break_measure */
	cmpl	$0, q_break(%rip)
	je	.Lm_nobreak
	leaq	q_e547(%rip), %rdi
	xorl	%eax, %eax
	call	al_die
.Lm_nobreak:
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	/* rax = qubit id */
	movl	%eax, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* mask */
	movl	q_nq(%rip), %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* dim */
	leaq	q_amp(%rip), %r10
	call	q_bump_gc
	/* accumulate p0, p1 */
	xorpd	%xmm6, %xmm6		/* p0 */
	xorpd	%xmm7, %xmm7		/* p1 */
	xorl	%esi, %esi
.Lmp:
	cmpl	%r9d, %esi
	jge	.Lmpd
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r10,%rax), %xmm0	/* re */
	movsd	8(%r10,%rax), %xmm1	/* im */
	movsd	%xmm0, %xmm2
	mulsd	%xmm0, %xmm2		/* re² */
	movsd	%xmm1, %xmm3
	mulsd	%xmm1, %xmm3		/* im² */
	addsd	%xmm3, %xmm2		/* |amp|² */
	testl	%r8d, %esi
	jnz	.Lmp1
	addsd	%xmm2, %xmm6		/* p0 += */
	jmp	.Lmpn
.Lmp1:
	addsd	%xmm2, %xmm7		/* p1 += */
.Lmpn:
	incl	%esi
	jmp	.Lmp
.Lmpd:
	/* decide: result = p1 > p0 ? 1 : 0 */
	ucomisd	%xmm6, %xmm7		/* compare p1 vs p0 */
	ja	.Lm_one			/* p1 > p0 → 1 */
	/* result = 0: zero bit_q=1 states, keep bit_q=0 */
	xorl	%ebx, %ebx		/* result = 0 */
	movsd	%xmm6, %xmm5		/* p_win = p0 */
	jmp	.Lm_col
.Lm_one:
	movl	$1, %ebx		/* result = 1 */
	movsd	%xmm7, %xmm5		/* p_win = p1 */
.Lm_col:
	/* collapse: zero loser subspace */
	xorl	%esi, %esi
	xorpd	%xmm0, %xmm0
.Lmc:
	cmpl	%r9d, %esi
	jge	.Lmcd
	movl	%esi, %eax
	andl	%r8d, %eax		/* bit_q of i */
	/* if result=0 → zero states where bit_q=1 (eax!=0)
	   if result=1 → zero states where bit_q=0 (eax==0) */
	testl	%ebx, %ebx
	jz	.Lmc_r0
	/* result=1: zero if eax==0 */
	testl	%eax, %eax
	jnz	.Lmc_keep
	jmp	.Lmc_zero
.Lmc_r0:
	/* result=0: zero if eax!=0 */
	testl	%eax, %eax
	jz	.Lmc_keep
.Lmc_zero:
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	%xmm0, (%r10,%rax)
	movsd	%xmm0, 8(%r10,%rax)
.Lmc_keep:
	incl	%esi
	jmp	.Lmc
.Lmcd:
	/* renormalize: factor = 1/√(p_win) */
	sqrtsd	%xmm5, %xmm4		/* √p */
	movsd	q_one(%rip), %xmm3
	divsd	%xmm4, %xmm3		/* xmm3 = 1/√p */
	xorl	%esi, %esi
.Lmr:
	cmpl	%r9d, %esi
	jge	.Lmrd
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r10,%rax), %xmm0
	mulsd	%xmm3, %xmm0
	movsd	%xmm0, (%r10,%rax)
	movsd	8(%r10,%rax), %xmm1
	mulsd	%xmm3, %xmm1
	movsd	%xmm1, 8(%r10,%rax)
	incl	%esi
	jmp	.Lmr
.Lmrd:
	/* SPAM flip: if q_spam_rate > 0, flip result */
	movsd	q_spam_rate(%rip), %xmm0
	xorpd	%xmm1, %xmm1
	ucomisd	%xmm1, %xmm0
	jbe	.Lm_nospam
	xorl	$1, %ebx
.Lm_nospam:
	movl	%ebx, %edi
	jmp	sp_int

/* ── measure_shots(q, n) → List[Int] (non-destructive deterministic) ──
 * Compute the deterministic bit without collapse, return n copies.
 */
	.globl	h_measure_shots
	.type	h_measure_shots, @function
h_measure_shots:
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	call	q_check_qid
	movq	%rax, %rbx		/* rbx = qubit id */
	movl	$1, %edi
	call	sp_argi
	movq	%rax, q_tmp(%rip)	/* n = shot count */
	call	q_bump_gc
	/* compute p0, p1 non-destructively */
	movl	%ebx, %ecx
	movl	$1, %r8d
	shll	%cl, %r8d		/* mask */
	movl	q_nq(%rip), %ecx
	movl	$1, %r9d
	shll	%cl, %r9d		/* dim */
	leaq	q_amp(%rip), %r10
	xorpd	%xmm6, %xmm6		/* p0 */
	xorpd	%xmm7, %xmm7		/* p1 */
	xorl	%esi, %esi
.Lmsp:
	cmpl	%r9d, %esi
	jge	.Lmspd
	movslq	%esi, %rax
	shlq	$4, %rax
	movsd	(%r10,%rax), %xmm0
	mulsd	%xmm0, %xmm0
	movsd	8(%r10,%rax), %xmm1
	mulsd	%xmm1, %xmm1
	addsd	%xmm1, %xmm0
	testl	%r8d, %esi
	jnz	.Lmsp1
	addsd	%xmm0, %xmm6
	jmp	.Lmspn
.Lmsp1:
	addsd	%xmm0, %xmm7
.Lmspn:
	incl	%esi
	jmp	.Lmsp
.Lmspd:
	/* bit = p1 > p0 ? 1 : 0 */
	xorl	%ebx, %ebx
	ucomisd	%xmm6, %xmm7
	jbe	.Lmsb0
	movl	$1, %ebx
.Lmsb0:
	/* malloc(n * 40) for list elements */
	movq	q_tmp(%rip), %rdi
	imulq	$40, %rdi, %rdi
	subq	$8, %rsp		/* align stack for malloc */
	call	malloc@PLT
	addq	$8, %rsp
	testq	%rax, %rax
	jz	.Lmsom
	movq	%rax, %r8		/* r8 = element array */
	/* fill n elements: each is Val{tag=1, i64=bit} */
	movq	q_tmp(%rip), %rcx
	xorl	%esi, %esi
.Lmsf:
	cmpq	%rcx, %rsi
	jge	.Lmsfd
	movslq	%esi, %rax
	imulq	$40, %rax, %rax
	movl	$1, (%r8,%rax)		/* tag = Int */
	movslq	%ebx, %rdx
	movq	%rdx, 8(%r8,%rax)	/* i64 = bit */
	movq	$0, 16(%r8,%rax)	/* str = NULL */
	movq	$0, 24(%r8,%rax)	/* ptr = NULL */
	movl	$0, 32(%r8,%rax)	/* len = 0 */
	incq	%rsi
	jmp	.Lmsf
.Lmsfd:
	/* return List Val */
	movl	$4, (%r15)		/* tag = List */
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	%r8, 24(%r15)		/* ptr = element array */
	movq	q_tmp(%rip), %rax
	movl	%eax, 32(%r15)		/* len = n */
	ret
.Lmsom:
	leaq	q_e545(%rip), %rdi
	xorl	%eax, %eax
	call	al_die

/* ── quantum_gate_count() → Int ── */
	.globl	h_quantum_gate_count
	.type	h_quantum_gate_count, @function
h_quantum_gate_count:
	movl	$0, %edi
	call	sp_need
	movq	q_gcnt(%rip), %rdi
	jmp	sp_int

/* ── quantum_depth() → Int (= gate_count for serial sim) ── */
	.globl	h_quantum_depth
	.type	h_quantum_depth, @function
h_quantum_depth:
	movl	$0, %edi
	call	sp_need
	movq	q_gcnt(%rip), %rdi
	jmp	sp_int

/* ── quantum_barrier() → Int 0 (noop) ── */
	.globl	h_quantum_barrier
	.type	h_quantum_barrier, @function
h_quantum_barrier:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int

/* ═══════════════ Read-only data ═══════════════ */
	.section .rodata
	.align 16

	.globl	q_one
q_one:	.double 1.0
q_half:	.double 0.5
q_inv_sqrt2:
	.double 0.70710678118654752440	/* 1/√2 */
q_neg_inv_sqrt2:
	.double -0.70710678118654752440
q_neg_one:
	.double -1.0

/* sign-flip mask (bit 63 set) for xorpd negate */
	.align 16
q_neg:	.quad	0x8000000000000000
	.quad	0

/* Gate matrices: [M00_re M00_im M01_re M01_im M10_re M10_im M11_re M11_im] */
	.align 16
	.globl	q_mat_x
q_mat_x:
	.double	0.0, 0.0, 1.0, 0.0	/* M00=(0,0)  M01=(1,0) */
	.double	1.0, 0.0, 0.0, 0.0	/* M10=(1,0)  M11=(0,0) */

	.align 16
q_mat_y:
	.double	0.0, 0.0, 0.0, -1.0	/* M00=(0,0)  M01=(0,-i) */
	.double	0.0, 1.0, 0.0, 0.0	/* M10=(0,i)  M11=(0,0) */

	.align 16
q_mat_z:
	.double	1.0, 0.0, 0.0, 0.0	/* M00=(1,0)  M01=(0,0) */
	.double	0.0, 0.0, -1.0, 0.0	/* M10=(0,0)  M11=(-1,0) */

	.align 16
q_mat_h:
	.double	0.70710678118654752440, 0.0	/* M00 = 1/√2 */
	.double	0.70710678118654752440, 0.0	/* M01 = 1/√2 */
	.double	0.70710678118654752440, 0.0	/* M10 = 1/√2 */
	.double -0.70710678118654752440, 0.0	/* M11 = -1/√2 */

	.align 16
q_mat_s:
	.double	1.0, 0.0, 0.0, 0.0	/* M00=(1,0)  M01=(0,0) */
	.double	0.0, 0.0, 0.0, 1.0	/* M10=(0,0)  M11=(0,i) */

	.align 16
q_mat_t:
	.double	1.0, 0.0, 0.0, 0.0	/* M00=(1,0)   M01=(0,0) */
	.double	0.0, 0.0		/* M10=(0,0) */
	.double	0.70710678118654752440	/* M11_re = 1/√2 */
	.double	0.70710678118654752440	/* M11_im = 1/√2 */

/* Error strings */
q_e545:	.string	"E545: quantum cap exceeded (max 3 qubits)"
q_e546:	.string	"E546: invalid qubit id"
q_e546_same: .string "E546: cnot requires distinct control and target qubits"
q_e505:	.string	"E505: quota exhausted"
q_e547:	.string	"E547: quantum break_measure active"
q_neednum: .string "E546: quantum gate requires numeric argument"
q_cplfmt: .string "%lld-%lld"

/* Name strings for sp_tab */
	.globl	n_quantum_reset
n_quantum_reset:	.string	"quantum_reset"
	.globl	n_qalloc
n_qalloc:		.string	"qalloc"
	.globl	n_h_gate
n_h_gate:		.string	"h"
	.globl	n_x_gate
n_x_gate:		.string	"x"
	.globl	n_y_gate
n_y_gate:		.string	"y"
	.globl	n_z_gate
n_z_gate:		.string	"z"
	.globl	n_s_gate
n_s_gate:		.string	"s"
	.globl	n_t_gate
n_t_gate:		.string	"t"
	.globl	n_cnot
n_cnot:			.string	"cnot"
	.globl	n_cx
n_cx:			.string	"cx"
	.globl	n_cz
n_cz:			.string	"cz"
	.globl	n_measure
n_measure:		.string	"measure"
	.globl	n_quantum_barrier
n_quantum_barrier:	.string	"quantum_barrier"
	.globl	n_rx_gate
n_rx_gate:		.string	"rx"
	.globl	n_ry_gate
n_ry_gate:		.string	"ry"
	.globl	n_rz_gate
n_rz_gate:		.string	"rz"
	.globl	n_swap
n_swap:			.string	"swap"
	.globl	n_ccx
n_ccx:			.string	"ccx"
	.globl	n_toffoli
n_toffoli:		.string	"toffoli"
	.globl	n_measure_shots
n_measure_shots:	.string	"measure_shots"
	.globl	n_quantum_gate_count
n_quantum_gate_count:	.string	"quantum_gate_count"
	.globl	n_quantum_depth
n_quantum_depth:	.string	"quantum_depth"

/* ═══════════════ BSS state ═══════════════ */
	.bss
	.align 16
	.globl	q_nq
q_nq:	.skip 8			/* number of qubits (0..3) */
	.globl	q_amp
q_amp:	.skip 128		/* 8 × (re,im) = 8 × 16 bytes */
	.globl	q_gcnt
q_gcnt:	.skip 8			/* gate counter */
	.globl	q_tmp
q_tmp:	.skip 8			/* scratch for multi-arg handlers */
	.globl	q_noisy
q_noisy: .skip 4		/* noise flag */
	.align 8
	.globl	q_noise_rate
q_noise_rate: .skip 8		/* noise rate (double) */
	.globl	q_spam_rate
q_spam_rate: .skip 8		/* SPAM error rate */
	.globl	q_break
q_break: .skip 4		/* break_measure flag */
	.align 8
	.globl	q_cpl
q_cpl:	.skip 8			/* coupling constraint string ptr */
	.globl	q_saved_nq
q_saved_nq: .skip 4		/* saved nq for tenant isolation */

	.section	.note.GNU-stack,"",@progbits
