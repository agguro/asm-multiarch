// =============================================================================
// Project:      asm-linux-maintenance
// File:         leapyear.s
// Description:  Gregorian leap-year rules for binary and packed decimal years.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text

// Unsigned year x0 to Boolean x0. Preserve scratch registers. Changes NZCV.
    .p2align 2
    .global leapyear
    .type   leapyear, %function
leapyear:
    .cfi_startproc
    stp     x1, x2, [sp, #-16]!
    .cfi_adjust_cfa_offset 16
    .cfi_offset 1, -16
    .cfi_offset 2, -8
    tst     x0, #3
    b.ne    .Lcommon
    mov     x1, #100
    udiv    x2, x0, x1
    msub    x1, x2, x1, x0
    mov     w0, #1
    cbnz    x1, .Lrestore
    tst     x2, #3                  // Century must also divide by four
    b.eq    .Lrestore
.Lcommon:
    mov     w0, #0
.Lrestore:
    ldp     x1, x2, [sp], #16
    .cfi_restore 1
    .cfi_restore 2
    .cfi_adjust_cfa_offset -16
    ret
    .cfi_endproc
    .size   leapyear, .-leapyear

// Unsigned year x0 to Boolean x0. Clobbers x1, x2 and NZCV.
    .p2align 2
    .global is_leapyear
    .type   is_leapyear, %function
is_leapyear:
    .cfi_startproc
    .global is_leapyear_bin
    .type   is_leapyear_bin, %function
is_leapyear_bin:
.Lbinary:
    tst     x0, #3
    b.ne    .Lno
    mov     x1, #100
    udiv    x2, x0, x1
    msub    x1, x2, x1, x0
    tst     x2, #3
    cset    w0, eq
    cmp     x1, #0
    csinc   w0, w0, wzr, eq         // Non-centuries already passed mod four
    ret
.Lno:
    mov     w0, #0
    ret
    .size   is_leapyear_bin, .-is_leapyear_bin
    .cfi_endproc
    .size   is_leapyear, .-is_leapyear

// Four BCD digits in low 16 bits of x0 to Boolean. Clobbers x1 and NZCV.
    .p2align 2
    .global is_leapyear_packedbcd
    .type   is_leapyear_packedbcd, %function
is_leapyear_packedbcd:
    .cfi_startproc
    ubfx    w1, w0, #8, #8
    ands    w0, w0, #255
    csel    w0, w1, w0, eq          // Use century digits only for xx00
    lsr     w1, w0, #4
    add     w0, w0, w1, lsl #1      // 10 mod 4 = 2, packed tens contribute 0
    tst     w0, #3
    cset    w0, eq
    ret
    .cfi_endproc
    .size   is_leapyear_packedbcd, .-is_leapyear_packedbcd

// Same BCD contract. Clobbers x1–x4 and NZCV. Decode high digit first.
    .p2align 2
    .global is_leapyear_packedbcd_horner
    .type   is_leapyear_packedbcd_horner, %function
is_leapyear_packedbcd_horner:
    .cfi_startproc
    mov     w1, w0
    mov     w0, #0
    mov     w2, #4
    mov     w3, #10
.Ldigit:
    ubfx    w4, w1, #12, #4
    madd    w0, w0, w3, w4
    lsl     w1, w1, #4
    subs    w2, w2, #1
    b.ne    .Ldigit
    b       .Lbinary
    .cfi_endproc
    .size   is_leapyear_packedbcd_horner, .-is_leapyear_packedbcd_horner

    .section .note.GNU-stack,"",%progbits
