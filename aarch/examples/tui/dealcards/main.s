// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Deal one deck by duplicate rejection or compare three shuffles
//               of a fresh ordered deck. Timestamp samples are for illustration.
// Memory Layout:
//   Each card occupies one byte. Zero marks an unused slot in the archive deck.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    CARDS, 52
    .equ    ROW, 13
    .include "linux.inc"

    .section .bss
    .balign 16
.Ldeck:
    .skip   CARDS

    .if ARCHIVE
    .equ    MAX_DRAWS, 1048576
    .section .data
.Ldigits:
    .ascii  "00 "
.Lnewline:
    .byte   10
    .else
    .section .rodata
.Loriginal:
    .asciz  "Original Deck:\n"
.Lfisher:
    .asciz  "\nFisher-Yates Shuffle:\n"
.Lsattolo:
    .asciz  "\nSattolo Cycle (Every card moves):\n"
.Lmerge:
    .asciz  "\nMerge Shuffle (Recursive):\n"

// Reset the deck before each optional shuffle and print four rows.
// Calls may clobber volatile state. Any output error terminates the demo.
    .macro  show_deck heading, shuffle=
    adr     x1, \heading
    mov     w0, #STDOUT
    bl      print_stringz
    tbnz    x0, #63, .Lfailure
    bl      .Lreset
    .ifnb   \shuffle
    mov     x1, #CARDS
    bl      \shuffle
    .endif
    mov     w0, #STDOUT
    adr     x1, .Ldeck
    mov     x2, #CARDS
    mov     x3, #ROW
    bl      print_uint8array
    cbnz    x0, .Lfailure
    .endm
    .endif

    .section .text
    .p2align 2
// Linux entry, no input. Live mode samples the virtual counter.
// Exit 1 for failed writes or an incomplete deck after MAX_DRAWS.
    .global _start
    .type   _start, %function
_start:
    .if     ARCHIVE
    adr     x19, .Ldeck
    mov     x20, #0
    mov     w9, #0
    mov     w10, #CARDS
.Ldraw:
    cmp     w9, #MAX_DRAWS
    b.hs    .Lfailure
    .ifdef  TEST_TICK
    lsr     w11, w9, #1             // Repeat candidates to exercise rejection
    lsl     w11, w11, #3
    .else
    mrs     x11, cntvct_el0
    .endif
    add     w9, w9, #1
    ubfx    w11, w11, #3, #8
    udiv    w12, w11, w10
    msub    w11, w12, w10, w11
    cmp     w11, #0
    csel    w11, w10, w11, eq       // Remainder zero represents card 52
    mov     x12, x19
.Lscan:
    ldrb    w13, [x12], #1
    cbz     w13, .Linsert
    cmp     w13, w11
    b.eq    .Ldraw
    b       .Lscan
.Linsert:
    strb    w11, [x12, #-1]
    add     x20, x20, #1
    cmp     x20, #CARDS
    b.lo    .Ldraw

    mov     x20, #0
.Lcard:
    ldrb    w9, [x19, x20]
    mov     w10, #10
    udiv    w11, w9, w10
    msub    w12, w11, w10, w9
    add     w11, w11, #'0'
    add     w12, w12, #'0'
    adr     x1, .Ldigits
    strb    w11, [x1]
    strb    w12, [x1, #1]
    mov     x2, #3
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lfailure
    add     x20, x20, #1
    cmp     x20, #CARDS
    b.lo    .Lcard
    adr     x1, .Lnewline
    mov     x2, #1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lfailure
    .else
    show_deck .Loriginal
    show_deck .Lfisher, fisher_yates_shuffle
    show_deck .Lsattolo, sattolo_shuffle
    show_deck .Lmerge, merge_shuffle
    .endif
    mov     w0, #0
    b       .Lexit
.Lfailure:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .if     !ARCHIVE
// Refill the ordered deck in reverse address order. Return base x0.
// Clobbers x1, x2 and NZCV.
    .type   .Lreset, %function
.Lreset:
    adr     x0, .Ldeck
    add     x1, x0, #CARDS
    mov     w2, #CARDS
.Lfill:
    strb    w2, [x1, #-1]!
    subs    w2, w2, #1
    b.ne    .Lfill
    ret
    .size   .Lreset, .-.Lreset
    .endif

    .section .note.GNU-stack,"",%progbits
