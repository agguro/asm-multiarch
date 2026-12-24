# =============================================================================
# Project:      asm-linux-maintenance
# File:         print_uint8array.s
# Description:  Format unsigned bytes with optional wrapping and minimum width two.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .equ    EOVERFLOW, 75
    .section .text
    .p2align 2
# a0 descriptor, a1 bytes, a2 length, a3 items per line (zero disables LF).
# Return zero or negative errno after a possible prefix. Clobber volatile
# state. The final 16 stack bytes hold digits, a space and optional LF.
    .global print_uint8array
    .type   print_uint8array, @function
print_uint8array:
    .cfi_startproc
    addi    sp, sp, -80
    sd      ra, 8(sp)
    .cfi_adjust_cfa_offset 80
    .cfi_offset ra, -72
    sd      s1, 16(sp)
    sd      s2, 24(sp)
    .cfi_offset s1, -64
    .cfi_offset s2, -56
    sd      s3, 32(sp)
    sd      s4, 40(sp)
    .cfi_offset s3, -48
    .cfi_offset s4, -40
    sd      s5, 48(sp)
    .cfi_offset s5, -32
    mv      s1, a0
    mv      s2, a1
    mv      s3, a2
    mv      s4, a3
    li      s5, 0
    beqz    s3, .Ldone
.Litem:
    lbu     a0, 0(s2)
    addi    s2, s2, 1
    addi    a1, sp, 64
    li      a2, 14
    call    u64toa
    bnez    a0, .Loverflow
    li      t0, ' '
    sb      t0, 78(sp)
    li      t6, 1
    bne     a2, t6, .Lspace
    addi    a1, a1, -1
    sb      t0, 0(a1)             # Only a single digit needs padding
    addi    a2, a2, 1
.Lspace:
    addi    a2, a2, 1
    addi    s3, s3, -1
    beqz    s4, .Lemit
    addi    s5, s5, 1
    beq     s5, s4, .Lnewline
    bnez    s3, .Lemit
.Lnewline:
    li      t0, 10                  # Full row or last partial row
    sb      t0, 79(sp)
    addi    a2, a2, 1
    li      s5, 0
.Lemit:
    mv      a0, s1
    call    write_span
    bltz    a0, .Lreturn
    bnez    s3, .Litem
.Ldone:
    li      a0, 0
    j       .Lreturn
.Loverflow:
    li      a0, -EOVERFLOW
.Lreturn:
    ld      s5, 48(sp)
    .cfi_restore s5
    ld      s3, 32(sp)
    ld      s4, 40(sp)
    .cfi_restore s3
    .cfi_restore s4
    ld      s1, 16(sp)
    ld      s2, 24(sp)
    .cfi_restore s1
    .cfi_restore s2
    ld      ra, 8(sp)
    addi    sp, sp, 80
    .cfi_restore ra
    .cfi_adjust_cfa_offset -80
    ret
    .cfi_endproc
    .size   print_uint8array, .-print_uint8array

    .section .note.GNU-stack,"",@progbits
