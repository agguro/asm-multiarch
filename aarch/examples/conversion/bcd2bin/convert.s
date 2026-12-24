// =============================================================================
// Project:      asm-linux-maintenance
// File:         convert.s
// Description:  Reverse double dabble with leading-bit and digit shortcuts.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// Bcd2bin takes sixteen valid packed digits in x0 and returns their
// unsigned binary value in x0. No validation. Clobbers AAPCS64 volatile
// registers and NZCV. Calls the Hacker's Delight bisection routine.
    .global Bcd2bin
    .type   Bcd2bin, %function
Bcd2bin:
    .cfi_startproc
    cmp     x0, #9
    b.ls    .Ldone
    stp     x0, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset x30, -8
    bl      nlz_bisect
    ldp     x1, x30, [sp], #16
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    mov     x2, xzr                 // Binary half of the 128-bit shift
    mov     w3, #64
    sub     w3, w3, w0
    lsr     w4, w0, #2              // Skip complete leading nibbles
    mov     w5, #16
    sub     w5, w5, w4
    lsl     w4, w4, #2              // Persistent restoration rotation
.Lextract:
    extr    x2, x1, x2, #1          // Packed low bit becomes binary bit 63
    lsr     x1, x1, #1
    mov     w6, w5
.Ldigit:
    and     w7, w1, #15
    cmp     w7, #5
    sub     x8, x1, #3              // Shifted 8..12 maps back to 5..9
    csel    x1, x8, x1, hs
    ror     x1, x1, #4
    subs    w6, w6, #1
    b.ne    .Ldigit
    ror     x1, x1, x4              // Finish the rotation on every pass
    sub     w3, w3, #1
    cmp     w3, #2
    b.ne    .Lextract
    extr    x2, x1, x2, #2          // Last two bits need no correction
    lsr     x0, x2, x0
.Ldone:
    ret
    .cfi_endproc
    .size   Bcd2bin, .-Bcd2bin
    .global convert_word
    .set    convert_word, Bcd2bin

    .section .note.GNU-stack,"",%progbits
