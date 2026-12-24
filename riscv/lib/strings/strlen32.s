# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen32.s
# Author:       Agner Fog (original strlen32.asm)
# Date:         2008-07-06 (original)
# Description:  Mask preceding bytes in the first aligned four-byte word.
# Architecture: RISC-V 64 | Linux RV64GC LP64D little endian
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text
    .p2align 2

# strlen32 and _strlen take a NUL-terminated string in a0, returning
# its byte length in a0. Require readable aligned words at both ends.
# No writes or error return. Clobber t0-t5.
    .global strlen32, _strlen
    .type   strlen32, @function
    .type   _strlen, @function
strlen32:
_strlen:
    andi    t0, a0, -4
    andi    t2, a0, 3
    slli    t2, t2, 3
    li      t3, -1
    sll     t3, t3, t2
    not     t3, t3
    lwu     t1, 0(t0)
    or      t1, t1, t3
    li      t2, 0x01010101
    slli    t3, t2, 7
.Lscan:
    sub     t4, t1, t2
    not     t5, t1
    and     t4, t4, t5
    and     t4, t4, t3
    bnez    t4, .Llocate
    addi    t0, t0, 4
    lwu     t1, 0(t0)
    j       .Lscan
.Llocate:
    andi    t1, t4, 128
    bnez    t1, .Ldone
    srli    t4, t4, 8
    addi    t0, t0, 1
    j       .Llocate
.Ldone:
    sub     a0, t0, a0
    ret
    .size   strlen32, .-strlen32
    .size   _strlen, .-_strlen

    .section .note.GNU-stack,"",@progbits
