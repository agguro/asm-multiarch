// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Arrange stock tool buttons on an icon-only GTK toolbar.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_menu.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lnew:
    .asciz  "gtk-new"
.Lopen:
    .asciz  "gtk-open"
.Lsave:
    .asciz  "gtk-save"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_box_window
    bl      gtk_toolbar_new
    mov     x21, x0
    mov     w1, #GTK_TOOLBAR_ICONS
    bl      gtk_toolbar_set_style
    mov     x0, x21
    mov     w1, #2
    bl      gtk_container_set_border_width

// Insert at the end of toolbar x21. Retain the new button in x23.
// An optional widget name distinguishes actions in a common callback.
    .macro  add_tool id, name
    adr     x0, \id
    bl      gtk_tool_button_new_from_stock
    mov     x23, x0
    .ifnb   \name
    adr     x1, \name
    bl      gtk_widget_set_name
    .endif
    mov     x0, x21
    mov     x1, x23
    mov     w2, #-1
    bl      gtk_toolbar_insert
    .endm
    add_tool .Lnew
    add_tool .Lopen
    add_tool .Lsave
    bl      gtk_separator_tool_item_new
    mov     x1, x0
    mov     x0, x21
    mov     w2, #-1
    bl      gtk_toolbar_insert
    add_tool .Lquit
    mov     x0, x20
    mov     x1, x21
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #5
    bl      gtk_box_pack_start

// Both the Quit item and window destruction end the same main loop.
    mov     x0, x23
    adr     x1, .Lclicked
    adrp    x2, :got:gtk_main_quit
    ldr     x2, [x2, :got_lo12:gtk_main_quit]
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
