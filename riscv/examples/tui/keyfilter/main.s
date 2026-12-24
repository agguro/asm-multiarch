# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Author:       Agguro (archive)
# Date:         2011 (archive)
# Description:  Show input bytes as uppercase hexadecimal. Preserve the archive
#               ESC filter from the FreeBSD Developers’ Handbook, section 11.7,
#               and the subtree rolling QUIT filter with branchless conversion.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    KEY_FILTER, 1
    .equ    ESCAPE, 27
    .equ    QUIT_WORD, 0x51554954
    .equ    LETTER_GAP, 'A' - '9' - 1

    .section .rodata
prompt:
    .if ARCHIVE
    .ascii  "filter - by Agguro 2011 source:  FreeBSD Developers’ Handbook.\n"
    .ascii  "The program shows the ASCII codes of the pressed keys. ESC terminates the "
    .ascii  "program with key code or CTRL-C without.\n"
    .else
    .ascii  "KeyFilter 2026 - Pure Assembly Edition\n"
    .ascii  "Type 'QUIT' to exit.\n"
    .endif
    .ascii  "start typing >> "
prompt_end:

    .section .data
.Lhex:
    .ascii  "00 "

    .section .bss
    .balign 4
.Lrolling:
    .skip   4

# consume_keys takes a1 bytes and positive a0 count. Keep the span
# in s2 and s3 across write_span. Preserve s1 for terminal cleanup.
# Clobbers a0–a4, a7, t0–t3, t6, s2–s4, ra. Branch back for another read.
    .macro  consume_keys
    mv      s2, a1
    add     s3, a1, a0
.Lbyte:
    lbu     s4, 0(s2)
    addi    s2, s2, 1
    lla     a1, .Lhex
    .if     ARCHIVE
# Put the high nibble in the upper byte and bias both digits at once.
    andi    t0, s4, 15
    andi    t1, s4, 0xf0
    slli    t1, t1, 4
    or      t0, t0, t1
    li      t1, 0x3030
    or      t0, t0, t1
    andi    t1, t0, 255
    li      t6, '9'
    bleu    t1, t6, .Lhigh
    addi    t0, t0, LETTER_GAP
.Lhigh:
    srli    t1, t0, 8
    li      t6, '9'
    bleu    t1, t6, .Lpack
    addi    t0, t0, (LETTER_GAP << 8)
.Lpack:
    srli    t1, t0, 8
    sb      t1, 0(a1)
    sb      t0, 1(a1)
    xori    t1, s4, ESCAPE
    snez    t1, t1
    addi    a2, t1, 2               # No space after ESC
    .else
# A word shift drops the oldest byte even when QUIT spans reads.
    lla     t0, .Lrolling
    lw      t1, 0(t0)
    slliw   t1, t1, 8
    or      t1, s4, t1
    sw      t1, 0(t0)
    li      t2, QUIT_WORD
    beq     t1, t2, .Lsuccess       # Suppress only the final T

    srli    t0, s4, 4
    andi    t1, s4, 15
    li      t2, LETTER_GAP
    .irp    digit, t0, t1
    sltiu   t3, \digit, 10
    addi    t3, t3, -1
    and     t3, t3, t2
    add     \digit, \digit, t3
    .endr
    addi    t0, t0, '0'
    addi    t1, t1, '0'
    sb      t0, 0(a1)
    sb      t1, 1(a1)
    li      a2, 3
    .endif
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lrestore_error
    .if     ARCHIVE
    li      t6, ESCAPE
    beq     s4, t6, .Lsuccess
    .endif
    bltu    s2, s3, .Lbyte
    j       .Lread
    .endm

    .include "macros/key_wait.inc"
