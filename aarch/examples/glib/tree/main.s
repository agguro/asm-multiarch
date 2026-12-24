// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Look up a key and stop a balanced tree walk after four visits.
// Source:       https://github.com/steshaw/gtk-examples (archive attribution)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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
    mov     x0, x19
    adr     x1, \key
    adr     x2, \value
    bl      g_tree_insert
    .endm

// Linux entry, no arguments. x19 owns the tree and w20 keeps exit status
// across destruction. Static keys and values outlive the tree.
// Print lookup, statistics and a partial traversal. Exit 1 on missing Fred.
    .global _start
    .type   _start, %function
_start:
    adrp    x0, :got:strcmp
    ldr     x0, [x0, :got_lo12:strcmp]
    bl      g_tree_new
    mov     x19, x0
    insert  .Lfred, .Lloud
    insert  .Lmary, .Lobnoxious
    insert  .Lsue, .Ldrunk
    insert  .Ljohn, .Lquiet
    insert  .Lshelley, .Lcivil
    insert  .Lmark, .Lstrange
    insert  .Lrenato, .Lmighty

    mov     w20, #1
    mov     x0, x19
    adr     x1, .Lfred
    bl      g_tree_lookup
    cbz     x0, .Ldestroy
    mov     x2, x0
    adr     x1, .Lfred               // Lookup may overwrite x1
    adr     x0, .Llookup
    bl      g_print
    mov     x0, x19
    bl      g_tree_height
    mov     w1, w0
    adr     x0, .Lheight
    bl      g_print
    mov     x0, x19
    bl      g_tree_nnodes
    mov     w1, w0
    adr     x0, .Lnodes
    bl      g_print
    adr     x0, .Lheading
    bl      g_print
    mov     x0, x19
    adr     x1, display
    adr     x2, .Larrow
    bl      g_tree_foreach
    mov     w20, wzr
.Ldestroy:
    mov     x0, x19
    bl      g_tree_destroy
    mov     w0, w20
    bl      exit
    .size   _start, .-_start

// GTraverseFunc receives borrowed key, value and arrow in x0, x1 and x2.
// Print one node. Return true in w0 on visit four to end this walk.
// AAPCS64 volatile state changes. The visit count is process-local.
    .type   display, %function
display:
    stp     x29, x30, [sp, #-16]!
    mov     x3, x1
    mov     x1, x0
    adr     x0, .Lnode
    bl      g_print
    adr     x1, .Lvisited
    ldrb    w0, [x1]
    add     w0, w0, #1
    strb    w0, [x1]
    cmp     w0, #NNODES
    cset    w0, hs
    ldp     x29, x30, [sp], #16
    ret
    .size   display, .-display

    .section .note.GNU-stack,"",%progbits
