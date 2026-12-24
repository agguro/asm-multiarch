# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Place three buttons in a GtkFixed container.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 290
    .equ    HEIGHT, 200
    .section .rodata
.Ltitle:
    .asciz  "gtkfixed"
.Ldestroy:
    .asciz  "destroy"

.Lfirst:
    .asciz  "button1"
.Lsecond:
    .asciz  "button2"
.Lthird:
    .asciz  "button3"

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
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add

# Preserve insertion order independently of distance from the origin.
    lla     a0, .Lfirst
    li      a1, 150
    li      a2, 50
    call    place
    lla     a0, .Lsecond
    li      a1, 15
    li      a2, 15
    call    place
    lla     a0, .Lthird
    li      a1, 100
    li      a2, 100
    call    place
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Private helper. a0 caption, a1 and a2 upper-left offsets in container
# s2. Add an 80 by 35 button. Void return, volatile state changes.
    .type   place, @function
place:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    sw      a1, 16(sp)
    sw      a2, 20(sp)
    call    gtk_button_new_with_label
    mv      s1, a0
    mv      a1, a0
    mv      a0, s2
    lw      a2, 16(sp)
    lw      a3, 20(sp)
    call    gtk_fixed_put
    mv      a0, s1
    li      a1, 80
    li      a2, 35
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 32
    tail    gtk_widget_set_size_request
    .size   place, .-place


    .section .note.GNU-stack,"",@progbits
