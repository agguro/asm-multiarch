# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise all six ECC exports for a byte in every word lane.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Linux entry, no input. Emit six 32-bit results per case. The nested
# loops retain byte, shift, convention and shifted word in s1 through s4.
# Return 1 on write failure, otherwise 0.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -32
    mv      s1, zero
.Lbyte:
    mv      s2, zero
.Llane:
    sll     s4, s1, s2
    mv      s3, zero
.Lconvention:
    mv      a0, s4
    call    parity
    sw      a0, 0(sp)
    mv      a0, s4
    call    parity64
    sw      a0, 4(sp)
    mv      a0, s1
    mv      a1, s3
    call    checkparity
    sw      a0, 8(sp)
    mv      a0, s1
    mv      a1, s3
    call    checkparitybit
    sw      a0, 12(sp)
    mv      a0, s4
    mv      a1, s3
    call    checkparity63
    sw      a0, 16(sp)
    mv      a0, s1
    call    hamming84
    sw      a0, 20(sp)
    li      a0, STDOUT
    mv      a1, sp
    li      a2, 24
    call    write_span
    li      t6, 24
    bne     a0, t6, .Lfailed
    xori    s3, s3, 1
    bnez    s3, .Lconvention
    addi    s2, s2, 8
    li      t6, 64
    bltu    s2, t6, .Llane
    addi    s1, s1, 1
    li      t6, 256
    bltu    s1, t6, .Lbyte
    mv      a0, zero
    j       .Lexit
.Lfailed:
    li      a0, 1
.Lexit:
    addi    sp, sp, 32
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
