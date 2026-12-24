// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Push a message for each button click on a GtkStatusbar.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
// Linux initial stack supplies arguments. x19 retains the window until
// destruction. Exit zero on close or one on initialization failure.
    .global _start
    .type   _start, %function
_start:
    adr     x0, .Llang
    adr     x1, .Llocale
    mov     w2, #1                  // Overwrite LANG in this process only
    bl      setenv
    cbnz    w0, .Lunavailable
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
    gtk_set_logo
    mov     w0, #GTK_ORIENTATION_VERTICAL
    mov     w1, #2
    bl      gtk_box_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add

// Give the spare height to the button area to keep the bar at the bottom.
    bl      gtk_fixed_new
    mov     x21, x0
    mov     x1, x0
    mov     x0, x20
    mov     w2, #1
    mov     w3, #1
    mov     w4, #1
    bl      gtk_box_pack_start
    bl      gtk_statusbar_new
    mov     x22, x0
    adr     x1, .Lcontext
    bl      gtk_statusbar_get_context_id
    adr     x1, .Lcontext_id
    str     w0, [x1]
    mov     x0, x20
    mov     x1, x22
    mov     w2, wzr
    mov     w3, #1
    mov     w4, #1
    bl      gtk_box_pack_start
    adr     x0, .Lok
    mov     w1, #50
    bl      add_button
    adr     x0, .Lapply
    mov     w1, #150
    bl      add_button
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

// Private helper. Create a button with label x0 at horizontal offset w1
// inside x21. Pass bar x22 as callback data. Return handler ID in x0.
// AAPCS64 volatile state changes.
    .type   add_button, %function
add_button:
    stp     x19, x30, [sp, #-16]!
    mov     w19, w1
    bl      gtk_button_new_with_label
    mov     w2, w19
    mov     x19, x0
    mov     x1, x0
    mov     x0, x21
    mov     w3, #50
    bl      gtk_fixed_put
    mov     x0, x19
    adr     x1, .Lclicked
    adr     x2, pressed
    mov     x3, x22
    mov     x4, xzr
    mov     w5, wzr
    ldp     x19, x30, [sp], #16
    b       g_signal_connect_data
    .size   add_button, .-add_button

    .section .text.pressed,"ax",%progbits
    .p2align 2
// Click callback x0 button, x1 borrowed bar. Each invocation has an
// aligned local buffer. Ignore failed or truncated formatting. Void
// return, AAPCS64 volatile state changes.
    .type   pressed, %function
pressed:
    stp     x19, x30, [sp, #-16]!
    sub     sp, sp, #CAPACITY
    mov     x19, x1
    bl      gtk_button_get_label
    mov     x3, x0
    mov     x0, sp
    mov     x1, #CAPACITY
    adr     x2, .Lformat
    bl      snprintf
    cmp     w0, #CAPACITY
    b.hs    .Ldone
    mov     x0, x19
    adr     x1, .Lcontext_id
    ldr     w1, [x1]
    mov     x2, sp
    bl      gtk_statusbar_push
.Ldone:
    add     sp, sp, #CAPACITY
    ldp     x19, x30, [sp], #16
    ret
    .size   pressed, .-pressed


    .section .note.GNU-stack,"",%progbits
