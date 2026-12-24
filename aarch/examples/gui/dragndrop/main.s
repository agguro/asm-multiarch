// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Drag an undecorated window with the left mouse button.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 230
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Drag and Drop"
.Ldestroy:
    .asciz  "destroy"

.Lpress:
    .asciz  "button-press-event"

    .equ    GDK_BUTTON_PRESS_MASK, 1 << 8
    .include "drag.inc"
// Linux entry, forward arguments to GTK. The blank undecorated client
// receives button presses. Close normally with status 0, init failure 1.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    bl      gtk_grid_new
    mov     x1, x0
    mov     x0, x19
    bl      gtk_window_set_titlebar
    mov     x0, x19
    mov     w1, wzr
    bl      gtk_window_set_decorated
    mov     x0, x19
    mov     w1, #GDK_BUTTON_PRESS_MASK
    bl      gtk_widget_add_events
    mov     x0, x19
    adr     x1, .Lpress
    adr     x2, drag
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
