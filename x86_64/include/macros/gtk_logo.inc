# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_logo.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
# Description:  Decode the embedded GTK example logo from memory. The loader
#               owns its pixbuf until the window takes its own reference.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
.Llogo:
    .incbin "logo.png"
    .equ    LOGO_SIZE, .-.Llogo

# Macro:        gtk_set_logo
# Input:        r12 = live GtkWindow, aligned stack. Use after gtk_start.
# Output:       Apply the icon or branch to .Lunavailable on decoder failure.
# Clobbers:     r13, r14 and SysV volatile registers and flags.
    .macro gtk_set_logo
    call    gdk_pixbuf_loader_new@PLT
    movq    %rax, %r13
    movq    %rax, %rdi
    leaq    .Llogo(%rip), %rsi
    movl    $LOGO_SIZE, %edx
    xorl    %ecx, %ecx                  # No GError allocation
    call    gdk_pixbuf_loader_write@PLT
    movl    %eax, %r14d
    movq    %r13, %rdi
    xorl    %esi, %esi
    call    gdk_pixbuf_loader_close@PLT # Flush small images before get_pixbuf
    testl   %eax, %eax
    jz      .Ldecode_failed
    testl   %r14d, %r14d
    jz      .Ldecode_failed
    movq    %r13, %rdi
    call    gdk_pixbuf_loader_get_pixbuf@PLT
    testq   %rax, %rax
    jz      .Ldecode_failed
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_window_set_icon@PLT
    movq    %r13, %rdi
    call    g_object_unref@PLT
    jmp     .Licon_ready
.Ldecode_failed:
    movq    %r13, %rdi
    call    g_object_unref@PLT
    jmp     .Lunavailable
.Licon_ready:
    .endm
