# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Convert a linear index into GtkTable attachment coordinates
#               for a four-by-four calculator keypad layout.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    SIDE, 4
    .section .rodata
.Ltitle:
    .asciz  "GtkTable"
.Ldestroy:
    .asciz  "destroy"
.Llang:
    .asciz  "LANG"
.Llocale:
    .asciz  "C"
.Lvalues:
    .ascii  "789/456*123-0.=+"
.Lend_values:
    .section .bss
.Lcaption:
    .skip   2                       # One character and a permanent NUL

    .section .text

    .p2align 2
# Linux initial stack supplies arguments. s1 retains the window until
# destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, @function
_start:
    lla     a0, .Llang
    lla     a1, .Llocale
    li      a2, 1                   # Overwrite LANG in this process only
    call    setenv
    bnez    a0, .Lunavailable
    gtk_start
    li      a0, GTK_WINDOW_TOPLEVEL
    call    gtk_window_new
    mv      s1, a0
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, 250
    li      a2, 180
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, 5
    call    gtk_container_set_border_width

    li      a0, SIDE
    li      a1, SIDE
    li      a2, 1
    call    gtk_table_new
    mv      s2, a0
    li      a1, 2
    call    gtk_table_set_row_spacings
    mv      a0, s2
    li      a1, 2
    call    gtk_table_set_col_spacings

# GTK copies each caption. Divide the linear index by the row width
# for the top edge and recover the remainder for the left edge.
    lla     s3, .Lvalues
    mv      s4, zero
.Lbutton:
    add     t0, s3, s4
    lbu     a1, 0(t0)
    lla     a0, .Lcaption
    sb      a1, 0(a0)
    call    gtk_button_new_with_label
    mv      a1, a0
    mv      a0, s2
    li      a3, SIDE
    divu    a4, s4, a3
    remu    a2, s4, a3
    addi    a3, a2, 1
    addi    a5, a4, 1
    call    gtk_table_attach_defaults
    addi    s4, s4, 1
    lla     t6, .Lend_values
    sub     t6, t6, s3
    bltu    s4, t6, .Lbutton
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
