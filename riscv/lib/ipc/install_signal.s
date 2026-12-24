# =============================================================================
# Project:      asm-linux-maintenance
# File:         install_signal.s
# Description:  Install a Linux signal handler using the kernel action layout.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_RT_SIGACTION, 134
    .section .text
    .p2align 2

# install_signal takes signal a0, handler a1 and flags a2 without
# SA_RESTORER. No extra signals are masked. Return zero or negative
# errno in a0. Clobber a0-a3 and a7. Use 32 bytes of aligned stack.
    .global install_signal
    .type   install_signal, @function
install_signal:
    .cfi_startproc
    addi    sp, sp, -32
    .cfi_def_cfa_offset 32
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    sd      zero, 16(sp)            # Empty signal mask follows flags
    mv      a1, sp
    mv      a2, zero
    li      a3, 8                   # Kernel sigset_t size
    li      a7, SYS_RT_SIGACTION
    ecall
    addi    sp, sp, 32
    .cfi_def_cfa_offset 0
    ret
    .cfi_endproc
    .size   install_signal, .-install_signal

    .section .note.GNU-stack,"",@progbits
