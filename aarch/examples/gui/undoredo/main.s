// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Change Undo and Redo sensitivity at the counter limits.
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
    .asciz  "Undo/Redo Toolbar"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lundo:
    .asciz  "gtk-undo"
.Lundo_name:
    .asciz  "undo"
.Lredo:
    .asciz  "gtk-redo"
.Lredo_name:
    .asciz  "redo"
.Lquit:
    .asciz  "gtk-quit"
    .equ    GTK_TOOLBAR_ICONS, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .data
    .balign 4
.Lcount:
    .long   2
    .equ    LIMIT, 5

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
    add_tool .Lundo, .Lundo_name
    mov     x22, x23
    add_tool .Lredo, .Lredo_name

// Pass the opposite button as the context of each clicked signal.
    mov     x0, x22
    mov     x3, x23
    bl      connect_tool
    mov     x0, x23
    mov     x3, x22
    bl      connect_tool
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

// Private helper. Connect button x0 with peer x3. Return handler ID
// in x0. AAPCS64 volatile state changes.
    .type   connect_tool, %function
connect_tool:
    adr     x1, .Lclicked
    adr     x2, change
    mov     x4, xzr
    mov     w5, wzr
    b       g_signal_connect_data
    .size   connect_tool, .-connect_tool

    .section .text.change,"ax",%progbits
    .p2align 2
// Borrow clicked button x0 and peer x1. The UI only dispatches active
// buttons. Normalize x19 to Undo and x20 to Redo before setting both
// sensitivities. Void return, AAPCS64 volatile state changes.
    .type   change, %function
change:
    stp     x19, x20, [sp, #-32]!
    stp     x21, x30, [sp, #16]
    mov     x19, x0
    mov     x20, x1
    bl      gtk_widget_get_name
    adr     x1, .Lundo_name
    bl      strcmp
    adr     x2, .Lcount
    ldr     w21, [x2]
    cbz     w0, .Lundo_step
    mov     x3, x19
    mov     x19, x20
    mov     x20, x3
    add     w21, w21, #1
    b       .Lupdate
.Lundo_step:
    sub     w21, w21, #1
.Lupdate:
    str     w21, [x2]
    mov     x0, x19
    cmp     w21, #0
    cset    w1, gt
    bl      gtk_widget_set_sensitive
    mov     x0, x20
    cmp     w21, #LIMIT
    cset    w1, lt
    bl      gtk_widget_set_sensitive
    ldp     x21, x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   change, .-change


    .section .note.GNU-stack,"",%progbits
