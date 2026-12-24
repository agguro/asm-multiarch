# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Roberto Aguas Guerreiro [agguro] (GTK 3 subtree)
# Derived From: ZetCode GTK3 Examples
# Description:  Display one embedded image as both the window icon and its
#               child. The archive uses NULL arguments and a shorter title.
# Sources:      http://zetcode.com/gui/gtk2/firstprograms/
#               http://stackoverflow.com/questions/14121166/gdk-pixbuf-load-image-from-memory
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .include "macros/gtk_window.inc"
    .include "macros/gtk_logo.inc"
    .equ    GTK_WINDOW_TOPLEVEL, 0
    .equ    GTK_WIN_POS_CENTER, 1
    .section .rodata
.Ltitle:
    .if ARCHIVE
    .asciz  "agguro"
    .else
    .asciz  "window with application icon"
.Lclass:
    .asciz  "appiconmemory"
    .endif
.Ldestroy:
    .asciz  "destroy"

    .section .text

# Function:     _start
# Input:        Initial Linux stack. The subtree passes argc and argv to GTK.
# Output:       Exit 0 on close, 1 on initialization or PNG decoding failure.
# Clobbers:     Process registers and flags. No return. r12 keeps the window
#               pointer across calls. GTK owns the child after container_add.
    .global _start
    .type   _start, @function
_start:
    .if ARCHIVE
    xorl    %edi, %edi
    xorl    %esi, %esi
    call    gtk_init_check@PLT
    testl   %eax, %eax
    jz      .Lunavailable
    .else
    gtk_start
    leaq    .Lclass(%rip), %rdi
    call    g_set_prgname@PLT
    .endif
    movl    $GTK_WINDOW_TOPLEVEL, %edi
    call    gtk_window_new@PLT
    movq    %rax, %r12
    .if !ARCHIVE
    movq    %r12, %rdi
    leaq    .Lclass(%rip), %rsi
    movq    %rsi, %rdx
    call    gtk_window_set_wmclass@PLT
    .endif

    gtk_set_logo
    # The window retains the decoded pixbuf after the loader is released.
    # Borrow it from the window and give the image its own reference.
    movq    %r12, %rdi
    call    gtk_window_get_icon@PLT
    movq    %rax, %rdi
    call    gtk_image_new_from_pixbuf@PLT
    movq    %r12, %rdi
    movq    %rax, %rsi
    call    gtk_container_add@PLT
    movq    %r12, %rdi
    leaq    .Ltitle(%rip), %rsi
    call    gtk_window_set_title@PLT
    movq    %r12, %rdi
    movl    $230, %esi
    movl    $150, %edx
    call    gtk_window_set_default_size@PLT
    movq    %r12, %rdi
    movl    $GTK_WIN_POS_CENTER, %esi
    call    gtk_window_set_position@PLT
    gtk_run_window gtk_widget_show_all
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
