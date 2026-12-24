# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Run the greeting program with an empty or named argv.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
filename:
    .asciz  "hello"
    .equ    filename_len, .-filename

# Reserve two slots. The empty environment shares the argv terminator.
    .macro  vectors
    .ifdef  named
    lla     a0, filename
    .else
    mv      a0, zero
    .endif
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      zero, 8(sp)
    mv      a1, sp
    addi    a2, sp, 8
    .endm
    .include "../exec.inc"
