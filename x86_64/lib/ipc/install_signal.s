# =============================================================================
# Project:      asm-linux-maintenance
# File:         install_signal.s
# Description:  Install a Linux AMD64 handler with a real restorer.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .equ    SYS_rt_sigaction, 13
    .equ    SYS_rt_sigreturn, 15
    .equ    SA_RESTORER, 0x04000000

    .section .text

# Function:     install_signal
# Input:        edi = signal, rsi = handler, edx = flags (no custom restorer).
# Output:       rax = zero or negative errno. No extra signals are masked.
# Clobbers:     rax, rcx, rdx, rsi, r10, r11, flags.
    .global install_signal
    .type   install_signal, @function
install_signal:
    pushq   $0                          # Linux kernel sigset_t is eight bytes
    leaq    restore(%rip), %rax
    pushq   %rax
    orl     $SA_RESTORER, %edx
    pushq   %rdx
    pushq   %rsi
    movq    %rsp, %rsi
    xorl    %edx, %edx
    movl    $8, %r10d
    movl    $SYS_rt_sigaction, %eax
    syscall
    addq    $32, %rsp
    ret
    .size   install_signal, .-install_signal

# Function:     restore
# Input:        Kernel signal frame after the handler returns.
# Output:       Restore the interrupted context and signal mask.
# Clobbers:     Replaces register state, never returns to the handler.
    .type   restore, @function
restore:
    movl    $SYS_rt_sigreturn, %eax
    syscall
    ud2
    .size   restore, .-restore

    .section .note.GNU-stack,"",@progbits
