// =============================================================================
// Project:      asm-linux-maintenance
// File:         checkparity.s
// Description:  Verify parity at either end of a payload without an x86 PF.
// Source:       checkparitybit.asm updated 17/04/2021 and basics/checkparity.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Compute population modulo two in the low bit of a zero-extended byte.
    .macro  byte_fold reg
    eor     \reg, \reg, \reg, lsr #4
    eor     \reg, \reg, \reg, lsr #2
    eor     \reg, \reg, \reg, lsr #1
    and     \reg, \reg, #1
    .endm

// checkparitybit / checkparity take the low byte of w0 with parity at
// bit zero and w1 = 0 even or 1 odd. Return w0 = 1 for a match, 0 otherwise.
// Clobber w2, w3 and NZCV. Two flipped bits can still give a match.
    .global checkparitybit, checkparity
    .type   checkparitybit, %function
    .type   checkparity, %function
checkparitybit:
checkparity:
    and     w0, w0, #255
    lsr     w2, w0, #1
    mov     w3, w2
    byte_fold w3
    eor     w3, w3, w1
    orr     w3, w3, w2, lsl #1      // Reconstruct the transmitted byte
    cmp     w3, w0
    cset    w0, eq
    ret
    .size   checkparitybit, .-checkparitybit
    .size   checkparity, .-checkparity

// checkparity63 takes x0 with parity in bit 63 and w1 = 0 even or 1 odd.
// Return match in w0 as above and predicted bit in w1 for assembly callers.
// Clobber x2, x3, x4 and NZCV. Every odd byte toggles the prediction.
    .global checkparity63
    .type   checkparity63, %function
checkparity63:
    lsr     x2, x0, #63
    and     x0, x0, #0x7fffffffffffffff
    mov     w3, #8
.Lbyte:
    and     w4, w0, #255
    byte_fold w4
    eor     w1, w1, w4
    lsr     x0, x0, #8
    subs    w3, w3, #1
    b.ne    .Lbyte
    cmp     w1, w2
    cset    w0, eq
    ret
    .size   checkparity63, .-checkparity63

    .section .note.GNU-stack,"",%progbits
