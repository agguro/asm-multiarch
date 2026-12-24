# =============================================================================
# Project:      asm-linux-maintenance
# File:         format_test.s
# Description:  Exercise unsigned formatters with guarded, unaligned buffers.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2

# Read pairs of 64-bit values and capacities from a regular file. Report
# status, offset, length and 24 or 72 guarded bytes. Exit 1 on invalid I/O.
    .global _start
    .type   _start, @function
_start:
    ld      s2, 0(sp)               # Extra argument selects hexadecimal
    addi    sp, sp, -96
    addi    s1, sp, 25
.Lnext:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 16
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 16
    bne     a0, t6, .Lfail
    ld      a0, 0(sp)
    ld      a2, 8(sp)
    li      t6, 3
    beq     s2, t6, .Lbinary
    li      t6, 22
    bgtu    a2, t6, .Lfail
    mv      a1, s1
    li      a3, -1
    sd      a3, 24(sp)
    sd      a3, 32(sp)
    sd      a3, 40(sp)
    li      t6, 1
    bne     s2, t6, .Lhex
    call    u64toa
    j       .Lresult
.Lhex:
    call    u64tohex
.Lresult:
    li      s3, 48
.Loutput:
    sub     a1, a1, s1
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      a2, 16(sp)
    li      a0, STDOUT
    mv      a1, sp
    mv      a2, s3
    call    write_span
    beq     a0, s3, .Lnext
    j       .Lfail
.Lbinary:
    li      s3, 96
    li      a3, -1
    sd      a3, 24(sp)
    sd      a3, 32(sp)
    sd      a3, 40(sp)
    sd      a3, 48(sp)
    sd      a3, 56(sp)
    sd      a3, 64(sp)
    sd      a3, 72(sp)
    sd      a3, 80(sp)
    sd      a3, 88(sp)
    mv      a1, s1
    call    u64tobin
    bne     a1, s1, .Lfail
    beqz    a0, .Lstatus            # Retain base for a null result
    mv      a1, a0
.Lstatus:
    seqz    a0, a0
    j       .Loutput
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
