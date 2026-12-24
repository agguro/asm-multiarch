# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Verify GTree calls with sorted slots and an early-stop walk.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .bss
    .balign 8
compare:
    .skip   8
count:
    .skip   8
pairs:
    .skip   112                     # Seven pairs of pointers

    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, @function
\name:
    .endm

# Test-only doubles use LP64D volatile state. Save comparator a0 for
# insertions and return a process-owned collection of seven unique keys.
    entry   g_tree_new
    lla     a1, compare
    sd      a0, 0(a1)
    lla     a0, pairs
    ret
    .size   g_tree_new, .-g_tree_new

# Insert borrowed a1 and a2 into a0 by shifting larger pairs to the
# right. Preserve the new pair across comparator calls. Void return.
    entry   g_tree_insert
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      ra, 32(sp)
    mv      s1, a0
    mv      s2, a1
    mv      s3, a2
    lla     a3, count
    ld      a4, 0(a3)
    li      t6, 7
    bgeu    a4, t6, .Linvalid
    slli    t5, a4, 4
    add     s4, s1, t5
    addi    a4, a4, 1
    sd      a4, 0(a3)
.Lprevious:
    beq     s4, s1, .Lstore
    ld      a0, -16(s4)
    mv      a1, s2
    lla     a2, compare
    ld      a2, 0(a2)
    jalr    a2
    ble     a0, zero, .Lstore
    ld      a0, -16(s4)
    ld      a1, -8(s4)
    sd      a0, 0(s4)
    sd      a1, 8(s4)
    addi    s4, s4, -16
    j       .Lprevious
.Lstore:
    sd      s2, 0(s4)
    sd      s3, 8(s4)
    ld      ra, 32(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
.Linvalid:
    ebreak
    .size   g_tree_insert, .-g_tree_insert

# The lookup key is the same static pointer supplied at insertion.
# Return its value or null. Clobber a1 deliberately to test the reload.
    entry   g_tree_lookup
    lla     a2, count
    ld      a2, 0(a2)
.Lfind:
    beqz    a2, .Lmiss
    ld      a3, 0(a0)
    beq     a3, a1, .Lhit
    addi    a0, a0, 16
    addi    a2, a2, -1
    j       .Lfind
.Lhit:
    ld      a0, 8(a0)
    mv      a1, zero
    ret
.Lmiss:
    mv      a0, zero
    ret
    .size   g_tree_lookup, .-g_tree_lookup

    entry   g_tree_height
    li      a0, 3                   # Synthetic height for the seven keys
    ret
    .size   g_tree_height, .-g_tree_height

    entry   g_tree_nnodes
    lla     a0, count
    lw      a0, 0(a0)
    ret
    .size   g_tree_nnodes, .-g_tree_nnodes

# Walk sorted pairs a0 with callback a1 and context a2 until a0 is true.
# Passing all seven pairs without stopping violates this test's contract.
    entry   g_tree_foreach
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      ra, 32(sp)
    mv      s1, a0
    mv      s2, a1
    mv      s3, a2
    li      s4, 7
.Lvisit:
    ld      a0, 0(s1)
    ld      a1, 8(s1)
    addi    s1, s1, 16
    mv      a2, s3
    jalr    s2
    bnez    a0, .Lstop
    addi    s4, s4, -1
    bne     s4, zero, .Lvisit
    j       .Linvalid
.Lstop:
    ld      ra, 32(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
    .size   g_tree_foreach, .-g_tree_foreach

    entry   g_tree_destroy
    lla     a1, pairs
    bne     a0, a1, .Linvalid
    ret
    .size   g_tree_destroy, .-g_tree_destroy

    entry   g_print
    tail    printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",@progbits
