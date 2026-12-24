# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Share a signed counter between two GTK 3 button callbacks.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "increase - decrease"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lplus:
    .asciz  "+"
.Lminus:
    .asciz  "-"
.Lformat:
    .asciz  "%ld"
.Lpath:
    .asciz  "../gtk3/resources/pictures/logo.png"

    .section .bss
    .balign 8
.Lcount:
    .skip   8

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

    lla     a0, .Lpath
    mv      a1, zero
    call    gdk_pixbuf_new_from_file
    beqz    a0, .Llayout
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_window_set_icon
    mv      a0, s2
    call    g_object_unref
.Llayout:
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    mv      a0, zero
    call    gtk_label_new
    mv      s3, a0
    mv      a1, a0
    call    refresh
    mv      a0, s2
    mv      a1, s3
    li      a2, 190
    li      a3, 58
    call    gtk_fixed_put

# Connect each button to the same label s3 using a different callback.
    .macro  button caption, y, callback
    lla     a0, \caption
    call    gtk_button_new_with_label
    mv      s4, a0
    li      a1, 80
    li      a2, 35
    call    gtk_widget_set_size_request
    mv      a0, s2
    mv      a1, s4
    li      a2, 50
    li      a3, \y
    call    gtk_fixed_put
    mv      a0, s4
    lla     a1, .Lclicked
    lla     a2, \callback
    mv      a3, s3
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    .endm
    button  .Lplus, 20, Increase
    button  .Lminus, 80, Decrease
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.counter,"ax",@progbits
    .p2align 2
# Both handlers ignore button a0 and borrow label a1. The counter wraps
# at 64 bits. Tail-call refresh, void return and volatile state changes.
    .type   Increase, @function
Increase:
    lla     a2, .Lcount
    ld      a3, 0(a2)
    addi    a3, a3, 1
    sd      a3, 0(a2)
    tail    refresh
    .size   Increase, .-Increase

    .type   Decrease, @function
Decrease:
    lla     a2, .Lcount
    ld      a3, 0(a2)
    addi    a3, a3, -1
    sd      a3, 0(a2)
    tail    refresh
    .size   Decrease, .-Decrease

# Format signed long into 32 local bytes, including sign and terminator.
# Label a1 copies the result. Void return, volatile registers.
    .type   refresh, @function
refresh:
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    mv      s1, a1
    addi    a0, sp, 16
    li      a1, 32
    lla     a2, .Lformat
    lla     a3, .Lcount
    ld      a3, 0(a3)
    call    snprintf
    li      t6, 32
    bgeu    a0, t6, .Ldone
    mv      a0, s1
    addi    a1, sp, 16
    call    gtk_label_set_text
.Ldone:
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 48
    ret
    .size   refresh, .-refresh


    .section .note.GNU-stack,"",@progbits
