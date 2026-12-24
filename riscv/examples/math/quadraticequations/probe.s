# =============================================================================
# Project:      asm-linux-maintenance
# File:         probe.s
# Description:  Invoke the standalone signed fraction output modes.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .include "fraction.inc"
    .section .text
    .p2align 2
# Read three signed words from a regular file. Report one simplified
# fraction on stdout. Reject zero denominators and incomplete input.
    .global _start
    .type   _start, @function
_start:
    addi    sp, sp, -64
    li      a0, STDIN
    mv      a1, sp
    li      a2, 24
    li      a7, SYS_READ
    ecall
    li      t6, 24
    bne     a0, t6, .Lbad
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    lw      s1, 16(sp)
    lla     a0, coefficients
    invoke  load_method
    invoke  simplify_method
    mv      a1, sp
    mv      a2, s1
    invoke  write_method
    mv      a1, sp
    sub     a2, a0, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbad
    mv      a0, zero
    j       .Lexit
.Lbad:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .section .note.GNU-stack,"",@progbits
