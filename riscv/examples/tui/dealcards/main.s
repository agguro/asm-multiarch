# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Deal one deck by duplicate rejection or compare three shuffles
#               of a fresh ordered deck. Timestamp samples are for illustration.
# Memory Layout:
#   Each card occupies one byte. Zero marks an unused slot in the archive deck.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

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

# Reset the deck before each optional shuffle and print four rows.
# Calls may clobber volatile state. Any output error terminates the demo.
    .macro  show_deck heading, shuffle=
    lla     a1, \heading
    li      a0, STDOUT
    call    print_stringz
    bltz    a0, .Lfailure
    call    .Lreset
    .ifnb   \shuffle
    li      a1, CARDS
    call    \shuffle
    .endif
    li      a0, STDOUT
    lla     a1, .Ldeck
    li      a2, CARDS
    li      a3, ROW
    call    print_uint8array
    bnez    a0, .Lfailure
    .endm
    .endif

    .section .text
    .p2align 2
# Linux entry, no input. Live mode samples the time counter.
# Exit 1 for failed writes or an incomplete deck after MAX_DRAWS.
    .global _start
    .type   _start, @function
_start:
    .if     ARCHIVE
    lla     s1, .Ldeck
    li      s2, 0
    li      t0, 0
    li      t1, CARDS
.Ldraw:
    li      t6, MAX_DRAWS
    bgeu    t0, t6, .Lfailure
    .ifdef  TEST_TICK
    srli    t2, t0, 1               # Repeat candidates to exercise rejection
    slli    t2, t2, 3
    .else
    rdtime  t2
    .endif
    addi    t0, t0, 1
    srli    t2, t2, 3
    andi    t2, t2, 255
    remu    t2, t2, t1
    bnez    t2, .Lcandidate
    mv      t2, t1                  # Remainder zero represents card 52
.Lcandidate:
    mv      t3, s1
.Lscan:
    lbu     t4, 0(t3)
    addi    t3, t3, 1
    beqz    t4, .Linsert
    beq     t4, t2, .Ldraw
    j       .Lscan
.Linsert:
    sb      t2, -1(t3)
    addi    s2, s2, 1
    li      t6, CARDS
    bltu    s2, t6, .Ldraw

    li      s2, 0
.Lcard:
    add     t0, s1, s2
    lbu     t0, 0(t0)
    li      t1, 10
    divu    t2, t0, t1
    remu    t3, t0, t1
    addi    t2, t2, '0'
    addi    t3, t3, '0'
    lla     a1, .Ldigits
    sb      t2, 0(a1)
    sb      t3, 1(a1)
    li      a2, 3
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lfailure
    addi    s2, s2, 1
    li      t6, CARDS
    bltu    s2, t6, .Lcard
    lla     a1, .Lnewline
    li      a2, 1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lfailure
    .else
    show_deck .Loriginal
    show_deck .Lfisher, fisher_yates_shuffle
    show_deck .Lsattolo, sattolo_shuffle
    show_deck .Lmerge, merge_shuffle
    .endif
    li      a0, 0
    j       .Lexit
.Lfailure:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

    .if     !ARCHIVE
# Refill the ordered deck in reverse address order. Return base a0.
# Clobbers a1, a2.
    .type   .Lreset, @function
.Lreset:
    lla     a0, .Ldeck
    addi    a1, a0, CARDS
    li      a2, CARDS
.Lfill:
    addi    a1, a1, -1
    sb      a2, 0(a1)
    addi    a2, a2, -1
    bne     a2, zero, .Lfill
    ret
    .size   .Lreset, .-.Lreset
    .endif

    .section .note.GNU-stack,"",@progbits
