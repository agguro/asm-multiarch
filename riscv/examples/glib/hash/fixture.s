# =============================================================================
# Project:      asm-linux-maintenance
# File:         fixture.s
# Description:  Check pointer replacement and GHFunc calls with a bounded table.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .bss
    .balign 8
table:
    .skip   16 * 10                 # Static key and value pointer slots
    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, @function
\name:
    .endm

# Test-only LP64D doubles use volatile registers. The table
# has one lifetime. Check both function pointers before returning it.
    entry   g_hash_table_new
    la      a2, g_direct_hash
    bne     a0, a2, .Linvalid
    la      a2, g_direct_equal
    bne     a1, a2, .Linvalid
    lla     a0, table
    ret
.Linvalid:
    ebreak
    .size   g_hash_table_new, .-g_hash_table_new

    entry   g_direct_hash
    sext.w  a0, a0
    ret
    .size   g_direct_hash, .-g_direct_hash

    entry   g_direct_equal
    xor     a0, a0, a1
    seqz    a0, a0
    ret
    .size   g_direct_equal, .-g_direct_equal

# a0 table, a1 key and a2 value. Linear search suffices to check identity.
# Return true only if occupying a previously empty slot.
    entry   g_hash_table_insert
    li      a3, 10
.Lslot:
    ld      a4, 0(a0)
    beqz    a4, .Lstore
    beq     a4, a1, .Lstore
    addi    a0, a0, 16
    addi    a3, a3, -1
    bne     a3, zero, .Lslot
    j       .Linvalid
.Lstore:
    sd      a1, 0(a0)
    sd      a2, 8(a0)
    seqz    a0, a4
    ret
    .size   g_hash_table_insert, .-g_hash_table_insert

# Visit all occupied slots in reverse order. Preserve callback a1 and its
# context a2 across each invocation. No return value.
    entry   g_hash_table_foreach
    addi    sp, sp, -48
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      s3, 16(sp)
    sd      s4, 24(sp)
    sd      ra, 32(sp)
    mv      s1, a0
    addi    s2, a0, 160
    mv      s3, a1
    mv      s4, a2
.Lprevious:
    addi    s2, s2, -16
    ld      a0, 0(s2)
    ld      a1, 8(s2)
    beqz    a0, .Lskip
    mv      a2, s4
    jalr    s3
.Lskip:
    bne     s2, s1, .Lprevious
    ld      ra, 32(sp)
    ld      s3, 16(sp)
    ld      s4, 24(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 48
    ret
    .size   g_hash_table_foreach, .-g_hash_table_foreach

    entry   g_hash_table_destroy
    lla     a1, table
    bne     a0, a1, .Linvalid
    ret
    .size   g_hash_table_destroy, .-g_hash_table_destroy

    entry   g_print
    tail    printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",@progbits
