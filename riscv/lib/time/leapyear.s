# =============================================================================
# Project:      asm-linux-maintenance
# File:         leapyear.s
# Description:  Gregorian leap-year rules for binary and packed decimal years.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .text

# Unsigned year a0 to Boolean a0. Preserve scratch registers.
    .p2align 2
    .global leapyear
    .type   leapyear, @function
leapyear:
    .cfi_startproc
    addi    sp, sp, -16
    sd      a1, 0(sp)
    sd      a2, 8(sp)
    .cfi_adjust_cfa_offset 16
    .cfi_offset a1, -16
    .cfi_offset a2, -8
    andi    a1, a0, 3
    bne     a1, zero, .Lcommon
    li      a1, 100
    divu    a2, a0, a1
    remu    a1, a0, a1
    li      a0, 1
    bnez    a1, .Lrestore
    andi    a2, a2, 3               # Century must also divide by four
    beq     a2, zero, .Lrestore
.Lcommon:
    li      a0, 0
.Lrestore:
    ld      a1, 0(sp)
    ld      a2, 8(sp)
    addi    sp, sp, 16
    .cfi_restore a1
    .cfi_restore a2
    .cfi_adjust_cfa_offset -16
    ret
    .cfi_endproc
    .size   leapyear, .-leapyear

# Unsigned year a0 to Boolean a0. Clobbers a1, a2.
    .p2align 2
    .global is_leapyear
    .type   is_leapyear, @function
is_leapyear:
    .cfi_startproc
    .global is_leapyear_bin
    .type   is_leapyear_bin, @function
is_leapyear_bin:
.Lbinary:
    andi    a1, a0, 3
    bne     a1, zero, .Lno
    li      a1, 100
    divu    a2, a0, a1
    remu    a1, a0, a1
    andi    a2, a2, 3
    seqz    a0, a2
    snez    a1, a1
    or      a0, a0, a1        # Non-centuries already passed mod four
    ret
.Lno:
    li      a0, 0
    ret
    .size   is_leapyear_bin, .-is_leapyear_bin
    .cfi_endproc
    .size   is_leapyear, .-is_leapyear

# Four BCD digits in low 16 bits of a0 to Boolean. Clobbers a1.
    .p2align 2
    .global is_leapyear_packedbcd
    .type   is_leapyear_packedbcd, @function
is_leapyear_packedbcd:
    .cfi_startproc
    srli    a1, a0, 8
    andi    a1, a1, 255
    andi    a0, a0, 255
    bnez    a0, 1f
    mv      a0, a1          # Use century digits only for xx00
1:
    srli    a1, a0, 4
    slli    a1, a1, 1
    add     a0, a0, a1       # 10 mod 4 = 2, packed tens contribute 0
    andi    a1, a0, 3
    seqz    a0, a1
    ret
    .cfi_endproc
    .size   is_leapyear_packedbcd, .-is_leapyear_packedbcd

# Same BCD contract. Clobbers a1–a4. Decode high digit first.
    .p2align 2
    .global is_leapyear_packedbcd_horner
    .type   is_leapyear_packedbcd_horner, @function
is_leapyear_packedbcd_horner:
    .cfi_startproc
    mv      a1, a0
    li      a0, 0
    li      a2, 4
    li      a3, 10
.Ldigit:
    srli    a4, a1, 12
    andi    a4, a4, 15
    mul     a0, a0, a3
    add     a0, a0, a4
    slli    a1, a1, 4
    addi    a2, a2, -1
    bne     a2, zero, .Ldigit
    j       .Lbinary
    .cfi_endproc
    .size   is_leapyear_packedbcd_horner, .-is_leapyear_packedbcd_horner

    .section .note.GNU-stack,"",@progbits
