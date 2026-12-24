// =============================================================================
// Project:      asm-linux-maintenance
// File:         strlen_neon.s
// Author:       Agner Fog (original strlenSSE2.asm)
// Date:         2008-07-06 (original)
// Description:  AArch64 adaptation of the aligned 16-byte Linux alternative.
// Architecture: AArch64 | Linux AAPCS64 little endian | ASIMD
// Copyright (c) 2008 GNU General Public License www.gnu.org/copyleft/gpl.html
// =============================================================================

    .section .text
    .p2align 2

// strlen_neon takes readable NUL-terminated ordinary memory at x0.
// Return byte length excluding NUL in x0. Clobber x1-x3, v0 and NZCV.
// Both aligned blocks containing the start and end must be readable.
    .global strlen_neon
    .type   strlen_neon, %function
strlen_neon:
    and     x1, x0, #-16
    and     x2, x0, #15
    lsl     x2, x2, #2              // Four mask bits per byte
.Lblock:
    ldr     q0, [x1]
    cmeq    v0.16b, v0.16b, #0
    shrn    v0.8b, v0.8h, #4        // Pack two adjacent match nibbles
    fmov    x3, d0
    lsr     x3, x3, x2              // Ignore matches before the start
    lsl     x3, x3, x2
    cbnz    x3, .Lhit
    mov     x2, xzr
    add     x1, x1, #16
    b       .Lblock

.Lhit:
    rbit    x3, x3
    clz     x3, x3
    add     x1, x1, x3, lsr #2
    sub     x0, x1, x0
    ret
    .size   strlen_neon, .-strlen_neon

    .section .note.GNU-stack,"",%progbits
