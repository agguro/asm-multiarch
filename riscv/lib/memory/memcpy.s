# =============================================================================
# Project:      asm-linux-maintenance
# File:         memcpy.s
# Author:       Agner Fog (original memcpySSE2.asm)
# Date:         2008-07-09, revised 2008-08-24 (original)
# Description:  Copy disjoint spans using scalar chunks or aligned vector merges.
# Architecture: RISC-V 64 | Linux RV64GC LP64D, optional V 1.0
# Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
# =============================================================================

    .section .data
    .balign 8
    .global _CacheBypassLimit, _NonTempMoveLimit
    .protected _CacheBypassLimit, _NonTempMoveLimit
    .type   _CacheBypassLimit, @object
    .type   _NonTempMoveLimit, @object
_CacheBypassLimit:
_NonTempMoveLimit:
    .quad   4194304
    .size   _CacheBypassLimit, 8
    .size   _NonTempMoveLimit, 8

    .section .text
    .p2align 2
# Disjoint destination a0 and source a1, length a2. Return original a0.
# Clobber a1-a7 and t0-t6. Vector methods require V and may also change
# v4-v23, vl and vtype. Source blocks must be readable to 16-byte edges.
    .macro  copy_entry name, method
    .global \name
    .type   \name, @function
\name:
    li      a4, \method
    j       .Lforward
    .size   \name, .-\name
    .endm
    copy_entry _memcpy, 0
    copy_entry memcpy_slide, 1
    copy_entry memcpy_gather, 2
    copy_entry memcpy_merge, 3

# Emit a separate traversal for each direction. Backward cursors start
# just beyond the range. Fetch a complete chunk before its store so a
# small displacement cannot overwrite bytes still needed by that chunk.
    .macro  advance amount, reverse
    .if     \reverse
    addi    a1, a1, -\amount
    addi    a3, a3, -\amount
    .else
    addi    a1, a1, \amount
    addi    a3, a3, \amount
    .endif
    .endm

    .option push
    .option arch, +v
    .macro  traverse reverse
    beqz    a4, .Lsmall\@
    li      t0, 64
    bltu    a2, t0, .Lsmall\@
.Lpeel\@:
    andi    t0, a3, 15
    beqz    t0, .Lbulk\@
    .if     \reverse
    advance 1, 1
    .endif
    lbu     t0, 0(a1)
    sb      t0, 0(a3)
    .if     !\reverse
    advance 1, 0
    .endif
    addi    a2, a2, -1
    j       .Lpeel\@
.Lbulk\@:
    lla     t0, _CacheBypassLimit
    ld      t0, 0(t0)
    andi    t1, a2, -32
    sltu    a5, t0, t1
    andi    a6, a1, 15
    li      a7, 32
.Lblock\@:
    .if     \reverse
    advance 32, 1
    .endif
    vsetvli zero, a7, e8, m4, ta, ma
    bnez    a6, .Lunaligned\@
    vle8.v  v16, (a1)
    j       .Lstore\@
.Lunaligned\@:
    sub     t0, a1, a6
    li      t1, 48
    vsetvli zero, t1, e8, m4, ta, ma
    li      t2, 3
    beq     a4, t2, .Lmerge\@
# The containing three blocks fit even at VLEN 128 with LMUL four.
    vle8.v  v8, (t0)
    vsetvli zero, a7, e8, m4, ta, ma
    li      t2, 1
    bne     a4, t2, .Lgather\@
    vslidedown.vx v16, v8, a6
    j       .Lstore\@
.Lgather\@:
    vid.v   v4
    vadd.vx v4, v4, a6
    vrgather.vv v16, v8, v4
    j       .Lstore\@
.Lmerge\@:
# Keep zeros above the first 32 bytes. Shift the lower and upper
# fragments in opposite directions and OR their disjoint lanes.
    vmv.v.i v8, 0
    vsetvli zero, a7, e8, m4, tu, ma
    vle8.v  v8, (t0)
    addi    t0, t0, 32
    vsetivli zero, 16, e8, m4, ta, ma
    vle8.v  v12, (t0)
    vsetvli zero, a7, e8, m4, ta, ma
    sub     t1, a7, a6
    vmv.v.i v20, 0
    vslideup.vx v20, v12, t1
    vslidedown.vx v16, v8, a6
    vor.vv  v16, v16, v20
.Lstore\@:
    beqz    a5, .Lcached\@
    add     zero, zero, t0          # NTL.ALL hint (x5), harmless on RV64I
.Lcached\@:
    vse8.v  v16, (a3)
    .if     !\reverse
    advance 32, 0
    .endif
    addi    a2, a2, -32
    bgeu    a2, a7, .Lblock\@
    beqz    a5, .Lsmall\@
    fence   w, w
.Lsmall\@:
# Only issue naturally aligned integer loads and stores. Try each
# width in turn, including byte copies for unlike alignments.
    .irp    n, 8, 4, 2, 1
    or      t0, a1, a3
    andi    t0, t0, (\n-1)
    bnez    t0, 2f
    li      t1, \n
1:
    bltu    a2, t1, 2f
    .if     \reverse
    advance \n, 1
    .endif
    .if     \n == 8
    ld      t0, 0(a1)
    sd      t0, 0(a3)
    .elseif \n == 4
    lw      t0, 0(a1)
    sw      t0, 0(a3)
    .elseif \n == 2
    lh      t0, 0(a1)
    sh      t0, 0(a3)
    .else
    lbu     t0, 0(a1)
    sb      t0, 0(a3)
    .endif
    .if     !\reverse
    advance \n, 0
    .endif
    sub     a2, a2, t1
    j       1b
2:
    .endr
    ret
    .endm
.Lforward:
    mv      a3, a0
    traverse 0

# Private reverse entry for memmove. a4 selects the same method.
    .global reverse_chunks
    .hidden reverse_chunks
    .type   reverse_chunks, @function
reverse_chunks:
    add     a3, a0, a2
    add     a1, a1, a2
    traverse 1
    .size   reverse_chunks, .-reverse_chunks
    .option pop
    .section .note.GNU-stack,"",@progbits
