# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Use direct binutils from CMake and form stdout by incrementing zero.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .rodata
    # Keep the byte count in the same listing expansion as the message.
    .macro  greeting
message:
    .ascii  "Hello world\n"
    .equ    LENGTH, .-message
    .endm
    greeting

    .section .text
    .p2align 2

# Linux entry ignores the initial stack. Exit one on a write error.
    .global _start
    .type   _start, @function
_start:
    li      a0, 0
    addi    a0, a0, STDOUT
    lla     a1, message
    li      a2, LENGTH
    li      a7, SYS_WRITE           # Distinct from the descriptor on RV64
    ecall
    sub     a0, a0, a2
    snez    a0, a0
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
