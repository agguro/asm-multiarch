# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Print the greeting for the first sibling execve demonstration.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "Hello world!\n"
message_end:

    .section .text
    .p2align 2
# Linux entry, no arguments or environment required. Drain the greeting
# through write_span. Exit 1 for a negative result, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, message
    lla     a2, message_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
