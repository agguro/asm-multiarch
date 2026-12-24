// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Share a signed counter between two GTK 3 button callbacks.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

    adr     x0, .Lpath
    mov     x1, xzr
    bl      gdk_pixbuf_new_from_file
    cbz     x0, .Llayout
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_window_set_icon
    mov     x0, x20
    bl      g_object_unref
.Llayout:
    bl      gtk_fixed_new
    mov     x20, x0
    mov     x1, x0
    mov     x0, x19
    bl      gtk_container_add
    mov     x0, xzr
    bl      gtk_label_new
    mov     x21, x0
    mov     x1, x0
    bl      refresh
    mov     x0, x20
    mov     x1, x21
    mov     w2, #190
    mov     w3, #58
    bl      gtk_fixed_put

// Connect each button to the same label x21 using a different callback.
    .macro  button caption, y, callback
    adr     x0, \caption
    bl      gtk_button_new_with_label
    mov     x22, x0
    mov     w1, #80
    mov     w2, #35
    bl      gtk_widget_set_size_request
    mov     x0, x20
    mov     x1, x22
    mov     w2, #50
    mov     w3, #\y
    bl      gtk_fixed_put
    mov     x0, x22
    adr     x1, .Lclicked
    adr     x2, \callback
    mov     x3, x21
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    .endm
    button  .Lplus, 20, Increase
    button  .Lminus, 80, Decrease
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .text.counter,"ax",%progbits
    .p2align 2
// Both handlers ignore button x0 and borrow label x1. The counter wraps
// at 64 bits. Tail-call refresh, void return and volatile state changes.
    .type   Increase, %function
Increase:
    adr     x2, .Lcount
    ldr     x3, [x2]
    add     x3, x3, #1
    str     x3, [x2]
    b       refresh
    .size   Increase, .-Increase

    .type   Decrease, %function
Decrease:
    adr     x2, .Lcount
    ldr     x3, [x2]
    sub     x3, x3, #1
    str     x3, [x2]
    b       refresh
    .size   Decrease, .-Decrease

// Format signed long into 32 local bytes, including sign and terminator.
// Label x1 copies the result. Void return, volatile registers and NZCV.
    .type   refresh, %function
refresh:
    stp     x19, x30, [sp, #-48]!
    mov     x19, x1
    add     x0, sp, #16
    mov     x1, #32
    adr     x2, .Lformat
    adr     x3, .Lcount
    ldr     x3, [x3]
    bl      snprintf
    cmp     w0, #32
    b.hs    .Ldone
    mov     x0, x19
    add     x1, sp, #16
    bl      gtk_label_set_text
.Ldone:
    ldp     x19, x30, [sp], #48
    ret
    .size   refresh, .-refresh


    .section .note.GNU-stack,"",%progbits
