// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Report configure event geometry in the window title.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

    // GdkEventConfigure on LP64 begins with type, padding, window
    // pointer, a one-byte send_event flag and three bytes of padding.
    .equ    EVENT_X, 20
    .equ    EVENT_Y, 24
    .equ    EVENT_WIDTH, 28
    .equ    EVENT_HEIGHT, 32

    .section .text

    .p2align 2
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    gtk_start
    mov     w0, #GTK_WINDOW_TOPLEVEL
    bl      gtk_window_new
    mov     x19, x0
    mov     x0, x19
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #WIDTH
    mov     w2, #HEIGHT
    bl      gtk_window_set_default_size
    mov     x0, x19
    mov     w1, #GTK_WIN_POS_CENTER
    bl      gtk_window_set_position
    mov     x0, x19
    mov     w1, #(GDK_EXPOSURE_MASK | GDK_STRUCTURE_MASK)
    bl      gtk_widget_add_events
    mov     x0, x19
    adr     x1, .Lconfigure
    adr     x2, geometry
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.geometry,"ax",%progbits
    .p2align 2
// Borrow window x0 and GdkEventConfigure x1. Pass all seven snprintf
// arguments in registers. Update the title only on complete formatting.
// Return false in w0 for propagation. Volatile state changes.
    .type   geometry, %function
geometry:
    stp     x19, x30, [sp, #-16]!
    mov     x19, x0
    sub     sp, sp, #CAPACITY
    ldr     w3, [x1, #EVENT_X]
    ldr     w4, [x1, #EVENT_Y]
    ldr     w5, [x1, #EVENT_WIDTH]
    ldr     w6, [x1, #EVENT_HEIGHT]
    mov     x0, sp
    mov     x1, #CAPACITY
    adr     x2, .Lformat
    bl      snprintf
    cmp     w0, #CAPACITY
    b.hs    .Ldone
    mov     x0, x19
    mov     x1, sp
    bl      gtk_window_set_title
.Ldone:
    mov     w0, wzr
    add     sp, sp, #CAPACITY
    ldp     x19, x30, [sp], #16
    ret
    .size   geometry, .-geometry


    .section .note.GNU-stack,"",%progbits
