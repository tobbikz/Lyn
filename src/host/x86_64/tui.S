/* F-ASM-25 — TUI dump host builtins for show_demo.
 * Dump semantics: LYN_TUI=dump or non-TTY → text buffer → stdout.
 * SysV spine pattern: r15=Val* out, r14=callee, r13=args, r12d=nargs.
 * Spine handlers enter at RSP ≡ 8 mod 16; push %rbp to align for libc calls.
 */
	.text
	.extern	sp_need, sp_argi, sp_args, sp_int, sp_bool, sp_str
	.extern	g2_none, g2_some_str

/* ---- tui_open(cols,rows) ---- */
	.globl	h_tui_open
	.type	h_tui_open, @function
h_tui_open:
	pushq	%rbp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	movl	%eax, tui_cols(%rip)
	movl	$1, %edi
	call	sp_argi
	movl	%eax, tui_rows(%rip)
	leaq	tui_env(%rip), %rdi
	call	getenv@PLT
	testq	%rax, %rax
	je	.Lto_dump
	movq	%rax, %rdi
	leaq	tui_dump_s(%rip), %rsi
	call	strcmp@PLT
	testl	%eax, %eax
	je	.Lto_dump
.Lto_dump:
	movl	$1, tui_mode(%rip)
	movl	$0, tui_bp(%rip)
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_open, .-h_tui_open

/* ---- tui_close() ---- */
	.globl	h_tui_close
	.type	h_tui_close, @function
h_tui_close:
	movl	$0, %edi
	call	sp_need
	movl	$0, tui_mode(%rip)
	jmp	tui_ret_unit
	.size	h_tui_close, .-h_tui_close

/* ---- tui_clear() ---- */
	.globl	h_tui_clear
	.type	h_tui_clear, @function
h_tui_clear:
	movl	$0, %edi
	call	sp_need
	movl	$0, tui_bp(%rip)
	jmp	tui_ret_unit
	.size	h_tui_clear, .-h_tui_clear

/* ---- tui_present() ---- flush buffer to stdout */
	.globl	h_tui_present
	.type	h_tui_present, @function
h_tui_present:
	pushq	%rbp
	movl	$0, %edi
	call	sp_need
	movslq	tui_bp(%rip), %rdx
	testl	%edx, %edx
	je	.Ltp_done
	leaq	tui_buf(%rip), %rsi
	movl	$1, %edi
	call	write@PLT
.Ltp_done:
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_present, .-h_tui_present

/* ---- tui_theme(S) ---- no-op in dump */
	.globl	h_tui_theme
	.type	h_tui_theme, @function
h_tui_theme:
	movl	$1, %edi
	call	sp_need
	jmp	tui_ret_unit
	.size	h_tui_theme, .-h_tui_theme

/* ---- tui_layout(S) ---- no-op in dump */
	.globl	h_tui_layout
	.type	h_tui_layout, @function
h_tui_layout:
	movl	$1, %edi
	call	sp_need
	jmp	tui_ret_unit
	.size	h_tui_layout, .-h_tui_layout

/* ---- tui_masthead(S) ---- append "[ S ]\n" */
	.globl	h_tui_masthead
	.type	h_tui_masthead, @function
h_tui_masthead:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_mh_pre(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_mh_suf(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_masthead, .-h_tui_masthead

/* ---- 1-arg string: prefix + arg0 + newline ---- */
/* Each handler: pushq %rbp, sp_need(1), sp_args, save, prefix, arg, nl, ret */

/* ---- tui_title(S) ---- append "  S\n" */
	.globl	h_tui_title
	.type	h_tui_title, @function
h_tui_title:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_indent(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_title, .-h_tui_title

/* ---- tui_status(S) ---- append "  S\n" */
	.globl	h_tui_status
	.type	h_tui_status, @function
h_tui_status:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_indent(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_status, .-h_tui_status

/* ---- tui_tabs(S,I) ---- append "  [tabs] active=N\n" */
	.globl	h_tui_tabs
	.type	h_tui_tabs, @function
h_tui_tabs:
	pushq	%rbp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	movl	$1, %edi
	call	sp_argi
	movq	%rax, 8(%rsp)
	leaq	tui_tab_pre(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_tab_mid(%rip), %rdi
	call	tui_append_cstr
	movq	8(%rsp), %rdi
	call	tui_append_int
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_tabs, .-h_tui_tabs

/* ---- tui_footer_brand(S) ---- append "── S\n" */
	.globl	h_tui_footer_brand
	.type	h_tui_footer_brand, @function
h_tui_footer_brand:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_hr(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_footer_brand, .-h_tui_footer_brand

/* ---- tui_footer(S) ---- append "  S\n" */
	.globl	h_tui_footer
	.type	h_tui_footer, @function
h_tui_footer:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_indent(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_footer, .-h_tui_footer

/* ---- tui_section(S) ---- append "── S\n" */
	.globl	h_tui_section
	.type	h_tui_section, @function
h_tui_section:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_hr(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_section, .-h_tui_section

/* ---- tui_line(S) ---- append "  S\n" */
	.globl	h_tui_line
	.type	h_tui_line, @function
h_tui_line:
	pushq	%rbp
	movl	$1, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_args
	subq	$16, %rsp
	movq	%rax, (%rsp)
	leaq	tui_indent(%rip), %rdi
	call	tui_append_cstr
	movq	(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_line, .-h_tui_line

/* ---- tui_list_row(I,S) ---- append "  [✓] S\n" or "  [ ] S\n" */
	.globl	h_tui_list_row
	.type	h_tui_list_row, @function
h_tui_list_row:
	pushq	%rbp
	movl	$2, %edi
	call	sp_need
	xorl	%edi, %edi
	call	sp_argi
	subq	$16, %rsp
	movq	%rax, (%rsp)
	movl	$1, %edi
	call	sp_args
	movq	%rax, 8(%rsp)
	cmpq	$0, (%rsp)
	je	.Llr_off
	leaq	tui_check_on(%rip), %rdi
	jmp	.Llr_emit
.Llr_off:
	leaq	tui_check_off(%rip), %rdi
.Llr_emit:
	call	tui_append_cstr
	movq	8(%rsp), %rdi
	call	tui_append_cstr
	leaq	tui_nl(%rip), %rdi
	call	tui_append_cstr
	addq	$16, %rsp
	popq	%rbp
	jmp	tui_ret_unit
	.size	h_tui_list_row, .-h_tui_list_row

/* ---- tui_live() → Int 0 (dump mode) ---- */
	.globl	h_tui_live
	.type	h_tui_live, @function
h_tui_live:
	movl	$0, %edi
	call	sp_need
	xorl	%edi, %edi
	jmp	sp_int
	.size	h_tui_live, .-h_tui_live

/* ---- tui_push_key(S) ---- no-op in dump */
	.globl	h_tui_push_key
	.type	h_tui_push_key, @function
h_tui_push_key:
	movl	$1, %edi
	call	sp_need
	jmp	tui_ret_unit
	.size	h_tui_push_key, .-h_tui_push_key

/* ---- tui_poll_key() → None (dump) ---- */
	.globl	h_tui_poll_key
	.type	h_tui_poll_key, @function
h_tui_poll_key:
	movl	$0, %edi
	call	sp_need
	jmp	g2_none
	.size	h_tui_poll_key, .-h_tui_poll_key

/* ---- helpers ---- */

/* append C string at rdi to tui_buf; truncate silently at capacity.
 * Caller must have RSP ≡ 0 mod 16 before call. */
	.type	tui_append_cstr, @function
tui_append_cstr:
	pushq	%rbx
	pushq	%r12
	movq	%rdi, %rbx
	call	strlen@PLT
	movq	%rax, %r12
	movslq	tui_bp(%rip), %rcx
	leaq	(%rcx,%r12), %rax
	cmpq	$65534, %rax
	jg	.Lac_trunc
	leaq	tui_buf(%rip), %rdi
	addq	%rcx, %rdi
	movq	%rbx, %rsi
	movq	%r12, %rdx
	call	memcpy@PLT
	movslq	tui_bp(%rip), %rax
	addq	%r12, %rax
	movl	%eax, tui_bp(%rip)
.Lac_trunc:
	popq	%r12
	popq	%rbx
	ret
	.size	tui_append_cstr, .-tui_append_cstr

/* append decimal integer (rdi=i64) to tui_buf */
	.type	tui_append_int, @function
tui_append_int:
	subq	$40, %rsp
	movq	%rdi, %rcx
	leaq	(%rsp), %rdi
	movl	$31, %esi
	leaq	tui_ifmt(%rip), %rdx
	xorl	%eax, %eax
	call	al_snprintf
	leaq	(%rsp), %rdi
	call	tui_append_cstr
	addq	$40, %rsp
	ret
	.size	tui_append_int, .-tui_append_int

/* return Unit Val in r15 */
	.type	tui_ret_unit, @function
tui_ret_unit:
	movl	$4, (%r15)
	movq	$0, 8(%r15)
	movq	$0, 16(%r15)
	movq	$0, 24(%r15)
	movl	$0, 32(%r15)
	ret
	.size	tui_ret_unit, .-tui_ret_unit

/* ---- rodata ---- */
	.section	.rodata
tui_env:	.string	"LYN_TUI"
tui_dump_s:	.string	"dump"
tui_mh_pre:	.string	"[ "
tui_mh_suf:	.string	" ]\n"
tui_indent:	.string	"  "
tui_nl:		.string	"\n"
tui_hr:		.string	"── "
tui_tab_pre:	.string	"  ["
tui_tab_mid:	.string	"] active="
tui_check_on:	.string	"  [✓] "
tui_check_off:	.string	"  [ ] "
tui_ifmt:	.string	"%lld"
	.globl	n_tui_open
n_tui_open:	.string	"tui_open"
	.globl	n_tui_close
n_tui_close:	.string	"tui_close"
	.globl	n_tui_clear
n_tui_clear:	.string	"tui_clear"
	.globl	n_tui_present
n_tui_present:	.string	"tui_present"
	.globl	n_tui_theme
n_tui_theme:	.string	"tui_theme"
	.globl	n_tui_layout
n_tui_layout:	.string	"tui_layout"
	.globl	n_tui_masthead
n_tui_masthead:	.string	"tui_masthead"
	.globl	n_tui_title
n_tui_title:	.string	"tui_title"
	.globl	n_tui_status
n_tui_status:	.string	"tui_status"
	.globl	n_tui_tabs
n_tui_tabs:	.string	"tui_tabs"
	.globl	n_tui_footer_brand
n_tui_footer_brand: .string	"tui_footer_brand"
	.globl	n_tui_footer
n_tui_footer:	.string	"tui_footer"
	.globl	n_tui_section
n_tui_section:	.string	"tui_section"
	.globl	n_tui_line
n_tui_line:	.string	"tui_line"
	.globl	n_tui_list_row
n_tui_list_row:	.string	"tui_list_row"
	.globl	n_tui_live
n_tui_live:	.string	"tui_live"
	.globl	n_tui_push_key
n_tui_push_key:	.string	"tui_push_key"
	.globl	n_tui_poll_key
n_tui_poll_key:	.string	"tui_poll_key"

/* ---- bss ---- */
	.bss
	.align	8
tui_mode:	.skip	4
tui_cols:	.skip	4
tui_rows:	.skip	4
tui_bp:		.skip	4
	.pushsection .bss.zz,"aw",@nobits
	.balign	64
tui_buf:	.skip	65536	
	.popsection

	.section	.note.GNU-stack,"",@progbits
