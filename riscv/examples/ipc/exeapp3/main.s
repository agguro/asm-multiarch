# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Pass one explicit environment entry to a Bash script.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
filename:
    .asciz  "test.sh"
    .equ    filename_len, .-filename
variable:
    .asciz  "TESTVAR=123456"

    .macro  vectors
    lla     a0, filename
    lla     a1, variable
    addi    sp, sp, -32
    sd      a0, 0(sp)
    sd      zero, 8(sp)
    sd      a1, 16(sp)
    sd      zero, 24(sp)
    mv      a1, sp
    addi    a2, sp, 16              # envp contains exactly one string
    .endm
    .include "../exec.inc"
