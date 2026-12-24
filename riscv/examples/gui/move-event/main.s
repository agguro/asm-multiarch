# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Report configure event geometry in the window title.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 500
    .equ    HEIGHT, 300
    .section .rodata
.Ltitle:
    .asciz  "Simple"
.Ldestroy:
    .asciz  "destroy"

.Lconfigure:
    .asciz  "configure-event"
.Lformat:
    .asciz  "left: %d, top: %d, width: %d, height: %d"

    .equ    GDK_EXPOSURE_MASK, 1 << 1
    .equ    GDK_STRUCTURE_MASK, 1 << 15
    .equ    CAPACITY, 128

# GdkEventConfigure on LP64 begins with type, padding, window
# pointer, a one-byte send_event flag and three bytes of padding.
    .equ    EVENT_X, 20
    .equ    EVENT_Y, 24
    .equ    EVENT_WIDTH, 28
    .equ    EVENT_HEIGHT, 32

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
    li      a1, (GDK_EXPOSURE_MASK | GDK_STRUCTURE_MASK)
    call    gtk_widget_add_events
    mv      a0, s1
    lla     a1, .Lconfigure
    lla     a2, geometry
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.geometry,"ax",@progbits
    .p2align 2
# Borrow window a0 and GdkEventConfigure a1. Pass all seven snprintf
# arguments in registers. Update the title only on complete formatting.
# Return false in a0 for propagation. Volatile state changes.
    .type   geometry, @function
geometry:
    addi    sp, sp, -16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    mv      s1, a0
    addi    sp, sp, -CAPACITY
    lw      a3, EVENT_X(a1)
    lw      a4, EVENT_Y(a1)
    lw      a5, EVENT_WIDTH(a1)
    lw      a6, EVENT_HEIGHT(a1)
    mv      a0, sp
    li      a1, CAPACITY
    lla     a2, .Lformat
    call    snprintf
    li      t6, CAPACITY
    bgeu    a0, t6, .Ldone
    mv      a0, s1
    mv      a1, sp
    call    gtk_window_set_title
.Ldone:
    mv      a0, zero
    addi    sp, sp, CAPACITY
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   geometry, .-geometry


    .section .note.GNU-stack,"",@progbits
