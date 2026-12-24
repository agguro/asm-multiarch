// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Build, query, reverse and sort a GLib singly linked list.
// Source:       https://github.com/steshaw/gtk-examples (archive attribution)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
.Lfred:
    .asciz  "Fred"
.Lsusie:
    .asciz  "Susie"
.Lfrank:
    .asciz  "Frank"
.Lwilma:
    .asciz  "Wilma"
.Lmary:
    .asciz  "Mary"
.Ljoe:
    .asciz  "Joe"
.Lmike:
    .asciz  "Mike"
.Ltyler:
    .asciz  "Tyler"
.Lamy:
    .asciz  "Amy"
.Lzoe:
    .asciz  "Zoe"
.Loriginal:
    .asciz  "original list\n-------------\n"
.Lreverse:
    .asciz  "\nreversing list\n--------------\n"
.Lsorted:
    .asciz  "\nsorted list\n-----------\n"
.Ldescending:
    .asciz  "\nreverse sorted list\n-------------------\n"
.Lmissing:
    .asciz  "not found.\n"
.Lfound:
    .asciz  "found at %p.\n"
.Litem:
    .asciz  "%s \n"
.Lnewline:
    .asciz  "\n"
.Lquery:
    .asciz  "looking up %s : "

    .section .text

    .p2align 2
// Keep each returned head in x19. Optional position or comparator in x2.
    .macro  insert operation, name
    mov     x0, x19
    adr     x1, \name
    bl      \operation
    mov     x19, x0
    .endm
    .macro  heading text
    adr     x0, \text
    bl      g_print
    .endm

// Linux entry, no arguments. Print four list orders and four lookups.
// The executable owns the static strings. Free only the nodes, exit 0.
    .global _start
    .type   _start, %function
_start:
    mov     x19, xzr
    insert  g_slist_append, .Lfred
    insert  g_slist_append, .Lsusie
    insert  g_slist_append, .Lfrank
    insert  g_slist_append, .Lwilma
    insert  g_slist_prepend, .Ljoe
    mov     w2, #2
    insert  g_slist_insert, .Lmary

// These extrema bracket even the unsorted middle of this fixture.
    adr     x2, compare
    insert  g_slist_insert_sorted, .Lamy
    adr     x2, compare
    insert  g_slist_insert_sorted, .Lzoe
    heading .Loriginal
    mov     x0, x19
    bl      display
    heading .Lnewline

    .irp    name, .Lmike, .Lmary, .Lfred, .Ltyler
    mov     x0, x19
    adr     x1, \name
    bl      lookup
    .endr

    heading .Lreverse
    mov     x0, x19
    bl      g_slist_reverse
    mov     x19, x0
    bl      display

    heading .Lsorted
    mov     x0, x19
    adr     x1, compare
    bl      g_slist_sort
    mov     x19, x0
    bl      display

    heading .Ldescending
    mov     x0, x19
    adr     x1, reverse_compare
    bl      g_slist_sort
    mov     x19, x0
    bl      display
    mov     x0, x19
    bl      g_slist_free
    mov     w0, wzr
    bl      exit
    .size   _start, .-_start

// Print the address of the node matching borrowed name x1 in list x0.
// Void, clobbers AAPCS64 volatile state. Preserve both inputs across print.
    .type   lookup, %function
lookup:
    stp     x0, x1, [sp, #-32]!
    str     x30, [sp, #16]
    adr     x0, .Lquery
    bl      g_print
    ldp     x0, x1, [sp]
    bl      g_slist_find
    mov     x1, x0
    adr     x0, .Lmissing
    cbz     x1, .Lreport
    adr     x0, .Lfound
.Lreport:
    ldr     x30, [sp, #16]
    add     sp, sp, #32
    b       g_print
    .size   lookup, .-lookup

// Borrow list x0. Print each item by index. Void, volatile state changes.
// GSList.data is the first pointer in the node.
    .type   display, %function
display:
    stp     x19, x20, [sp, #-32]!
    str     x30, [sp, #16]
    mov     x19, x0
    mov     w20, wzr
.Lnth:
    mov     x0, x19
    mov     w1, w20
    bl      g_slist_nth
    cbz     x0, .Ldone
    ldr     x1, [x0]
    adr     x0, .Litem
    bl      g_print
    add     w20, w20, #1
    b       .Lnth
.Ldone:
    ldr     x30, [sp, #16]
    ldp     x19, x20, [sp], #32
    ret
    .size   display, .-display

// GCompareFunc takes borrowed strings x0 and x1. Return signed order in
// w0 using strcmp, swapping operands for descending order. Volatile state.
    .type   reverse_compare, %function
reverse_compare:
    eor     x0, x0, x1
    eor     x1, x0, x1
    eor     x0, x0, x1
    .size   reverse_compare, .-reverse_compare
    .type   compare, %function
compare:
    b       strcmp
    .size   compare, .-compare

    .section .note.GNU-stack,"",%progbits
