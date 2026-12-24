# =============================================================================
# Project:      asm-linux-maintenance
# File:         linux.inc
# Description:  Linux RV64 syscall numbers for ecall and standard streams.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    SYS_READ, 63
    .equ    SYS_WRITE, 64
    .equ    SYS_EXIT, 93
    .equ    STDIN, 0
    .equ    STDOUT, 1
    .equ    EINTR, 4
