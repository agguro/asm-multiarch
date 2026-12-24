# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro]
# Description:  Connect and disconnect a button callback by handler ID.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .equ    WIDTH, 250
    .equ    HEIGHT, 150
    .section .rodata
.Ltitle:
    .asciz  "Disconnect"
.Ldestroy:
    .asciz  "destroy"

.Lclicked:
    .asciz  "clicked"
.Lbutton:
    .asciz  "Click"
.Lcheck:
    .asciz  "Connect"
.Lmessage:
    .asciz  "Clicked\n"

    .section .bss
    .balign 8
.Lhandler:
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

    call    gtk_fixed_new
    mv      s2, a0
    mv      a1, a0
    mv      a0, s1
    call    gtk_container_add
    lla     a0, .Lbutton
    call    gtk_button_new_with_label
    mv      s3, a0
    li      a1, 80
    li      a2, 30
    call    gtk_widget_set_size_request
    mv      a0, s2
    mv      a1, s3
    li      a2, 30
    li      a3, 50
    call    gtk_fixed_put

# Activate before installing the toggle callback to avoid a second
# initial connection. s3 is the target button passed as user data.
    lla     a0, .Lcheck
    call    gtk_check_button_new_with_label
    mv      s4, a0
    li      a1, 1
    call    gtk_toggle_button_set_active
    mv      a0, s2
    mv      a1, s4
    li      a2, 130
    li      a3, 50
    call    gtk_fixed_put
    mv      a0, s3
    call    connect_button
    mv      a0, s4
    lla     a1, .Lclicked
    lla     a2, toggle
    mv      a3, s3
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

# Connect button a0 once. Store its full gulong handler identifier.
# Void return, LP64D volatile state changes.
    .type   connect_button, @function
connect_button:
    addi    sp, sp, -16
    sd      s11, 0(sp)
    sd      ra, 8(sp)
    lla     a1, .Lclicked
    lla     a2, report
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    lla     a1, .Lhandler
    sd      a0, 0(a1)
    ld      s11, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   connect_button, .-connect_button

# Ignore button and context. Print once per click, void return.
    .type   report, @function
report:
    lla     a0, .Lmessage
    tail    g_print
    .size   report, .-report

# a0 checkbox, a1 target. Keep exactly one handler when enabled.
# Clear the ID before disconnecting. Void, volatile registers.
    .type   toggle, @function
toggle:
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      ra, 8(sp)
    call    gtk_toggle_button_get_active
    mv      a3, a0
    ld      a0, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    lla     a2, .Lhandler
    ld      a1, 0(a2)
    beqz    a3, .Ldisconnect
    beqz    a1, connect_button
    ret
.Ldisconnect:
    beqz    a1, .Ldone
    sd      zero, 0(a2)
    tail    g_signal_handler_disconnect
.Ldone:
    ret
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",@progbits
