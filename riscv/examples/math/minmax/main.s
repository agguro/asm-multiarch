# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Source:       nasm-archive/examples/math/minmax/minmax.asm
# Description:  Inspect signed halfword extrema after one forward scan.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "linux.inc"
    .section .data
    .balign 2
numlist:
    .short  56, 45, 36, 67, 76, 22, 89, 12, 29, 83
numlist_end:
minimum:
    .short  0
maximum:
    .short  0

    .section .text
    .p2align 2
# Linux entry. Inspect a0 and a1 at result, before the silent exit.
    .global _start
    .type   _start, @function
_start:
    lla     a0, numlist
    lla     a1, numlist_end
    sub     a1, a1, a0
    call    scan
result:
    mv      a0, zero
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# scan takes signed halfwords at a0 with byte length a1. Return signed
# minimum a0 and maximum a1 and update the static debugger slots.
# Ignore any trailing odd byte. Clobber a0-a5. Non-reentrant.
    .global scan
    .type   scan, @function
scan:
    srli    a1, a1, 1
    mv      a2, zero
    mv      a3, zero
    beqz    a1, .Ldone
    lh      a2, 0(a0)
    addi    a0, a0, 2             # First value seeds both bounds
    mv      a3, a2
.Lnext:
    addi    a1, a1, -1
    beq     a1, zero, .Ldone
    lh      a4, 0(a0)
    addi    a0, a0, 2
    ble     a4, a3, .Lmin
    mv      a3, a4          # Signed comparisons after extension
.Lmin:
    bge     a4, a2, .Lnext
    mv      a2, a4
    j       .Lnext
.Ldone:
    lla     a5, minimum
    sh      a2, 0(a5)
    sh      a3, 2(a5)
    lh      a0, 0(a5)
    lh      a1, 2(a5)
    ret
    .size   scan, .-scan

    .section .note.GNU-stack,"",@progbits
