# =============================================================================
# Project:      asm-linux-maintenance
# File:         clock_probe.s
# Description:  Inject deterministic timestamps into the shared duration macro.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../timed.inc"
    .section .text
    .p2align 2
# Linux entry. Read two consecutive timespec records from a regular
# file. Print elapsed seconds or return 1 for backwards time or I/O error.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDIN
    lla     a1, begin_time
    li      a2, 32
    li      a7, SYS_READ
    ecall
    li      t6, 32
    bne     a0, t6, .Lerror
    duration
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
