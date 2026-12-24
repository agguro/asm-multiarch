# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show direct pointer keys and replacement in a GLib hash table.
# Source:       https://github.com/steshaw/gtk-examples (archive attribution)
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
.Lformat:
    .asciz  "%p : %s %s %s\n"
.Larrow:
    .asciz  "=>"
.Lfred:
    .asciz  "Fred"
.Lmary:
    .asciz  "Mary"
.Lsue:
    .asciz  "Sue"
.Ljohn:
    .asciz  "John"
.Lshelley:
    .asciz  "Shelley"
.Lmarkus:
    .asciz  "Markus"
.Lrenato:
    .asciz  "Renato"
.Lboring:
    .asciz  "Boring"
.Lshifty:
    .asciz  "Shifty"
.Lnice:
    .asciz  "Nice"
.Lstrange:
    .asciz  "Strange"
.Labnormal:
    .asciz  "Abnormal"
.Labsent:
    .asciz  "Absent minded"
.Lparanoid:
    .asciz  "Paranoid"
.Lsmart:
    .asciz  "Smart"
.Lintelligent:
    .asciz  "Intelligent"
.Lstubby:
    .asciz  "Stubby toes"

    .section .data.rel.ro, "aw", @progbits
    .balign 8
.Lpairs:
    .quad   .Lfred, .Lboring
    .quad   .Lmary, .Lshifty
    .quad   .Lsue, .Lnice
    .quad   .Ljohn, .Lstrange
    .quad   .Lshelley, .Labnormal
    .quad   .Lmarkus, .Labsent
    .quad   .Lrenato, .Lparanoid
    .quad   .Lrenato, .Lsmart
    .quad   .Lrenato, .Lintelligent
    .quad   .Lrenato, .Lstubby
    .quad   0

    .section .text

    .p2align 2
# Linux entry, no arguments. s1 owns the table and s2 walks the
# static pairs. The four Renato entries use one key address. Exit 0.
    .global _start
    .type   _start, @function
_start:
    la      a0, g_direct_hash
    la      a1, g_direct_equal
    call    g_hash_table_new
    mv      s1, a0
    lla     s2, .Lpairs
.Linsert:
    ld      a1, 0(s2)
    beqz    a1, .Lvisit
    ld      a2, 8(s2)
    addi    s2, s2, 16
    mv      a0, s1
    call    g_hash_table_insert
    j       .Linsert
.Lvisit:
    mv      a0, s1
    lla     a1, print_pair
    lla     a2, .Larrow
    call    g_hash_table_foreach
    mv      a0, s1
    call    g_hash_table_destroy
    mv      a0, zero
    call    exit
    .size   _start, .-_start

# GHFunc receives borrowed key, value and separator in a0..a2.
# Print the full key address and its text. Void, LP64D volatile state.
    .type   print_pair, @function
print_pair:
    mv      a4, a1
    mv      a3, a2
    mv      a2, a0
    mv      a1, a0
    lla     a0, .Lformat
    tail    g_print
    .size   print_pair, .-print_pair

    .section .note.GNU-stack,"",@progbits
