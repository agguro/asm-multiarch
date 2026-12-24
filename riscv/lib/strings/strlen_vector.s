# =============================================================================
# Project:      asm-linux-maintenance
# File:         strlen_vector.s
# Author:       Agner Fog (original strlenSSE2.asm)
# Date:         2008-07-06 (original)
# Description:  Scan fixed aligned groups of 16 bytes with RVV mask operations.
# Architecture: RISC-V 64 | Linux RV64GC plus V 1.0 | LP64D
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text
    .p2align 2
    .option push
    .option arch, +v

# Caller checks Linux HWCAP V first. a0 points to a NUL-terminated
# string in readable aligned 16-byte blocks. Return byte length in a0.
# Clobber t0-t2, v0-v3, vl and vtype. No writes or error return.
    .global strlen_vector
    .type   strlen_vector, @function
strlen_vector:
    andi    t0, a0, -16
    andi    t1, a0, 15
    vsetivli zero, 16, e8, m1, ta, ma
    vid.v   v1
.Lscan:
    vle8.v  v2, (t0)
    vmseq.vi v0, v2, 0
    vmsgeu.vx v3, v1, t1            # Discard earlier matches on first load.
    vmand.mm v0, v0, v3
    vfirst.m t2, v0
    bgez    t2, .Lhit
    li      t1, 0
    addi    t0, t0, 16
    j       .Lscan
.Lhit:
    add     t0, t0, t2
    sub     a0, t0, a0
    ret
    .size   strlen_vector, .-strlen_vector
    .option pop

    .section .note.GNU-stack,"",@progbits
