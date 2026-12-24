// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Roberto Aguas Guerreiro [agguro]
// Description:  Pass Linux startup arguments to GTK 3 and show a titled window.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "macros/gtk_window.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .section .rodata
.Ltitle:
    .asciz  "A simple window"
.Ldestroy:
    .asciz  "destroy"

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
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    gtk_run_window
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
