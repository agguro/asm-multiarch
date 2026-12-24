// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Create a GtkApplication and connect its activation signal to
//               a separate assembly object, preserving the Automake example.
// Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    G_APPLICATION_FLAGS_NONE, 0
    .section .rodata
.Lidentifier:
    .asciz  "org.agguro.gtk3examples"
.Lactivate:
    .asciz  "activate"

    .section .text

    .p2align 2
// Linux entry, run without arguments. Keep the application in x19 until
// the last window closes. Preserve run status in w20 across unref.
    .global _start
    .type   _start, %function
_start:
    adr     x0, .Lidentifier
    mov     w1, #G_APPLICATION_FLAGS_NONE
    bl      gtk_application_new
    mov     x19, x0
    adr     x1, .Lactivate
    adr     x2, mainWindow
    mov     x3, xzr
    mov     x4, xzr
    mov     w5, wzr
    bl      g_signal_connect_data
    mov     x0, x19
    mov     w1, wzr
    mov     x2, xzr
    bl      g_application_run
    mov     w20, w0
    mov     x0, x19
    bl      g_object_unref
    mov     w0, w20
    bl      exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
