# =============================================================================
# Project:      asm-linux-maintenance
# File:         mainwindow.s
# Description:  Create the application-owned window on activation.
# Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SIDE, 200
    .section .rodata
.Ltitle:
    .asciz  "Window"

    .section .text

# Function:     mainWindow
# Input:        Borrowed GtkApplication in rdi, unused user data in rsi.
# Output:       Show a 200 by 200 window. Void return. Closing the final
#               window lets the application event loop finish.
# Clobbers:     SysV volatile registers and flags.
    .global mainWindow
    .type   mainWindow, @function
mainWindow:
    .cfi_startproc
    pushq   %rbx                        # Preserve caller state and align calls
    .cfi_adjust_cfa_offset 8
    .cfi_offset %rbx, -16
    call    gtk_application_window_new@PLT
    movq    %rax, %rbx
    movq    %rax, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT
    movq    %rbx, %rdi
    movl    $SIDE, %esi
    movl    $SIDE, %edx
    call    gtk_window_set_default_size@PLT
    movq    %rbx, %rdi
    call    gtk_widget_show_all@PLT
    popq    %rbx
    .cfi_restore %rbx
    .cfi_adjust_cfa_offset -8
    ret
    .cfi_endproc
    .size   mainWindow, .-mainWindow

    .section .note.GNU-stack,"",@progbits
