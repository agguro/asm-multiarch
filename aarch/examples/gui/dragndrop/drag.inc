// =============================================================================
// Project:      asm-linux-maintenance
// File:         drag.inc
// Author:       Roberto Aguas Guerreiro [agguro] (original GTK example)
// Description:  Convert a single left press into a top-level move request.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    GDK_BUTTON_PRESS, 4
    .equ    LEFT_BUTTON, 1
// GTK 3 GdkEventButton on LP64 aligns pointers and doubles to eight.
// After time come x, y, axes, state, button, device and root coordinates.
    .equ    EVENT_TYPE, 0
    .equ    EVENT_TIME, 20
    .equ    EVENT_BUTTON, 52
    .equ    EVENT_ROOT_X, 64
    .equ    EVENT_ROOT_Y, 72

    .section .text
    .p2align 2
// x0 widget, x1 borrowed event. Return true even for ignored presses.
// Preserve the event across the top-level lookup. Volatile state changes.
    .type   drag, %function
drag:
    ldr     w2, [x1, #EVENT_TYPE]
    cmp     w2, #GDK_BUTTON_PRESS
    b.ne    .Lhandled
    ldr     w2, [x1, #EVENT_BUTTON]
    cmp     w2, #LEFT_BUTTON
    b.ne    .Lhandled
    stp     x1, x30, [sp, #-16]!
    bl      gtk_widget_get_toplevel
    ldr     x5, [sp]
    ldr     w1, [x5, #EVENT_BUTTON]
    ldr     d0, [x5, #EVENT_ROOT_X]
    ldr     d1, [x5, #EVENT_ROOT_Y]
    fcvtzs  w2, d0                  // Truncate toward zero on both axes
    fcvtzs  w3, d1
    ldr     w4, [x5, #EVENT_TIME]
    bl      gtk_window_begin_move_drag
    ldr     x30, [sp, #8]
    add     sp, sp, #16
.Lhandled:
    mov     w0, #1
    ret
    .size   drag, .-drag
