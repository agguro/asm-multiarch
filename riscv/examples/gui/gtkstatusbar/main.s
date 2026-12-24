# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Push a message for each button click on a GtkStatusbar.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 280
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "GtkStatusbar"
.Ldestroy:
    .asciz  "destroy"

.Llang:
    .asciz  "LANG"
.Llocale:
    .asciz  "C"
.Lclicked:
    .asciz  "clicked"
.Lok:
    .asciz  "OK"
.Lapply:
    .asciz  "APPLY"
.Lcontext:
    .asciz  "click_context"
.Lformat:
    .asciz  "Button %s clicked"

    .equ    GTK_ORIENTATION_VERTICAL, 1
    .equ    CAPACITY, 256
    .section .bss
    .balign 4
.Lcontext_id:
    .skip   4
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
    li      a0, GTK_ORIENTATION_VERTICAL
    li      a1, 2
    call    gtk_box_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add

# Give the spare height to the button area to keep the bar at the bottom.
    call    gtk_fixed_new
    mv      s3, a0
    mv      a1, a0
    mv      a0, s2
    li      a2, 1
    li      a3, 1
    li      a4, 1
    call    gtk_box_pack_start
    call    gtk_statusbar_new
    mv      s4, a0
    lla     a1, .Lcontext
    call    gtk_statusbar_get_context_id
    lla     a1, .Lcontext_id
    sw      a0, 0(a1)
    mv      a0, s2
    mv      a1, s4
    mv      a2, zero
    li      a3, 1
    li      a4, 1
    call    gtk_box_pack_start
    lla     a0, .Lok
    li      a1, 50
    call    add_button
    lla     a0, .Lapply
    li      a1, 150
    call    add_button
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Private helper. Create a button with label a0 at horizontal offset a1
# inside s3. Pass bar s4 as callback data. Return handler ID in a0.
# LP64D volatile state changes.
    .type   add_button, @function
add_button:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    mv      s1, a1
    call    gtk_button_new_with_label
    mv      a2, s1
    mv      s1, a0
    mv      a1, a0
    mv      a0, s3
    li      a3, 50
    call    gtk_fixed_put
    mv      a0, s1
    lla     a1, .Lclicked
    lla     a2, pressed
    mv      a3, s4
    mv      a4, zero
    mv      a5, zero
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    tail    g_signal_connect_data
    .size   add_button, .-add_button

    .section .text.pressed,"ax",@progbits
    .p2align 2
# Click callback a0 button, a1 borrowed bar. Each invocation has an
# aligned local buffer. Ignore failed or truncated formatting. Void
# return, LP64D volatile state changes.
    .type   pressed, @function
pressed:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    addi    sp, sp, -CAPACITY
    mv      s1, a1
    call    gtk_button_get_label
    mv      a3, a0
    mv      a0, sp
    li      a1, CAPACITY
    lla     a2, .Lformat
    call    snprintf
    li      t6, CAPACITY
    bgeu    a0, t6, .Ldone
    mv      a0, s1
    lla     a1, .Lcontext_id
    lw      a1, 0(a1)
    mv      a2, sp
    call    gtk_statusbar_push
.Ldone:
    addi    sp, sp, CAPACITY
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   pressed, .-pressed


    .section .note.GNU-stack,"",@progbits
