# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Anchor a button row with nested GtkAlignment widgets.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 300
    .equ    HEIGHT, 250
    .section .rodata
.Ltitle:
    .asciz  "GtkAlignment"
.Ldestroy:
    .asciz  "destroy"

.Lok:
    .asciz  "OK"
.Lclose:
    .asciz  "Close"
    .balign 4
.Lone:
    .float  1.0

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
    mv      a0, s1
    li      a1, 10
    call    gtk_container_set_border_width
    li      a0, 1                   # Vertical box
    mv      a1, zero
    call    gtk_box_new
    mv      s2, a0
    mv      a0, zero                # Horizontal row
    li      a1, 5
    call    gtk_box_new
    mv      s3, a0

# LP64D passes four gfloat arguments in fa0..fa3. Bottom-align the
# outer child and stretch only its width. Right-align the inner row.
    fmv.w.x fa0, zero
    lla     t0, .Lone
    flw     fa1, 0(t0)
    fmv.s   fa2, fa1
    fmv.w.x fa3, zero
    call    gtk_alignment_new
    mv      s4, a0
    lla     t0, .Lone
    flw     fa0, 0(t0)
    fmv.w.x fa1, zero
    fmv.w.x fa2, zero
    fmv.w.x fa3, zero
    call    gtk_alignment_new
    mv      s5, a0
    lla     a0, .Lok
    call    pack_button
    lla     a0, .Lclose
    call    pack_button
    mv      a0, s5
    mv      a1, s3
    call    gtk_container_add
    mv      a0, s4
    mv      a1, s5
    call    gtk_container_add
    mv      a0, s2
    mv      a1, s4
    li      a2, 1
    li      a3, 1
    mv      a4, zero
    call    gtk_box_pack_start
    mv      a0, s1
    mv      a1, s2
    call    gtk_container_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Private helper. a0 label, s3 borrowed row. Append one non-expanding
# button owned by the row. Void return, volatile registers.
    .type   pack_button, @function
pack_button:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_button_new_with_label
    mv      s1, a0
    li      a1, 70
    li      a2, 30
    call    gtk_widget_set_size_request
    mv      a0, s3
    mv      a1, s1
    mv      a2, zero
    mv      a3, zero
    mv      a4, zero
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    gtk_box_pack_start
    .size   pack_button, .-pack_button


    .section .note.GNU-stack,"",@progbits
