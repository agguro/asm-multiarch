# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Look up a key and stop a balanced tree walk after four visits.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
    .equ    NNODES, 4
.Lfred:
    .asciz  "Fred"
.Lloud:
    .asciz  "Loud"
.Lmary:
    .asciz  "Mary"
.Lobnoxious:
    .asciz  "Obnoxious"
.Lsue:
    .asciz  "Sue"
.Ldrunk:
    .asciz  "Drunk"
.Ljohn:
    .asciz  "John"
.Lquiet:
    .asciz  "Quiet"
.Lshelley:
    .asciz  "Shelley"
.Lcivil:
    .asciz  "Civil"
.Lmark:
    .asciz  "Mark"
.Lstrange:
    .asciz  "Strange"
.Lrenato:
    .asciz  "Renato"
.Lmighty:
    .asciz  "Mighty"
.Llookup:
    .asciz  "Looking up %s => value %s\n"
.Lheight:
    .asciz  "Tree height: %d\n"
.Lnodes:
    .asciz  "Tree nodes: %d\n"
.Lheading:
    .asciz  "Tree:\n"
.Lnode:
    .asciz  "key: %s %s value: %s\n"
.Larrow:
    .asciz  "=>"

    .section .bss
.Lvisited:
    .skip   1

    .section .text

    .p2align 2
    .macro  insert key, value
    mv      a0, s1
    lla     a1, \key
    lla     a2, \value
    call    g_tree_insert
    .endm

# Linux entry, no arguments. s1 owns the tree and s2 keeps exit status
# across destruction. Static keys and values outlive the tree.
# Print lookup, statistics and a partial traversal. Exit 1 on missing Fred.
    .global _start
    .type   _start, @function
_start:
    la      a0, strcmp
    call    g_tree_new
    mv      s1, a0
    insert  .Lfred, .Lloud
    insert  .Lmary, .Lobnoxious
    insert  .Lsue, .Ldrunk
    insert  .Ljohn, .Lquiet
    insert  .Lshelley, .Lcivil
    insert  .Lmark, .Lstrange
    insert  .Lrenato, .Lmighty

    li      s2, 1
    mv      a0, s1
    lla     a1, .Lfred
    call    g_tree_lookup
    beqz    a0, .Ldestroy
    mv      a2, a0
    lla     a1, .Lfred              # Lookup may overwrite a1
    lla     a0, .Llookup
    call    g_print
    mv      a0, s1
    call    g_tree_height
    mv      a1, a0
    lla     a0, .Lheight
    call    g_print
    mv      a0, s1
    call    g_tree_nnodes
    mv      a1, a0
    lla     a0, .Lnodes
    call    g_print
    lla     a0, .Lheading
    call    g_print
    mv      a0, s1
    lla     a1, display
    lla     a2, .Larrow
    call    g_tree_foreach
    mv      s2, zero
.Ldestroy:
    mv      a0, s1
    call    g_tree_destroy
    mv      a0, s2
    call    exit
    .size   _start, .-_start

# GTraverseFunc receives borrowed key, value and arrow in a0, a1 and a2.
# Print one node. Return true in a0 on visit four to end this walk.
# LP64D volatile state changes. The visit count is process-local.
    .type   display, @function
display:
    addi    sp, sp, -16
    sd      ra, 8(sp)
    mv      a3, a1
    mv      a1, a0
    lla     a0, .Lnode
    call    g_print
    lla     a1, .Lvisited
    lbu     a0, 0(a1)
    addi    a0, a0, 1
    sb      a0, 0(a1)
    li      t6, NNODES
    sltu    a0, a0, t6
    xori    a0, a0, 1
    ld      ra, 8(sp)
    addi    sp, sp, 16
    ret
    .size   display, .-display

    .section .note.GNU-stack,"",@progbits
