# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass a greeting to a separately linked stdout adapter.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
    # Keep the byte count in the same listing expansion as the message.
    .macro  greeting
message:
    .ascii  "Hello world!\n"
    .equ    LENGTH, .-message
    .endm
    greeting

    .section .text
    .p2align 2

# Linux entry ignores the initial stack. Exit one on a write error.
    .global _start
    .type   _start, @function
_start:
    lla     a0, message
    li      a1, LENGTH
    call    print
    sltz    a0, a0
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
