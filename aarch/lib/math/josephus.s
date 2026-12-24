// =============================================================================
// Project:      asm-linux-maintenance
// File:         josephus.s
// Description:  Rotate the leading one within the significant bits of a word.
// Source:       Numberphile, https://www.youtube.com/watch?v=uCsD3ZGzMgE
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2

// rotateLeft takes unsigned circle size x0. Remove every second position.
// Return one-based survivor in x0, zero for an empty circle. Calls
// nlz_bisect, clobbering volatile registers and NZCV. No error return.
    .global rotateLeft
    .type   rotateLeft, %function
rotateLeft:
    .cfi_startproc
    cbz     x0, .Ldone
    stp     x0, x30, [sp, #-16]!
    .cfi_def_cfa_offset 16
    .cfi_offset x30, -8
    bl      nlz_bisect
    ldp     x1, x30, [sp], #16
    .cfi_restore x30
    .cfi_def_cfa_offset 0
    lsl     x1, x1, x0              // Normalize the first one to bit 63
    adds    x1, x1, x1              // Move it into carry
    add     x0, x0, #1              // ADD and ROR both preserve carry
    ror     x1, x1, x0              // Counts wrap modulo 64
    adc     x0, x1, x1              // Shift in the saved one at bit zero
.Ldone:
    ret
    .cfi_endproc
    .size   rotateLeft, .-rotateLeft

    .section .note.GNU-stack,"",%progbits
