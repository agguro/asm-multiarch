// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Connect and disconnect a button callback by handler ID.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    adr     x0, .Lbutton
    bl      gtk_button_new_with_label
    mov     x21, x0
    mov     w1, #80
    mov     w2, #30
    bl      gtk_widget_set_size_request
    mov     x0, x20
    mov     x1, x21
    mov     w2, #30
    mov     w3, #50
    bl      gtk_fixed_put

// Activate before installing the toggle callback to avoid a second
// initial connection. x21 is the target button passed as user data.
    adr     x0, .Lcheck
    bl      gtk_check_button_new_with_label
    mov     x22, x0
    mov     w1, #1
    bl      gtk_toggle_button_set_active
    mov     x0, x20
    mov     x1, x22
    mov     w2, #130
    mov     w3, #50
    bl      gtk_fixed_put
    mov     x0, x21
    bl      connect_button
    mov     x0, x22
    adr     x1, .Lclicked
    adr     x2, toggle
    mov     x3, x21
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Connect button x0 once. Store its full gulong handler identifier.
// Void return, AAPCS64 volatile state changes.
    .type   connect_button, %function
connect_button:
    stp     x29, x30, [sp, #-16]!
    adr     x1, .Lclicked
    adr     x2, report
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    adr     x1, .Lhandler
    str     x0, [x1]
    ldp     x29, x30, [sp], #16
    ret
    .size   connect_button, .-connect_button

// Ignore button and context. Print once per click, void return.
    .type   report, %function
report:
    adr     x0, .Lmessage
    b       g_print
    .size   report, .-report

// x0 checkbox, x1 target. Keep exactly one handler when enabled.
// Clear the ID before disconnecting. Void, volatile registers and NZCV.
    .type   toggle, %function
toggle:
    stp     x1, x30, [sp, #-16]!
    bl      gtk_toggle_button_get_active
    mov     w3, w0
    ldp     x0, x30, [sp], #16
    adr     x2, .Lhandler
    ldr     x1, [x2]
    cbz     w3, .Ldisconnect
    cbz     x1, connect_button
    ret
.Ldisconnect:
    cbz     x1, .Ldone
    str     xzr, [x2]
    b       g_signal_handler_disconnect
.Ldone:
    ret
    .size   toggle, .-toggle


    .section .note.GNU-stack,"",%progbits
