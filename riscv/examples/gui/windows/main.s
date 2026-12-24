# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       x86_64/examples/gui/gtk3/windows/windows.asm
# Description:  Combine a read-only text view with a vertical sidebar.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    gtk_start
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    mv      a0, s1
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, WIDTH
    li      a2, HEIGHT
    call    gtk_widget_set_size_request
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position
    mv      a0, s1
    mv      a1, zero
    call    gtk_window_set_resizable
    mv      a0, s1
    li      a1, 15
    call    gtk_container_set_border_width
    li      a0, 8
    li      a1, 4
    mv      a2, zero
    call    gtk_table_new
    mv      s2, a0
    li      a1, 3
    call    gtk_table_set_col_spacings

# Attach child s3 to table s2. Both axis options fit in a6 and a7.
# Put the two padding arguments in aligned stack slots.
    .macro  attach left, right, top, bottom, pad, flags
    mv      a0, s2
    mv      a1, s3
    li      a2, \left
    li      a3, \right
    li      a4, \top
    li      a5, \bottom
    li      a6, \flags
    mv      a7, a6
    li      t0, \pad
    addi    sp, sp, -16
    sd      t0, 0(sp)
    sd      t0, 8(sp)
    call    gtk_table_attach
    addi    sp, sp, 16
    .endm
    lla     a0, .Ltitle
    call    gtk_label_new
    mv      s4, a0
    fmv.w.x fa0, zero                # Top left, no scaling
    fmv.w.x fa1, zero
    fmv.w.x fa2, zero
    fmv.w.x fa3, zero
    call    gtk_alignment_new
    mv      s3, a0
    mv      a1, s4
    call    gtk_container_add
    attach  0, 1, 0, 1, 0, GTK_FILL

    call    gtk_text_view_new
    mv      s3, a0
    mv      a1, zero
    call    gtk_text_view_set_editable
    mv      a0, s3
    mv      a1, zero
    call    gtk_text_view_set_cursor_visible
    attach  0, 2, 1, 8, 1, (GTK_FILL|GTK_EXPAND)

    mv      a0, zero
    li      a1, 6
    call    gtk_vbox_new
    mv      s3, a0

# Each button is owned by the sidebar. Remember only the Close button.
    .macro  sidebar_button caption, pad
    lla     a0, \caption
    call    gtk_button_new_with_label
    mv      s4, a0
    li      a1, 75
    li      a2, 28
    call    gtk_widget_set_size_request
    mv      a0, s3
    mv      a1, s4
    mv      a2, zero
    mv      a3, zero
    li      a4, \pad
    call    gtk_box_pack_start
    .endm
    sidebar_button .Lactivate, 0
    sidebar_button .Lclose, 0
    mv      s5, s4
    sidebar_button .Lhelp, 0
    sidebar_button .Lok, 20
    attach  3, 4, 1, 8, 0, GTK_SHRINK
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    mv      a0, s5
    lla     a1, .Lclicked
    la      a2, gtk_main_quit
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
