# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Exercise GSList calls with eight indexed data slots.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .bss
    .balign 8
slots:
    .skip   64
count:
    .skip   8

    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, @function
\name:
    .endm
    .macro  length reg
    lla     t0, count
    ld      \reg, 0(t0)
    .endm

# Test-only doubles use LP64D volatile state. Expect the head last
# returned. Slots have fixed addresses for the process lifetime.
# a0 points at the current slot array (initially null).
    .macro  validate
    length  t1
    lla     t2, slots
    bnez    t1, 1f
    mv      t2, zero
1:
    bne     a0, t2, .Linvalid
    .endm

# Insert borrowed pointer a1 into slot a2, shifting the suffix right.
# Return the array base. Only positions used by this example are valid.
    entry   g_slist_append
    length  a2
    j       .Linsert
    .size   g_slist_append, .-g_slist_append

    entry   g_slist_prepend
    mv      a2, zero
    j       .Linsert
    .size   g_slist_prepend, .-g_slist_prepend

    entry   g_slist_insert
.Linsert:
    validate
    lla     a0, slots
    li      t6, 8
    bgeu    t1, t6, .Linvalid
    bgtu    a2, t1, .Linvalid
    addi    a3, t1, 1
    sd      a3, 0(t0)
.Lmove:
    beq     t1, a2, .Lstore
    addi    t1, t1, -1
    slli    t5, t1, 3
    add     a3, a0, t5
    ld      a4, 0(a3)
    sd      a4, 8(a3)
    j       .Lmove
.Lstore:
    slli    t5, a2, 3
    add     t5, a0, t5
    sd      a1, 0(t5)
    ret
.Linvalid:
    ebreak
    .size   g_slist_insert, .-g_slist_insert

# Search for the first larger element using comparator a2. Preserve
# arguments and index across callbacks. Tail-call the positional insert.
    entry   g_slist_insert_sorted
    validate
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      ra, 32(sp)
    mv      s1, a0
    mv      s2, a1
    mv      s3, a2
    mv      s4, zero
.Lsearch:
    length  t1
    beq     s4, t1, .Lplace
    mv      a0, s2
    slli    t5, s4, 3
    add     t5, s1, t5
    ld      a1, 0(t5)
    jalr    s3
    ble     a0, zero, .Lplace
    addi    s4, s4, 1
    j       .Lsearch
.Lplace:
    mv      a0, s1
    mv      a1, s2
    mv      a2, s4
    ld      ra, 32(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    j       .Linsert
    .size   g_slist_insert_sorted, .-g_slist_insert_sorted

# Return a slot address or null. Only the data field is used by callers.
    entry   g_slist_nth
    validate
    slli    t5, a1, 3
    add     a2, a0, t5
    bgeu    a1, t1, .Labsent
    mv      a0, a2
    ret
    .size   g_slist_nth, .-g_slist_nth

    entry   g_slist_find
    validate
.Lfind:
    beqz    t1, .Labsent
    ld      a2, 0(a0)
    beq     a1, a2, .Lfound
    addi    a0, a0, 8
    addi    t1, t1, -1
    j       .Lfind
.Labsent:
    mv      a0, zero
.Lfound:
    ret
    .size   g_slist_find, .-g_slist_find

# Reverse the eight slots in place and return their base.
    entry   g_slist_reverse
    validate
    mv      a1, zero
.Lswap:
    addi    t1, t1, -1
    bgeu    a1, t1, .Ldone
    slli    t2, a1, 3
    add     t2, a0, t2
    slli    t3, t1, 3
    add     t3, a0, t3
    ld      a2, 0(t2)
    ld      a3, 0(t3)
    sd      a2, 0(t3)
    sd      a3, 0(t2)
    addi    a1, a1, 1
    j       .Lswap
.Ldone:
    ret
    .size   g_slist_reverse, .-g_slist_reverse

# Compare each pair via a1, putting the smaller item first. Return base.
    entry   g_slist_sort
    validate
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      s5, 32(sp)
    sd      ra, 40(sp)
    mv      s1, a0
    mv      s2, a1
    mv      s3, a0
    slli    t5, t1, 3
    add     s5, a0, t5
.Louter:
    addi    s4, s3, 8
.Linner:
    bgeu    s4, s5, .Ladvance
    ld      a0, 0(s3)
    ld      a1, 0(s4)
    jalr    s2
    ble     a0, zero, .Lkeep
    ld      a0, 0(s3)
    ld      a1, 0(s4)
    sd      a1, 0(s3)
    sd      a0, 0(s4)
.Lkeep:
    addi    s4, s4, 8
    j       .Linner
.Ladvance:
    addi    s3, s3, 8
    bltu    s3, s5, .Louter
    mv      a0, s1
    ld      s5, 32(sp)
    ld      ra, 40(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
    .size   g_slist_sort, .-g_slist_sort

    entry   g_slist_free
    validate
    sd      zero, 0(t0)
    ret
    .size   g_slist_free, .-g_slist_free

    entry   g_print
    tail    printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",@progbits
