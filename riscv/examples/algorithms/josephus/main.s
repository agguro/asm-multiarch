# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Expose the survivor of ten positions at a debugger label.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
message:
    .ascii  "This program must be viewed in a debugger.\n"
message_end:

    .section .text
    .p2align 2

# No input. At survivor_ready inspect a0 before the output call.
# Only the original prompt goes to stdout. Exit one on write failure.
    .global _start
    .type   _start, @function
_start:
    li      a0, 10
    call    rotateLeft
survivor_ready:
    li      a0, STDOUT
    lla     a1, message
    lla     a2, message_end
    sub     a2, a2, a1
    call    write_span
    sltz    a0, a0
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
