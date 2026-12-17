/* F-GUI — Lyn desktop GUI host primitives (P0 epic #531).
 *
 * Target: window / event / text / grid for Zap Studio–class apps on
 * Linux, macOS, Windows. This file is the HostCall surface; product UI
 * authoring is std/gui.lyn + app .lyn — NOT a Python/React SSOT (#530).
 *
 * Status: stub scaffold. Real backends land as children of #531.
 */
	.text
	.globl	h_gui_version
	.type	h_gui_version, @function
h_gui_version:
	/* return unit for now — wire to sp_str("gui-0.0.0-stub") when linked */
	ret
	.size	h_gui_version, .-h_gui_version
