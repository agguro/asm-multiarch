// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Check pointer replacement and GHFunc calls with a bounded table.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .bss
    .balign 8
table:
    .skip   16 * 10                 // Static key and value pointer slots
    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, %function
\name:
    .endm

// Test-only AAPCS64 doubles use volatile registers and NZCV. The table
// has one lifetime. Check both function pointers before returning it.
    entry   g_hash_table_new
    adrp    x2, :got:g_direct_hash
    ldr     x2, [x2, :got_lo12:g_direct_hash]
    cmp     x0, x2
    b.ne    .Linvalid
    adrp    x2, :got:g_direct_equal
    ldr     x2, [x2, :got_lo12:g_direct_equal]
    cmp     x1, x2
    b.ne    .Linvalid
    adr     x0, table
    ret
.Linvalid:
    brk     #0
    .size   g_hash_table_new, .-g_hash_table_new

    entry   g_direct_hash
    mov     w0, w0
    ret
    .size   g_direct_hash, .-g_direct_hash

    entry   g_direct_equal
    cmp     x0, x1
    cset    w0, eq
    ret
    .size   g_direct_equal, .-g_direct_equal

// x0 table, x1 key and x2 value. Linear search suffices to check identity.
// Return true only if occupying a previously empty slot.
    entry   g_hash_table_insert
    mov     w3, #10
.Lslot:
    ldr     x4, [x0]
    cbz     x4, .Lstore
    cmp     x4, x1
    b.eq    .Lstore
    add     x0, x0, #16
    subs    w3, w3, #1
    b.ne    .Lslot
    b       .Linvalid
.Lstore:
    stp     x1, x2, [x0]
    cmp     x4, #0
    cset    w0, eq
    ret
    .size   g_hash_table_insert, .-g_hash_table_insert

// Visit all occupied slots in reverse order. Preserve callback x1 and its
// context x2 across each invocation. No return value.
    entry   g_hash_table_foreach
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    str     x30, [sp, #32]
    mov     x19, x0
    add     x20, x0, #160
    mov     x21, x1
    mov     x22, x2
.Lprevious:
    ldp     x0, x1, [x20, #-16]!
    cbz     x0, .Lskip
    mov     x2, x22
    blr     x21
.Lskip:
    cmp     x20, x19
    b.ne    .Lprevious
    ldr     x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    ret
    .size   g_hash_table_foreach, .-g_hash_table_foreach

    entry   g_hash_table_destroy
    adr     x1, table
    cmp     x0, x1
    b.ne    .Linvalid
    ret
    .size   g_hash_table_destroy, .-g_hash_table_destroy

    entry   g_print
    b       printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",%progbits
