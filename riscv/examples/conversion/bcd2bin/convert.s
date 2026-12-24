# =============================================================================
# Project:      asm-linux-maintenance
# File:         convert.s
# Description:  Reverse double dabble with full rotation after each pass.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text
    .p2align 2

# Bcd2bin receives 16 valid packed decimal digits in a0.
# Return the corresponding unsigned value in a0.
# Invalid digits are unchecked. Uses volatile registers across nlz_bisect.
    .global Bcd2bin
    .type   Bcd2bin, @function
Bcd2bin:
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
    li      a2, 0                   # Binary half of the 128-bit shift
    li      a3, 64
    sub     a3, a3, a0
    srli    a4, a0, 2
    li      a5, 16
    sub     a5, a5, a4
    slli    a4, a4, 2               # Bits skipped on every correction pass
    li      t0, 5
.Lextract:
    slli    t1, a1, 63
    srli    a2, a2, 1
    or      a2, a2, t1
    srli    a1, a1, 1
    mv      a6, a5
.Ldigit:
    andi    a7, a1, 15
    bltu    a7, t0, .Lrotate
    addi    a1, a1, -3              # Shifted 8..12 maps back to 5..9.
.Lrotate:
    slli    t1, a1, 60
    srli    a1, a1, 4
    or      a1, a1, t1
    addi    a6, a6, -1
    bnez    a6, .Ldigit
    neg     t1, a4                  # Complementary shifts modulo XLEN
    sll     t1, a1, t1
    srl     a1, a1, a4
    or      a1, a1, t1
    addi    a3, a3, -1
    li      t1, 2
    bne     a3, t1, .Lextract
    slli    a1, a1, 62              # Last two bits need no correction.
    srli    a2, a2, 2
    or      a2, a2, a1
    srl     a0, a2, a0
.Ldone:
    ret
    .cfi_endproc
    .size   Bcd2bin, .-Bcd2bin
    .global convert_word
    .set    convert_word, Bcd2bin

    .section .note.GNU-stack,"",@progbits
