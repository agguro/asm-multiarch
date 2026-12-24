// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Verify GTree calls with sorted slots and an early-stop walk.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .bss
    .balign 8
compare:
    .skip   8
count:
    .skip   8
pairs:
    .skip   112                     // Seven pairs of pointers

    .section .text
    .p2align 2
    .macro  entry name
    .global \name
    .type   \name, %function
\name:
    .endm

// Test-only doubles use AAPCS64 volatile state. Save comparator x0 for
// insertions and return a process-owned collection of seven unique keys.
    entry   g_tree_new
    adr     x1, compare
    str     x0, [x1]
    adr     x0, pairs
    ret
    .size   g_tree_new, .-g_tree_new

// Insert borrowed x1 and x2 into x0 by shifting larger pairs to the
// right. Preserve the new pair across comparator calls. Void return.
    entry   g_tree_insert
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    str     x30, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    adr     x3, count
    ldr     x4, [x3]
    cmp     x4, #7
    b.hs    .Linvalid
    add     x22, x19, x4, lsl #4
    add     x4, x4, #1
    str     x4, [x3]
.Lprevious:
    cmp     x22, x19
    b.eq    .Lstore
    ldr     x0, [x22, #-16]
    mov     x1, x20
    adr     x2, compare
    ldr     x2, [x2]
    blr     x2
    cmp     w0, #0
    b.le    .Lstore
    ldp     x0, x1, [x22, #-16]
    stp     x0, x1, [x22]
    sub     x22, x22, #16
    b       .Lprevious
.Lstore:
    stp     x20, x21, [x22]
    ldr     x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    ret
.Linvalid:
    brk     #0
    .size   g_tree_insert, .-g_tree_insert

// The lookup key is the same static pointer supplied at insertion.
// Return its value or null. Clobber x1 deliberately to test the reload.
    entry   g_tree_lookup
    adr     x2, count
    ldr     x2, [x2]
.Lfind:
    cbz     x2, .Lmiss
    ldr     x3, [x0]
    cmp     x3, x1
    b.eq    .Lhit
    add     x0, x0, #16
    sub     x2, x2, #1
    b       .Lfind
.Lhit:
    ldr     x0, [x0, #8]
    mov     x1, xzr
    ret
.Lmiss:
    mov     x0, xzr
    ret
    .size   g_tree_lookup, .-g_tree_lookup

    entry   g_tree_height
    mov     w0, #3                  // Synthetic height for the seven keys
    ret
    .size   g_tree_height, .-g_tree_height

    entry   g_tree_nnodes
    adr     x0, count
    ldr     w0, [x0]
    ret
    .size   g_tree_nnodes, .-g_tree_nnodes

// Walk sorted pairs x0 with callback x1 and context x2 until w0 is true.
// Passing all seven pairs without stopping violates this test's contract.
    entry   g_tree_foreach
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    str     x30, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     w22, #7
.Lvisit:
    ldp     x0, x1, [x19], #16
    mov     x2, x21
    blr     x20
    cbnz    w0, .Lstop
    subs    w22, w22, #1
    b.ne    .Lvisit
    b       .Linvalid
.Lstop:
    ldr     x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    ret
    .size   g_tree_foreach, .-g_tree_foreach

    entry   g_tree_destroy
    adr     x1, pairs
    cmp     x0, x1
    b.ne    .Linvalid
    ret
    .size   g_tree_destroy, .-g_tree_destroy

    entry   g_print
    b       printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",%progbits
