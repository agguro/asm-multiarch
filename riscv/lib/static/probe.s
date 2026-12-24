# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Report the raw library result on a separate descriptor.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    SYS_CLOSE, 57
    .section .text
    .p2align 2
# Linux entry. An extra argument closes stdout after loader startup.
# Emit the signed result as eight bytes on stderr. Exit 1 on probe failure.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 1
    beq     a0, t6, .Lcall
    li      a0, STDOUT
    li      a7, SYS_CLOSE
    ecall
    bnez    a0, .Lbad
.Lcall:
    call    writestring
    addi    sp, sp, -16
    sd      a0, 0(sp)
    li      a0, 2
    mv      a1, sp
    li      a2, 8
    li      a7, SYS_WRITE
    ecall
    li      t6, 8
    sub     a0, a0, t6
    snez    a0, a0
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
