# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Create a GtkApplication and connect its activation signal to
#               a separate assembly object, preserving the Automake example.
# Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    G_APPLICATION_FLAGS_NONE, 0
    .section .rodata
.Lidentifier:
    .asciz  "org.agguro.gtk3examples"
.Lactivate:
    .asciz  "activate"

    .section .text

    .p2align 2
# Linux entry, run without arguments. Keep the application in s1 until
# the last window closes. Preserve run status in s2 across unref.
    .global _start
    .type   _start, @function
_start:
    lla     a0, .Lidentifier
    li      a1, G_APPLICATION_FLAGS_NONE
    call    gtk_application_new
    mv      s1, a0
    lla     a1, .Lactivate
    lla     a2, mainWindow
    mv      a3, zero
    mv      a4, zero
    mv      a5, zero
    call    g_signal_connect_data
    mv      a0, s1
    mv      a1, zero
    mv      a2, zero
    call    g_application_run
    mv      s2, a0
    mv      a0, s1
    call    g_object_unref
    mv      a0, s2
    call    exit
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
