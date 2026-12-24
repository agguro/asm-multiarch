// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Source:       x86_64/examples/gui/gtk3/windows/windows.asm
// Description:  Combine a read-only text view with a vertical sidebar.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 300
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "Windows"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lactivate:
    .asciz  "Activate"
.Lclose:
    .asciz  "Close"
.Lhelp:
    .asciz  "Help"
.Lok:
    .asciz  "OK"
    .equ    GTK_EXPAND, 1
    .equ    GTK_SHRINK, 2
    .equ    GTK_FILL, 4

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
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
    bl      gtk_widget_set_size_request
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    mov     x0, x19
    mov     w1, wzr
    bl      gtk_window_set_resizable
    mov     x0, x19
    mov     w1, #15
    bl      gtk_container_set_border_width
    mov     w0, #8
    mov     w1, #4
    mov     w2, wzr
    bl      gtk_table_new
    mov     x20, x0
    mov     w1, #3
    bl      gtk_table_set_col_spacings

// Attach child x21 to table x20. Both axis options fit in w6 and w7.
// Put the two padding arguments in aligned stack slots.
    .macro  attach left, right, top, bottom, pad, flags
    mov     x0, x20
    mov     x1, x21
    mov     w2, #\left
    mov     w3, #\right
    mov     w4, #\top
    mov     w5, #\bottom
    mov     w6, #\flags
    mov     w7, w6
    mov     x8, #\pad
    stp     x8, x8, [sp, #-16]!
    bl      gtk_table_attach
    add     sp, sp, #16
    .endm
    adr     x0, .Ltitle
    bl      gtk_label_new
    mov     x22, x0
    fmov    s0, wzr                 // Top left, no scaling
    fmov    s1, wzr
    fmov    s2, wzr
    fmov    s3, wzr
    bl      gtk_alignment_new
    mov     x21, x0
    mov     x1, x22
    bl      gtk_container_add
    attach  0, 1, 0, 1, 0, GTK_FILL

    bl      gtk_text_view_new
    mov     x21, x0
    mov     w1, wzr
    bl      gtk_text_view_set_editable
    mov     x0, x21
    mov     w1, wzr
    bl      gtk_text_view_set_cursor_visible
    attach  0, 2, 1, 8, 1, (GTK_FILL|GTK_EXPAND)

    mov     w0, wzr
    mov     w1, #6
    bl      gtk_vbox_new
    mov     x21, x0

// Each button is owned by the sidebar. Remember only the Close button.
    .macro  sidebar_button caption, pad
    adr     x0, \caption
    bl      gtk_button_new_with_label
    mov     x22, x0
    mov     w1, #75
    mov     w2, #28
    bl      gtk_widget_set_size_request
    mov     x0, x21
    mov     x1, x22
    mov     w2, wzr
    mov     w3, wzr
    mov     w4, #\pad
    bl      gtk_box_pack_start
    .endm
    sidebar_button .Lactivate, 0
    sidebar_button .Lclose, 0
    mov     x23, x22
    sidebar_button .Lhelp, 0
    sidebar_button .Lok, 20
    attach  3, 4, 1, 8, 0, GTK_SHRINK
    mov     x0, x19
    mov     x1, x20
    bl      gtk_container_add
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
