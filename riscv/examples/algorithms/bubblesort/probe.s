# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Check psABI preservation and return counters in a pipe record.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    PACKET, 288
    .section .bss
    .balign 16
packet:
    .skip   PACKET

    .section .text
    .p2align 2

# Read count, offset and 272 guarded bytes. Reject short transfers,
# invalid bounds and register changes with exit one. No FP state used.
    .global _start
    .type   _start, @function
_start:
    li      a0, STDIN
    lla     a1, packet
    li      a2, PACKET
    li      a7, SYS_READ
    ecall
    li      t0, PACKET
    bne     a0, t0, .Lfail
    lla     t0, packet
    ld      a1, 0(t0)
    ld      t1, 8(t0)
    li      t2, 30
    bgtu    a1, t2, .Lfail
    addi    t2, t1, -8
    sltiu   t2, t2, 2
    beqz    t2, .Lfail
    addi    a0, t0, 16
    add     a0, a0, t1
    bnez    a1, .Lcall
    li      a0, 0
.Lcall:
    mv      s0, sp
    .irp    n, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    li      s\n, \n
    .endr
    call    bubble_sort
    bne     sp, s0, .Lfail
    .irp    n, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11
    li      t0, \n
    bne     s\n, t0, .Lfail
    .endr
    lla     t0, packet
    sd      a0, 0(t0)
    sd      a1, 8(t0)
    li      a0, STDOUT
    mv      a1, t0
    li      a2, PACKET
    li      a7, SYS_WRITE
    ecall
    li      t0, PACKET
    bne     a0, t0, .Lfail
    li      a0, 0
    j       .Lexit
.Lfail:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
