/* F-GUI — Lyn desktop GUI HostCall surface (P0 #531, own-UI bar docs/GUI_BAR.md).
 *
 * Implementation: src/host/gui/lyn_gui.c (GTK4 window shell + cairo canvas) + lyn_gui_cli.
 * std/gui.lyn + std/ui.lyn are the product API. Chrome is painted; GTK widgets are gone.
 * Door today = file door (`lyn_gui_cli --daemon/--call DIR`, UNIX socket inside) or stdin/`--file` scripts.
 * Symbols below reserve direct AOT HostCalls (U12 PARTIAL) — wire when linker embeds lyn_gui.o.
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

	.globl	h_gui_present
	.type	h_gui_present, @function
h_gui_present:
	ret
	.size	h_gui_present, .-h_gui_present
