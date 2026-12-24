# =============================================================================
# Project:      asm-linux-maintenance
# File:         mainwindow.s
# Description:  Create the application-owned window on activation.
# Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SIDE, 200
    .section .rodata
.Ltitle:
    .asciz  "Window"

    .section .text

    .p2align 2
# Activation callback. a0 is the borrowed GtkApplication, a1 unused.
# Show an application-owned 200 by 200 window. Void return. Clobber
# LP64D volatile state only, keeping the stack aligned for GTK calls.
    .global mainWindow
    .type   mainWindow, @function
mainWindow:
    .cfi_startproc
    addi    sp, sp, -16
    .cfi_def_cfa_offset 16
    sd      s1, 0(sp)
    sd      ra, 8(sp)
    .cfi_offset 9, -16
    .cfi_offset 1, -8
    call    gtk_application_window_new
    mv      s1, a0
    lla     a1, .Ltitle
    call    gtk_window_set_title
    mv      a0, s1
    li      a1, SIDE
    li      a2, SIDE
    call    gtk_window_set_default_size
    mv      a0, s1
    call    gtk_widget_show_all
    ld      s1, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    .cfi_restore 9
    .cfi_restore 1
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   mainWindow, .-mainWindow

    .section .note.GNU-stack,"",@progbits
