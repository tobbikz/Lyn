/* F-GUI — Lyn desktop GUI HostCall surface (P0 epic #531, v1 bar docs/GUI_BAR.md).
 *
 * Implementation today: src/host/gui/lyn_gui.c (GTK4 + CSS) + lyn_gui_cli.
 * std/gui.lyn is the product API (styles = GTK CSS, animate = CSS classes).
 * This .S file reserves HostCall symbols for direct AOT wiring (next deepen).
 * macOS/Windows: lyn_gui_stub.c until native ports.
 *
 * LAW (#530): product UI authoring stays .lyn — not a React/Python SSOT.
 */
	.text
	.globl	h_gui_version
	.type	h_gui_version, @function
h_gui_version:
	ret
	.size	h_gui_version, .-h_gui_version
