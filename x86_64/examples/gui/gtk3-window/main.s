# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Create a GtkApplication and connect its activation signal to
#               a separate assembly object, preserving the Automake example.
# Source:       https://developer.gnome.org/gtk3/stable/gtk-getting-started.html#id-1.2.3.5
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    G_APPLICATION_FLAGS_NONE, 0
    .section .rodata
.Lidentifier:
    .asciz  "org.agguro.gtk3examples"
.Lactivate:
    .asciz  "activate"

    .section .text

# Function:     _start
# Input:        Linux process entry. The example runs without CLI arguments.
# Output:       Exit with g_application_run status after dropping the owned
#               application reference. The entry stack is aligned for calls.
# Clobbers:     Process registers and flags. No return.
    .global _start
    .type   _start, @function
_start:
    leaq    .Lidentifier(%rip), %rdi
    movl    $G_APPLICATION_FLAGS_NONE, %esi
    call    gtk_application_new@PLT
    movq    %rax, %r12

    movq    %r12, %rdi
    leaq    .Lactivate(%rip), %rsi
    leaq    mainWindow(%rip), %rdx
    xorl    %ecx, %ecx                  # No callback data or destroy notifier
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT

    movq    %r12, %rdi
    xorl    %esi, %esi
    xorl    %edx, %edx
    call    g_application_run@PLT
    movl    %eax, %ebx                  # Preserve status across unref
    movq    %r12, %rdi
    call    g_object_unref@PLT
    movl    %ebx, %edi
    call    exit@PLT
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
