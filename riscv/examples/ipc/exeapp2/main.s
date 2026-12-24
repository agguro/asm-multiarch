# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass hello and world to the argument inspection program.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
filename:
    .ifdef  staging
    .asciz  "./arguments"
    .else
    .asciz  "arguments"
    .endif
    .equ    filename_len, .-filename
first:
    .asciz  "hello"
second:
    .asciz  "world"

    .macro  vectors
    lla     a0, filename
    lla     a1, first
    lla     a2, second
    addi    sp, sp, -32
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      a2, 16(sp)
    sd      zero, 24(sp)
    mv      a1, sp
    addi    a2, sp, 24              # Share argv terminator with empty envp
    .endm
    .include "../exec.inc"
