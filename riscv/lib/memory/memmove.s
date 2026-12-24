# =============================================================================
# Project:      asm-linux-maintenance
# File:         memmove.s
# Author:       Agner Fog (original memmoveSSE2.asm)
# Date:         2008-07-09 (original)
# Description:  Move overlapping spans using scalar chunks or aligned vector merges.
# Architecture: RISC-V 64 | Linux RV64GC LP64D, optional V 1.0
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .text
    .p2align 2
# Allow overlap. Arguments, return, ISA and clobbers match each copy.
# Unsigned subtraction selects descending addresses only for a
# destination inside the source and higher than its first byte.
    .macro  move_entry name, forward, method
    .global \name
    .type   \name, @function
\name:
    beq     a0, a1, 1f
    sub     t0, a0, a1
    bgeu    t0, a2, 2f
    li      a4, \method
    tail    reverse_chunks
1:
    ret
2:
    tail    \forward
    .size   \name, .-\name
    .endm
    move_entry _memmove, _memcpy, 0
    move_entry memmove_slide, memcpy_slide, 1
    move_entry memmove_gather, memcpy_gather, 2
    move_entry memmove_merge, memcpy_merge, 3

    .section .note.GNU-stack,"",@progbits
