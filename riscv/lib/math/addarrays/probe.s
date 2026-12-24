# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Exercise aligned additions and both exact aliases.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .equ    AT_HWCAP, 16
    .equ    RECORD, 256

    .section .bss
    .balign 32
storage:
    .skip   RECORD

    .section .text
    .p2align 2
# Read 256-byte regular-file records. Byte zero selects destination
# 0, 1 or 2. Return the complete storage after each call. Exit 77 if
# capability checks fail, 1 on invalid records or failed I/O.
    .global _start
    .type   _start, @function
_start:
    ld      a1, 0(sp)
    addi    a2, sp, 16
    slli    a1, a1, 3
    add     a2, a2, a1
.Lenv:
    ld      a3, 0(a2)
    addi    a2, a2, 8
    bnez    a3, .Lenv
.Laux:
    ld      a3, 0(a2)
    ld      a4, 8(a2)
    addi    a2, a2, 16
    beqz    a3, .Lunsupported
    li      t6, AT_HWCAP
    bne     a3, t6, .Laux
    andi    a5, a4, 32              # HWCAP F
    beqz    a5, .Lunsupported
    .ifdef  vector
    srli    a5, a4, 21              # HWCAP V
    andi    a5, a5, 1
    beqz    a5, .Lunsupported
    .endif
    lla     s1, storage
.Lnext:
    li      a0, STDIN
    mv      a1, s1
    li      a2, RECORD
    li      a7, SYS_READ
    ecall
    beqz    a0, .Lexit
    li      t6, RECORD
    bne     a0, t6, .Lbad
    lbu     a3, 0(s1)
    li      t6, 2
    bgtu    a3, t6, .Lbad
    addi    a1, s1, 32
    addi    a2, a1, 64
    slli    a3, a3, 6
    add     a0, a1, a3
    call    AddArrays
    li      a0, STDOUT
    mv      a1, s1
    li      a2, RECORD
    call    write_span
    li      t6, RECORD
    beq     a0, t6, .Lnext
.Lbad:
    li      a0, 1
    j       .Lexit
.Lunsupported:
    li      a0, 77
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
