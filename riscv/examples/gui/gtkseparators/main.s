# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Place a horizontal separator between wrapped text labels.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 200
    .equ    HEIGHT, 10
    .section .rodata
.Ltitle:
    .asciz  "GtkSeparators"
.Ldestroy:
    .asciz  "destroy"

.Lzinc:
    .ascii  "Zinc is a moderately reactive, blue gray metal that tarnishes in moist air\n"
    .ascii  "and burns in air with a bright bluish-green flame, giving off fumes of zinc oxide.\n"
    .ascii  "It reacts with acids, alkalis and other non-metals. If not completely pure, \n"
    .asciz  "zinc reacts with dilute acids to release hydrogen."
.Lcopper:
    .ascii  "Copper is an essential trace nutrient to all high plants and animals. In animals, \n"
    .ascii  "including humans, it is found primarily in the bloodstream, as a co-factor in various \n"
    .ascii  "enzymes, and in copper-based pigments. \n"
    .asciz  "However, in sufficient amounts, copper can be poisonous and even fatal to organisms."

    .equ    GTK_ORIENTATION_HORIZONTAL, 0
    .equ    GTK_ORIENTATION_VERTICAL, 1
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
    mv      a0, s1
    mv      a1, zero
    call    gtk_window_set_resizable
    mv      a0, s1
    li      a1, 20
    call    gtk_container_set_border_width
    li      a0, GTK_ORIENTATION_VERTICAL
    li      a1, 1
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add

    lla     a0, .Lzinc
    call    pack_label
    li      a0, GTK_ORIENTATION_HORIZONTAL
    call    gtk_separator_new
    mv      a1, a0
    mv      a0, s2
    mv      a2, zero
    li      a3, 1
    li      a4, 10                  # Pad both sides of the separator
    call    gtk_box_pack_start
    lla     a0, .Lcopper
    call    pack_label
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Private helper. Pack wrapped text a0 in vertical box s2.
# The box owns the label. Void return, volatile state changes.
    .type   pack_label, @function
pack_label:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_label_new
    mv      s1, a0
    li      a1, 1
    call    gtk_label_set_line_wrap
    mv      a0, s2
    mv      a1, s1
    mv      a2, zero
    li      a3, 1
    mv      a4, zero
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    gtk_box_pack_start
    .size   pack_label, .-pack_label


    .section .note.GNU-stack,"",@progbits
