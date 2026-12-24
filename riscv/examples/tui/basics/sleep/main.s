# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show a five-second Linux sleep between two terminal messages.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SECONDS, 5

    .section .rodata
before:
    .ascii  "sleeping for 5 seconds...\n"
before_end:
after:
    .ascii  "back up and running.\n"
after_end:

    .section .text
    .p2align 2
# Linux entry without arguments. Exit 1 on write or sleep failure.
# An interruption must suppress the second message.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, before
    lla     a2, before_end
    sub     a2, a2, a1
    call    write_span
    bltz    a0, .Lbad
    li      a0, SECONDS
    call    sleep
    bnez    a0, .Lbad
    li      a0, STDOUT
    lla     a1, after
    lla     a2, after_end
    sub     a2, a2, a1
    call    write_span
    srli    a0, a0, 63
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
