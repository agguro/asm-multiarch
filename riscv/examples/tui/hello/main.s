# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Compare the archive greeting and the Banana Pi F3 example.
# Architecture: RISC-V 64 | RV64GC LP64D Linux process entry
# =============================================================================

    .include "linux.inc"

    .section .rodata
    .macro  mString name, text
\name:
    .ascii  "\text"
    .equ    \name\()_len, .-\name
    .endm
    .ifdef  BANANA
    mString msg, "Hello, World!\n"
    .else
    mString msg, "Hello world!\n"
    .endif

    .section .text
    .p2align 2

# No input or stack use. Linux returns the count or negative errno in
# a0. The board example always exits zero. The default checks the count.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDOUT
    lla     a1, msg                 # Local PC-relative pair without a GOT slot
    li      a2, msg_len
    li      a7, SYS_WRITE
    ecall

    .ifdef  BANANA
    li      a0, 0
    .else
    sub     a0, a0, a2
    snez    a0, a0
    .endif
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
