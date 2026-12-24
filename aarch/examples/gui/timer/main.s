// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Source:       x86_64/examples/gui/gtk3/timer/timer.asm
// Description:  Gate periodic GLib timeout output with a GTK checkbox.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "timer inactive"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lcheck:
    .asciz  "toggle timer"
.Lactive:
    .asciz  "timer active"
.Lmessage:
    .asciz  "timer active\n"
    .equ    INTERVAL_MS, 1000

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
    bl      gtk_fixed_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    adr     x0, .Lcheck
    bl      gtk_check_button_new_with_label
    mov     x21, x0
    mov     w1, wzr
    bl      gtk_toggle_button_set_active
    mov     x0, x20
    mov     x1, x21
    mov     w2, #130
    mov     w3, #50
    bl      gtk_fixed_put
    mov     x0, x21
    adr     x1, .Lclicked
    adr     x2, toggle
    mov     x3, x19
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data

// Schedule one repeating timer even while output is disabled.
    mov     w0, #INTERVAL_MS
    adr     x1, tick
    mov     x2, x21
    bl      g_timeout_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.callbacks,"ax",%progbits
    .p2align 2
// Poll checkbox x0. Print only when checked. Return true in w0 in
// either state so GLib retains the timer. Volatile state changes.
    .type   tick, %function
tick:
    stp     x29, x30, [sp, #-16]!
    bl      gtk_toggle_button_get_active
    cbz     w0, .Lkeep
    adr     x0, .Lmessage
    bl      g_print
.Lkeep:
    mov     w0, #1
    ldp     x29, x30, [sp], #16
    ret
    .size   tick, .-tick

// Borrow checkbox x0 and window x1. Update the title immediately.
// Void return, AAPCS64 volatile state changes.
    .type   toggle, %function
toggle:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_toggle_button_get_active
    cmp     w0, #0
    ldp     x0, x30, [sp], #16
    adr     x1, .Ltitle
    adr     x2, .Lactive
    csel    x1, x2, x1, ne
    b       gtk_window_set_title
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",%progbits
