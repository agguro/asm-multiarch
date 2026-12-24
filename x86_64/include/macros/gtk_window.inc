# =============================================================================
# Project:      asm-linux-maintenance
# File:         gtk_window.inc
# Author:       Roberto Aguas Guerreiro [agguro] (original GTK examples)
# Description:  Share GTK 3 argument setup and the single-window event loop.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

# Macro:        gtk_start
# Input:        Unmodified process entry stack. No intervening pushes.
# Output:       On success keep two argument slots on the stack. On failure
#               branch to .Lunavailable in gtk_run_window.
# Clobbers:     Volatile registers and flags.
    .macro gtk_start
    # GTK expects int * and char ***. Copy argc and the argv pointer to
    # writable slots and preserve entry alignment at each call site.
    movl    (%rsp), %eax
    leaq    8(%rsp), %rdx
    subq    $16, %rsp
    movl    %eax, (%rsp)
    movq    %rdx, 8(%rsp)
    movq    %rsp, %rdi
    leaq    8(%rsp), %rsi
    call    gtk_init_check@PLT
    testl   %eax, %eax
    jz      .Lunavailable
    .endm

# Macro:        gtk_run_window
# Input:        r12 = live GtkWindow, .Ldestroy = signal string, aligned stack.
# Output:       Enter the GTK main loop and exit 0 on destruction. The failure
#               path from gtk_start exits 1. No return.
# Clobbers:     Process registers and flags.
    .macro gtk_run_window show=gtk_widget_show
    # Connect destroy to the main loop exit. There is no user data,
    # closure cleanup or special connection flag.
    movq    %r12, %rdi
    leaq    .Ldestroy(%rip), %rsi
    movq    gtk_main_quit@GOTPCREL(%rip), %rdx
    xorl    %ecx, %ecx
    xorl    %r8d, %r8d
    xorl    %r9d, %r9d
    call    g_signal_connect_data@PLT
    movq    %r12, %rdi
    call    \show@PLT
    call    gtk_main@PLT
    xorl    %edi, %edi
    call    exit@PLT
.Lunavailable:
    movl    $1, %edi
    call    exit@PLT
    .endm
