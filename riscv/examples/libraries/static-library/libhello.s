# =============================================================================
# Project:      asm-linux-maintenance
# File:         libhello.s
# Source:       x86_64/examples/tui/basics/static-library/libhello.asm
# Description:  Two raw Linux syscall wrappers for the archive example.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# WriteString takes readable bytes a0 and count a1. Return the raw
# result of one stdout write in a0. Clobber a0-a2 and a7.
    .global WriteString
    .type   WriteString, @function
WriteString:
    mv      a2, a1
    mv      a1, a0
    li      a0, STDOUT
    li      a7, SYS_WRITE
    ecall
    ret
    .size   WriteString, .-WriteString

# Exit takes no arguments and ends the calling thread with status zero.
    .global Exit
    .type   Exit, @function
Exit:
    mv      a0, zero
    li      a7, SYS_EXIT
    ecall
    .size   Exit, .-Exit

    .section .note.GNU-stack,"",@progbits
