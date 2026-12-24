# =============================================================================
# Project:      asm-linux-maintenance
# File:         drag.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK example)
# Description:  Convert a single left press into a top-level move request.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    GDK_BUTTON_PRESS, 4
    .equ    LEFT_BUTTON, 1
# GTK 3 GdkEventButton on LP64 aligns pointers and doubles to eight.
# After time come x, y, axes, state, button, device and root coordinates.
    .equ    EVENT_TYPE, 0
    .equ    EVENT_TIME, 20
    .equ    EVENT_BUTTON, 52
    .equ    EVENT_ROOT_X, 64
    .equ    EVENT_ROOT_Y, 72

    .section .text
    .p2align 2
# a0 widget, a1 borrowed event. Return true even for ignored presses.
# Preserve the event across the top-level lookup. Volatile state changes.
    .type   drag, @function
drag:
    lw      a2, EVENT_TYPE(a1)
    li      t6, GDK_BUTTON_PRESS
    bne     a2, t6, .Lhandled
    lw      a2, EVENT_BUTTON(a1)
    li      t6, LEFT_BUTTON
    bne     a2, t6, .Lhandled
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_widget_get_toplevel
    ld      a5, 0(sp)
    lw      a1, EVENT_BUTTON(a5)
    fld     ft0, EVENT_ROOT_X(a5)
    fld     ft1, EVENT_ROOT_Y(a5)
    fcvt.w.d a2, ft0, rtz                  # Truncate toward zero on both axes
    fcvt.w.d a3, ft1, rtz
    lw      a4, EVENT_TIME(a5)
    call    gtk_window_begin_move_drag
    ld      ra, 8(sp)
    addi    sp, sp, 16
.Lhandled:
    li      a0, 1
    ret
    .size   drag, .-drag
