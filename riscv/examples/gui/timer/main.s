# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       x86_64/examples/gui/gtk3/timer/timer.asm
# Description:  Gate periodic GLib timeout output with a GTK checkbox.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    lla     a0, .Lcheck
    call    gtk_check_button_new_with_label
    mv      s3, a0
    mv      a1, zero
    call    gtk_toggle_button_set_active
    mv      a0, s2
    mv      a1, s3
    li      a2, 130
    li      a3, 50
    call    gtk_fixed_put
    mv      a0, s3
    lla     a1, .Lclicked
    lla     a2, toggle
    mv      a3, s1
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data

# Schedule one repeating timer even while output is disabled.
    li      a0, INTERVAL_MS
    lla     a1, tick
    mv      a2, s3
    call    g_timeout_add
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.callbacks,"ax",@progbits
    .p2align 2
# Poll checkbox a0. Print only when checked. Return true in a0 in
# either state so GLib retains the timer. Volatile state changes.
    .type   tick, @function
tick:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    call    gtk_toggle_button_get_active
    beqz    a0, .Lkeep
    lla     a0, .Lmessage
    call    g_print
.Lkeep:
    li      a0, 1
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   tick, .-tick

# Borrow checkbox a0 and window a1. Update the title immediately.
# Void return, LP64D volatile state changes.
    .type   toggle, @function
toggle:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_toggle_button_get_active
    mv      t0, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    lla     a1, .Ltitle
    beqz    t0, .Lset
    lla     a1, .Lactive
.Lset:
    tail    gtk_window_set_title
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",@progbits
