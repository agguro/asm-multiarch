# =============================================================================
# Project:      asm-linux-maintenance
# File:         convert.s
# Description:  Double dabble with a leading-digit shortcut.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Bin2bcd receives an unsigned 64-bit value in a0.
# Return the low sixteen packed decimal digits in a0.
# Higher digits are discarded. Uses volatile registers across nlz_bisect.
    .global Bin2bcd
    .type   Bin2bcd, @function
Bin2bcd:
    .cfi_startproc
    li      t0, 9
    bleu    a0, t0, .Ldone
    addi    sp, sp, -16
    .cfi_def_cfa_offset 16
    sd      ra, 8(sp)
    .cfi_offset ra, -8
    sd      a0, 0(sp)
    call    nlz_bisect
    ld      a1, 0(sp)
    ld      ra, 8(sp)
    .cfi_restore ra
    addi    sp, sp, 16
    .cfi_def_cfa_offset 0
    li      t0, 9999999999999999
    sltu    a2, t0, a1              # Overflow requires every correction slot.
    li      a3, 61
    sub     a3, a3, a0
    sll     a1, a1, a0
    srli    a0, a1, 61              # Seed with three significant bits.
    slli    a1, a1, 3
    li      t0, 5
    bltu    a0, t0, .Lshift
.Ladjust:
    li      a4, 0
    bnez    a2, .Lall
    srli    a4, a3, 2               # Skip a digit per four pending bits.
.Lall:
    li      a5, 16
    sub     a5, a5, a4
.Ldigit:
    andi    a6, a0, 15
    bltu    a6, t0, .Lrotate
    addi    a0, a0, 3               # Doubling the bias bridges 10 to 16.
.Lrotate:
    slli    t1, a0, 60
    srli    a0, a0, 4
    or      a0, a0, t1
    addi    a5, a5, -1
    bnez    a5, .Ldigit
    slli    a4, a4, 2
    neg     t1, a4
    sll     t1, a0, t1
    srl     a0, a0, a4
    or      a0, a0, t1
.Lshift:
    srli    t1, a1, 63
    slli    a1, a1, 1
    slli    a0, a0, 1
    or      a0, a0, t1
    addi    a3, a3, -1
    bnez    a3, .Ladjust
.Ldone:
    ret
    .cfi_endproc
    .size   Bin2bcd, .-Bin2bcd
    .global convert_word
    .set    convert_word, Bin2bcd

    .section .note.GNU-stack,"",@progbits
