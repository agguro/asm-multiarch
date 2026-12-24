# =============================================================================
# Project:      asm-linux-maintenance
# File:         print.s
# Description:  Adapt a pointer and byte count to stdout.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# print takes readable bytes at a0 and length a1 through SSIZE_MAX.
# Return count or negative errno in a0. Clobber volatile registers.
    .global print
    .type   print, @function
print:
    mv      a2, a1
    mv      a1, a0
    li      a0, STDOUT
    tail    write_span
    .size   print, .-print

    .section .note.GNU-stack,"",@progbits
