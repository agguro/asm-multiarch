# =============================================================================
# Project:      asm-linux-maintenance
# File:         memset.s
# Author:       Agner Fog (original memsetSSE2.asm)
# Date:         2008-07-16 (original)
# Description:  Broadcast a byte over overlapping edges and aligned interiors.
# Architecture: RISC-V 64 | Linux RV64GC LP64D, optional V 1.0
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text
    .p2align 2
# Destination a0, low byte of a1, length a2. Return original a0.
# Clobbers a1-a5, t0-t2. Vector paths require V and change v8, vl, vtype.
    .global _memset
    .type   _memset, @function
_memset:
    mv      a3, a0
    li      t0, 16
    bleu    a2, t0, .Ltail
    andi    a1, a1, 255
    li      t1, 0x0101010101010101
    mul     t1, t1, a1
.Lalign:
    andi    t2, a3, 7
    beqz    t2, .Lwords
    sb      a1, 0(a3)
    addi    a3, a3, 1
    addi    a2, a2, -1
    j       .Lalign
.Lwords:
    sd      t1, 0(a3)
    addi    a3, a3, 8
    addi    a2, a2, -8
    bgtu    a2, t0, .Lwords
.Ltail:
# Each store is four bytes. Enter exactly count stores before return.
    .option push
    .option norvc
    lla     t0, .Lreturn
    slli    t1, a2, 2
    sub     t0, t0, t1
    jr      t0
    .irp    slot, 15,14,13,12,11,10,9,8,7,6,5,4,3,2,1,0
    sb      a1, \slot(a3)
    .endr
.Lreturn:
    ret
    .option pop
    .size   _memset, .-_memset

    .global memset_vector, memset_stream
    .type   memset_vector, @function
memset_vector:
    li      a4, 0
    j       .Lvector
    .size   memset_vector, .-memset_vector
    .type   memset_stream, @function
memset_stream:
    lla     t0, _NonTempMoveLimit
    ld      t0, 0(t0)
    sltu    a4, t0, a2
    .size   memset_stream, .-memset_stream

# The edge stores can overlap one another and the aligned interior.
    .option push
    .option arch, +v
.Lvector:
    mv      a3, a0
    li      t0, 16
    bleu    a2, t0, .Ltail
    vsetivli zero, 16, e8, m1, ta, ma
    vmv.v.x v8, a1
    vse8.v  v8, (a0)
    add     a5, a0, a2
    addi    a5, a5, -16
    vse8.v  v8, (a5)
    addi    a3, a0, 16
    andi    a3, a3, -16
.Linterior:
    bgeu    a3, a5, .Ldone
    beqz    a4, .Lstore
    add     zero, zero, t0          # NTL.ALL when supported
.Lstore:
    vse8.v  v8, (a3)
    addi    a3, a3, 16
    j       .Linterior
.Ldone:
    beqz    a4, .Lreturn
    fence   w, w
    ret
    .option pop
    .section .note.GNU-stack,"",@progbits
