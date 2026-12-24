// =============================================================================
// Project:      asm-linux-maintenance
// File:         install_signal.s
// Description:  Install a Linux signal handler using the kernel action layout.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SYS_RT_SIGACTION, 134
    .section .text
    .p2align 2

// install_signal takes signal w0, handler x1 and flags x2 without
// SA_RESTORER. No extra signals are masked. Return zero or negative
// errno in x0. Clobber x0-x3 and x8. Use 32 bytes of aligned stack.
    .global install_signal
    .type   install_signal, %function
install_signal:
    .cfi_startproc
    stp     x1, x2, [sp, #-32]!
    .cfi_def_cfa_offset 32
    stp     xzr, xzr, [sp, #16]     // Kernel trampoline and empty signal mask
    mov     x1, sp
    mov     x2, xzr
    mov     x3, #8                   // Kernel sigset_t size
    mov     x8, #SYS_RT_SIGACTION
    svc     #0
    add     sp, sp, #32
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   install_signal, .-install_signal

    .section .note.GNU-stack,"",%progbits
