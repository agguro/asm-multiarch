# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Reflect entry edits in a live GTK 3 preview label.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 400
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkEntry"
.Ldestroy:
    .asciz  "destroy"

.Lname:
    .asciz  "Name: "
.Lok:
    .asciz  "OK"
.Lpreview:
    .asciz  "(Your text will appear here)"
.Lchanged:
    .asciz  "changed"

    .equ    HORIZONTAL, 0
    .equ    VERTICAL, 1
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
    li      a1, 15
    call    gtk_container_set_border_width
    li      a0, VERTICAL
    li      a1, 15
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    li      a0, HORIZONTAL
    li      a1, 8
    call    gtk_box_new
    mv      s3, a0
    lla     a0, .Lname
    call    gtk_label_new
    mv      a1, a0
    mv      a0, s3
    call    pack

# Only the entry expands to fill the row.
    call    gtk_entry_new
    mv      s4, a0
    mv      a1, a0
    mv      a0, s3
    li      a2, 1
    li      a3, 1
    mv      a4, zero
    call    gtk_box_pack_start
    lla     a0, .Lok
    call    gtk_button_new_with_label
    mv      a1, a0
    mv      a0, s3
    call    pack
    mv      a0, s2
    mv      a1, s3
    call    pack

    lla     a0, .Lpreview
    call    gtk_label_new
    mv      s5, a0
    mv      a1, a0
    mv      a0, s2
    mv      a2, zero
    mv      a3, zero
    li      a4, 10
    call    gtk_box_pack_start
    mv      a0, s4
    lla     a1, .Lchanged
    lla     a2, on_entry_changed
    mv      a3, s5
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Pack child a1 into box a0 at natural size. Void, volatile state changes.
    .type   pack, @function
pack:
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    tail    gtk_box_pack_start
    .size   pack, .-pack

# a0 entry, a1 preview. Copy the borrowed text before the next change.
# Void return, LP64D volatile state changes.
    .type   on_entry_changed, @function
on_entry_changed:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_entry_get_text
    mv      a1, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    gtk_label_set_text
    .size   on_entry_changed, .-on_entry_changed


    .section .note.GNU-stack,"",@progbits
