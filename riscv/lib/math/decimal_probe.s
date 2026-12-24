# =============================================================================
# Project:      asm-linux-maintenance
# File:         decimal_probe.s
# Description:  Return guarded decimal workspaces for complete 128-bit inputs.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
# Linux entry. Read a regular file, verify the returned span and
# emit 48 bytes including guards. Exit 1 for invalid spans or I/O.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -64
    addi    s1, sp, 56
.Lnext:
    li      a0, STDIN
    mv      a1, sp
    li      a2, 16
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, 16
    bne     a0, t6, .Lbad
    li      a3, -1
    sd      a3, 16(sp)
    sd      a3, 24(sp)
    sd      a3, 32(sp)
    sd      a3, 40(sp)
    sd      a3, 48(sp)
    sd      a3, 56(sp)
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    mv      a2, s1
    call    decimal128
    beqz    a1, .Lbad
    li      t6, 39
    bgtu    a1, t6, .Lbad
    add     a0, a0, a1
    bne     a0, s1, .Lbad
    li      a0, STDOUT
    addi    a1, sp, 16
    li      a2, 48
    call    write_span
    li      t6, 48
    beq     a0, t6, .Lnext
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
