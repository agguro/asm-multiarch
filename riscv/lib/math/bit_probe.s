# =============================================================================
# Project:      asm-linux-maintenance
# File:         bit_probe.s
# Description:  Return population, leading zeros both rotations and XOR shifts.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Read three little-endian words per regular-file record. Reuse the
# count as the population selector. Output five words or exit 1 on error.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -80
.Lread:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 24
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 24
    bne     a0, t6, .Lerror
    ld      a0, 0(sp)
    ld      a1, 16(sp)
    call    popcount
    sd      a0, 32(sp)
    ld      a0, 0(sp)
    call    nlz
    sd      a0, 40(sp)
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    ld      a2, 16(sp)
    call    srol
    sd      a0, 48(sp)
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    ld      a2, 16(sp)
    call    sror
    sd      a0, 56(sp)
    ld      a0, 0(sp)
    call    xorshift_step
    sd      a0, 64(sp)
    li      a0, STDOUT
    addi    a1, sp, 32
    li      a2, 40
    call    write_span
    li      t6, 40
    beq     a0, t6, .Lread
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
