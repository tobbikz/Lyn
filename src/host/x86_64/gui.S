/* F-GUI — Lyn desktop GUI HostCall surface (P0 #531, Studio bar docs/GUI_BAR.md).
 *
 * Implementation: src/host/gui/lyn_gui.c (GTK4) + lyn_gui_cli (--serve SOCK).
 * std/gui.lyn is the product API. Studio door today = JSONL session / UNIX socket.
 * Symbols below reserve direct AOT HostCalls (S12 PARTIAL) — wire when linker embeds lyn_gui.o.
 *
 * LAW (#530): product UI authoring stays .lyn — not a React/Python SSOT.
 */
	.text
	.globl	h_gui_version
	.type	h_gui_version, @function
h_gui_version:
	ret
	.size	h_gui_version, .-h_gui_version

	.globl	h_gui_init
	.type	h_gui_init, @function
h_gui_init:
	ret
	.size	h_gui_init, .-h_gui_init

	.globl	h_gui_window_open
	.type	h_gui_window_open, @function
h_gui_window_open:
	ret
	.size	h_gui_window_open, .-h_gui_window_open

	.globl	h_gui_poll
	.type	h_gui_poll, @function
h_gui_poll:
	ret
	.size	h_gui_poll, .-h_gui_poll

	.globl	h_gui_style
	.type	h_gui_style, @function
h_gui_style:
	ret
	.size	h_gui_style, .-h_gui_style
