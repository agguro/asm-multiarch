// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show direct pointer keys and replacement in a GLib hash table.
// Source:       https://github.com/steshaw/gtk-examples (archive attribution)
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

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

    .section .data.rel.ro, "aw", %progbits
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
// Linux entry, no arguments. x19 owns the table and x20 walks the
// static pairs. The four Renato entries use one key address. Exit 0.
    .global _start
    .type   _start, %function
_start:
    adrp    x0, :got:g_direct_hash
    ldr     x0, [x0, :got_lo12:g_direct_hash]
    adrp    x1, :got:g_direct_equal
    ldr     x1, [x1, :got_lo12:g_direct_equal]
    bl      g_hash_table_new
    mov     x19, x0
    adr     x20, .Lpairs
.Linsert:
    ldr     x1, [x20]
    cbz     x1, .Lvisit
    ldr     x2, [x20, #8]
    add     x20, x20, #16
    mov     x0, x19
    bl      g_hash_table_insert
    b       .Linsert
.Lvisit:
    mov     x0, x19
    adr     x1, print_pair
    adr     x2, .Larrow
    bl      g_hash_table_foreach
    mov     x0, x19
    bl      g_hash_table_destroy
    mov     w0, wzr
    bl      exit
    .size   _start, .-_start

// GHFunc receives borrowed key, value and separator in x0..x2.
// Print the full key address and its text. Void, AAPCS64 volatile state.
    .type   print_pair, %function
print_pair:
    mov     x4, x1
    mov     x3, x2
    mov     x2, x0
    mov     x1, x0
    adr     x0, .Lformat
    b       g_print
    .size   print_pair, .-print_pair

    .section .note.GNU-stack,"",%progbits
