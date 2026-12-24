// =============================================================================
// Project:      asm-linux-maintenance
// File:         fixture.s
// Description:  Exercise GSList calls with eight indexed data slots.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    .type   \name, %function
\name:
    .endm
    .macro  length reg
    adr     x9, count
    ldr     \reg, [x9]
    .endm

// Test-only doubles use AAPCS64 volatile state. Expect the head last
// returned. Slots have fixed addresses for the process lifetime.
// x0 points at the current slot array (initially null).
    .macro  validate
    length  x10
    adr     x11, slots
    cmp     x10, #0
    csel    x11, xzr, x11, eq
    cmp     x0, x11
    b.ne    .Linvalid
    .endm

// Insert borrowed pointer x1 into slot w2, shifting the suffix right.
// Return the array base. Only positions used by this example are valid.
    entry   g_slist_append
    length  x2
    b       .Linsert
    .size   g_slist_append, .-g_slist_append

    entry   g_slist_prepend
    mov     w2, wzr
    b       .Linsert
    .size   g_slist_prepend, .-g_slist_prepend

    entry   g_slist_insert
.Linsert:
    validate
    adr     x0, slots
    cmp     x10, #8
    b.hs    .Linvalid
    cmp     x2, x10
    b.hi    .Linvalid
    add     x3, x10, #1
    str     x3, [x9]
.Lmove:
    cmp     x10, x2
    b.eq    .Lstore
    sub     x10, x10, #1
    add     x3, x0, x10, lsl #3
    ldr     x4, [x3]
    str     x4, [x3, #8]
    b       .Lmove
.Lstore:
    str     x1, [x0, x2, lsl #3]
    ret
.Linvalid:
    brk     #0
    .size   g_slist_insert, .-g_slist_insert

// Search for the first larger element using comparator x2. Preserve
// arguments and index across callbacks. Tail-call the positional insert.
    entry   g_slist_insert_sorted
    validate
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    str     x30, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x2
    mov     x22, xzr
.Lsearch:
    length  x10
    cmp     x22, x10
    b.eq    .Lplace
    mov     x0, x20
    ldr     x1, [x19, x22, lsl #3]
    blr     x21
    cmp     w0, #0
    b.le    .Lplace
    add     x22, x22, #1
    b       .Lsearch
.Lplace:
    mov     x0, x19
    mov     x1, x20
    mov     x2, x22
    ldr     x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    b       .Linsert
    .size   g_slist_insert_sorted, .-g_slist_insert_sorted

// Return a slot address or null. Only the data field is used by callers.
    entry   g_slist_nth
    validate
    cmp     w1, w10
    add     x2, x0, w1, uxtw #3
    csel    x0, x2, xzr, lo
    ret
    .size   g_slist_nth, .-g_slist_nth

    entry   g_slist_find
    validate
.Lfind:
    cbz     x10, .Labsent
    ldr     x2, [x0]
    cmp     x1, x2
    b.eq    .Lfound
    add     x0, x0, #8
    sub     x10, x10, #1
    b       .Lfind
.Labsent:
    mov     x0, xzr
.Lfound:
    ret
    .size   g_slist_find, .-g_slist_find

// Reverse the eight slots in place and return their base.
    entry   g_slist_reverse
    validate
    mov     x1, xzr
.Lswap:
    sub     x10, x10, #1
    cmp     x1, x10
    b.hs    .Ldone
    ldr     x2, [x0, x1, lsl #3]
    ldr     x3, [x0, x10, lsl #3]
    str     x2, [x0, x10, lsl #3]
    str     x3, [x0, x1, lsl #3]
    add     x1, x1, #1
    b       .Lswap
.Ldone:
    ret
    .size   g_slist_reverse, .-g_slist_reverse

// Compare each pair via x1, putting the smaller item first. Return base.
    entry   g_slist_sort
    validate
    stp     x19, x20, [sp, #-48]!
    stp     x21, x22, [sp, #16]
    stp     x23, x30, [sp, #32]
    mov     x19, x0
    mov     x20, x1
    mov     x21, x0
    add     x23, x0, x10, lsl #3
.Louter:
    add     x22, x21, #8
.Linner:
    cmp     x22, x23
    b.hs    .Ladvance
    ldr     x0, [x21]
    ldr     x1, [x22]
    blr     x20
    cmp     w0, #0
    b.le    .Lkeep
    ldr     x0, [x21]
    ldr     x1, [x22]
    str     x1, [x21]
    str     x0, [x22]
.Lkeep:
    add     x22, x22, #8
    b       .Linner
.Ladvance:
    add     x21, x21, #8
    cmp     x21, x23
    b.lo    .Louter
    mov     x0, x19
    ldp     x23, x30, [sp, #32]
    ldp     x21, x22, [sp, #16]
    ldp     x19, x20, [sp], #48
    ret
    .size   g_slist_sort, .-g_slist_sort

    entry   g_slist_free
    validate
    str     xzr, [x9]
    ret
    .size   g_slist_free, .-g_slist_free

    entry   g_print
    b       printf
    .size   g_print, .-g_print

    .section .note.GNU-stack,"",%progbits
