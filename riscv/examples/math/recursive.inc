# =============================================================================
# Project:      asm-linux-maintenance
# File:         recursive.inc
# Description:  Parse one decimal argument and time Agguro's recursive routines.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "../timed.inc"
suffix:
    .ascii  " secs\n"
suffix_end:

    .section .text
    .p2align 2
# Linux entry. Retain the argument in s1 and result in s2. Invalid
# usage is a help request. Clock and output errors exit with status 1.
    .global _start
    .type   _start, @function
_start:
    ld      a0, 0(sp)
    li      t6, 2
    bne     a0, t6, .Lusage
    ld      a1, 16(sp)
    mv      s1, zero
    mv      a2, zero
    li      a3, 10
.Lparse:
    lbu     a0, 0(a1)
    addi    a1, a1, 1
    beqz    a0, .Lend
    addi    a2, a2, 1
    li      t6, 2
    bgtu    a2, t6, .Lusage
    addi    a0, a0, -'0'
    li      t6, 9
    bgtu    a0, t6, .Lusage
    mul     s1, s1, a3
    add     s1, s1, a0
    j       .Lparse
.Lend:
    beqz    a2, .Lusage
    li      t6, limit
    bgtu    s1, t6, .Lusage
    timestamp begin_time
    mv      a0, s1
    call    calculate
    mv      s2, a0
    timestamp end_time
    .ifdef  prefix
    literal prefix
    .endif
    number  s1
    literal separator
    number  s2
    literal elapsed
    duration
    literal suffix
    j       .Lok
.Lusage:
    literal usage
.Lok:
    mv      a0, zero
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
