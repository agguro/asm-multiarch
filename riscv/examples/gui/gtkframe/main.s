# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Compare GtkFrame shadow settings in a homogeneous GtkTable.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 400
    .section .rodata
.Ltitle:
    .asciz  "GtkFrame"
.Ldestroy:
    .asciz  "destroy"

.Lin:
    .asciz  "Shadow In"
.Lout:
    .asciz  "Shadow Out"
.Letched_in:
    .asciz  "Shadow Etched In"
.Letched_out:
    .asciz  "Shadow Etched Out"

    .equ    GTK_SHADOW_OUT, 2
    .equ    GTK_SHADOW_ETCHED_IN, 3
    .equ    GTK_SHADOW_ETCHED_OUT, 4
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
    call    gtk_window_set_default_size
    mv      a0, s1
    li      a1, GTK_WIN_POS_CENTER
    call    gtk_window_set_position
    gtk_set_logo

# A homogeneous four by four table leaves one cell around the frames.
    li      a0, 4
    li      a1, 4
    li      a2, 1
    call    gtk_table_new
    mv      s2, a0
    li      a1, 10
    call    gtk_table_set_row_spacings
    mv      a0, s2
    li      a1, 10
    call    gtk_table_set_col_spacings
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add

    lla     a0, .Lin
    li      a1, FIRST_SHADOW
    li      a2, 1
    li      a3, 1
    call    frame
    lla     a0, .Lout
    li      a1, GTK_SHADOW_OUT
    li      a2, 2
    li      a3, 1
    call    frame
    lla     a0, .Letched_in
    li      a1, GTK_SHADOW_ETCHED_IN
    li      a2, 1
    li      a3, 2
    call    frame
    lla     a0, .Letched_out
    li      a1, GTK_SHADOW_ETCHED_OUT
    li      a2, 2
    li      a3, 2
    call    frame
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Private helper. a0 caption, a1 shadow, a2 column, a3 row, s2 table.
# Check the actual property since themes may render styles alike.
# Attach one child or exit 1 on mismatch. Void, volatile state changes.
    .type   frame, @function
frame:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    sw      a2, 16(sp)
    sw      a3, 20(sp)
    sw      a1, 24(sp)
    call    gtk_frame_new
    mv      s1, a0
    lw      a1, 24(sp)
    call    gtk_frame_set_shadow_type
    mv      a0, s1
    call    gtk_frame_get_shadow_type
    lw      a1, 24(sp)
    bne     a0, a1, .Lunavailable
    mv      a0, s2
    mv      a1, s1
    lw      a2, 16(sp)
    lw      a4, 20(sp)
    addi    a3, a2, 1               # Right and bottom are exclusive
    addi    a5, a4, 1
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    tail    gtk_table_attach_defaults
    .size   frame, .-frame


    .section .note.GNU-stack,"",@progbits
