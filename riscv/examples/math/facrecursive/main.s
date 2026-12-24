# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Recursive Factorial by Agguro (2013), facrecursive and facrec.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    limit, 20
    .section .rodata
usage:
    .ascii  "Recursive Factorial - by Agguro - 2013\n"
    .ifdef  short_name
    .ascii  "Usage: facrec n\n"
    .else
    .ascii  "Usage: facrecursive n\n"
    .endif
    .ascii  "n must be an integer in [0..20]\n"
usage_end:
separator:
    .ascii  "!="
separator_end:
elapsed:
    .ascii  "\nExecution time: "
elapsed_end:

    .section .text

    .p2align 2
# Factorial takes n in a0, 0 through 20. Return n! in a1:a0.
# The high half is zero throughout this range. Clobber a0-a2.
    .type   Factorial, @function
Factorial:
    .cfi_startproc
    bnez    a0, .Lrecurse
    li      a0, 1
    mv      a1, zero
    ret
.Lrecurse:
    addi    sp, sp, -16
    sd      a0, 0(sp)
    sd      ra, 8(sp)
    .cfi_def_cfa_offset 16
    .cfi_offset ra, -8
    addi    a0, a0, -1
    call    Factorial
    ld      a2, 0(sp)
    ld      ra, 8(sp)
    addi    sp, sp, 16
    .cfi_restore ra
    .cfi_def_cfa_offset 0
    mulhu   a1, a0, a2
    mul     a0, a0, a2              # Multiply by n on the return path
    ret
    .cfi_endproc
    .size   Factorial, .-Factorial

    .set    calculate, Factorial
    .include "../recursive.inc"
