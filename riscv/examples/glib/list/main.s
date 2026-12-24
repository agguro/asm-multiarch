# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Build, query, reverse and sort a GLib singly linked list.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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
# Keep each returned head in s1. Optional position or comparator in a2.
    .macro  insert operation, name
    mv      a0, s1
    lla     a1, \name
    call    \operation
    mv      s1, a0
    .endm
    .macro  heading text
    lla     a0, \text
    call    g_print
    .endm

# Linux entry, no arguments. Print four list orders and four lookups.
# The executable owns the static strings. Free only the nodes, exit 0.
    .global _start
    .type   _start, @function
_start:
    mv      s1, zero
    insert  g_slist_append, .Lfred
    insert  g_slist_append, .Lsusie
    insert  g_slist_append, .Lfrank
    insert  g_slist_append, .Lwilma
    insert  g_slist_prepend, .Ljoe
    li      a2, 2
    insert  g_slist_insert, .Lmary

# These extrema bracket even the unsorted middle of this fixture.
    lla     a2, compare
    insert  g_slist_insert_sorted, .Lamy
    lla     a2, compare
    insert  g_slist_insert_sorted, .Lzoe
    heading .Loriginal
    mv      a0, s1
    call    display
    heading .Lnewline

    .irp    name, .Lmike, .Lmary, .Lfred, .Ltyler
    mv      a0, s1
    lla     a1, \name
    call    lookup
    .endr

    heading .Lreverse
    mv      a0, s1
    call    g_slist_reverse
    mv      s1, a0
    call    display

    heading .Lsorted
    mv      a0, s1
    lla     a1, compare
    call    g_slist_sort
    mv      s1, a0
    call    display

    heading .Ldescending
    mv      a0, s1
    lla     a1, reverse_compare
    call    g_slist_sort
    mv      s1, a0
    call    display
    mv      a0, s1
    call    g_slist_free
    mv      a0, zero
    call    exit
    .size   _start, .-_start

# Print the address of the node matching borrowed name a1 in list a0.
# Void, clobbers LP64D volatile state. Preserve both inputs across print.
    .type   lookup, @function
lookup:
    addi    sp, sp, -32
    sd      a0, 0(sp)
    sd      a1, 8(sp)
    sd      ra, 16(sp)
    lla     a0, .Lquery
    call    g_print
    ld      a0, 0(sp)
    ld      a1, 8(sp)
    call    g_slist_find
    mv      a1, a0
    lla     a0, .Lmissing
    beqz    a1, .Lreport
    lla     a0, .Lfound
.Lreport:
    ld      ra, 16(sp)
    addi    sp, sp, 32
    tail    g_print
    .size   lookup, .-lookup

# Borrow list a0. Print each item by index. Void, volatile state changes.
# GSList.data is the first pointer in the node.
    .type   display, @function
display:
    addi    sp, sp, -32
    sd      s1, 0(sp)
    sd      s2, 8(sp)
    sd      ra, 16(sp)
    mv      s1, a0
    mv      s2, zero
.Lnth:
    mv      a0, s1
    mv      a1, s2
    call    g_slist_nth
    beqz    a0, .Ldone
    ld      a1, 0(a0)
    lla     a0, .Litem
    call    g_print
    addi    s2, s2, 1
    j       .Lnth
.Ldone:
    ld      ra, 16(sp)
    ld      s1, 0(sp)
    ld      s2, 8(sp)
    addi    sp, sp, 32
    ret
    .size   display, .-display

# GCompareFunc takes borrowed strings a0 and a1. Return signed order in
# a0 using strcmp, swapping operands for descending order. Volatile state.
    .type   reverse_compare, @function
reverse_compare:
    xor     a0, a0, a1
    xor     a1, a0, a1
    xor     a0, a0, a1
    .size   reverse_compare, .-reverse_compare
    .type   compare, @function
compare:
    tail    strcmp
    .size   compare, .-compare

    .section .note.GNU-stack,"",@progbits
