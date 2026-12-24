// =============================================================================
// Project:      asm-linux-maintenance
// File:         decimal_line.s
// Description:  Append decimal digits and LF using three packed registers.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================
// GNU General Public License version 3. Original 64-bit version 24 August 2014.
// Based on Beej's Guide to IPC, http://beej.us/guide/bgipc/output/html/multipage/fork.html

// Also used in the GPL v3 pipes example dated 24 August 2014.
    .section .text
    .p2align 2

// decimal_line takes unsigned x0, message x1 and length x2.
// Append decimal digits and LF in 21 free bytes and return new length x2.
// Preserve x1. Clobber x0, x2-x9 and NZCV. Leaf with no stack.
    .global decimal_line
    .type   decimal_line, %function
decimal_line:
    add     x3, x1, x2
    mov     x4, xzr
    mov     x5, xzr
    mov     x6, xzr
    mov     x7, #10
.Ldivide:
    udiv    x8, x0, x7
    msub    x9, x8, x7, x0
    add     x9, x9, #'0'
    mov     x0, x8
    // Each EXTR transfers eight bits between neighbours in one step,
    // matching eight right shifts through carry in the original loop.
    extr    x4, x5, x4, #8
    extr    x5, x6, x5, #8
    extr    x6, x9, x6, #8
    cbnz    x0, .Ldivide
.Ldigit:
    lsr     x9, x6, #56
    cbz     x9, .Lend
    strb    w9, [x3], #1
    extr    x6, x6, x5, #56
    extr    x5, x5, x4, #56
    lsl     x4, x4, #8
    b       .Ldigit
.Lend:
    strb    w7, [x3], #1
    sub     x2, x3, x1
    ret
    .size   decimal_line, .-decimal_line

    .section .note.GNU-stack,"",%progbits
