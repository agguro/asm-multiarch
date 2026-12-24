# =============================================================================
# Project:      asm-linux-maintenance
# File:         entry.s
# Description:  Verify stack alignment, A B arguments and sole K=V variable.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Receive argc, argv and envp in a0-a2. Return 37 in a0 on the exact
# fixture and one otherwise. Clobber t0-t2. Strings need no alignment.
    .global main
    .type   main, @function
main:
    andi    t0, sp, 15
    bnez    t0, .Lfail
    bnez    s0, .Lfail
    li      t0, 3
    bne     a0, t0, .Lfail
    ld      t0, 24(a1)
    bnez    t0, .Lfail
    addi    t0, a1, 32
    bne     a2, t0, .Lfail
    .macro  check_byte offset, value
    lbu     t1, \offset(t0)
    li      t2, \value
    bne     t1, t2, .Lfail
    .endm
    ld      t0, 8(a1)
    check_byte 0, 'A'
    check_byte 1, 0
    ld      t0, 16(a1)
    check_byte 0, 'B'
    check_byte 1, 0
    ld      t0, 0(a2)
    beqz    t0, .Lfail
    ld      t1, 8(a2)
    bnez    t1, .Lfail
    check_byte 0, 'K'
    check_byte 1, '='
    check_byte 2, 'V'
    check_byte 3, 0
    li      a0, 37
    ret
.Lfail:
    li      a0, 1
    ret
    .size   main, .-main

    .section .note.GNU-stack,"",@progbits
