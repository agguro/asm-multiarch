// =============================================================================
// Project:      asm-linux-maintenance
// File:         mainwindow.s
// Description:  Create the application-owned window on activation.
// Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SIDE, 200
    .section .rodata
.Ltitle:
    .asciz  "Window"

    .section .text

    .p2align 2
// Activation callback. x0 is the borrowed GtkApplication, x1 unused.
// Show an application-owned 200 by 200 window. Void return. Clobber
// AAPCS64 volatile state only, keeping the stack aligned for GTK calls.
    .global mainWindow
    .type   mainWindow, %function
mainWindow:
    .cfi_startproc
    stp     x19, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset 19, -16
    .cfi_offset 30, -8
    bl      gtk_application_window_new
    mov     x19, x0
    adr     x1, .Ltitle
    bl      gtk_window_set_title
    mov     x0, x19
    mov     w1, #SIDE
    mov     w2, #SIDE
    bl      gtk_window_set_default_size
    mov     x0, x19
    bl      gtk_widget_show_all
    ldp     x19, x30, [sp], #16
    .cfi_restore 19
    .cfi_restore 30
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   mainWindow, .-mainWindow

    .section .note.GNU-stack,"",%progbits
