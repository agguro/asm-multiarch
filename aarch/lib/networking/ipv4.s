// =============================================================================
// Project:      asm-linux-maintenance
// File:         ipv4.s
// Description:  Bounded dotted decimal scan and three-rotation byte reversal.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .text
    .p2align 2
// Pass a terminated string in x0. Return a zero-extended address,
// first group high, or signed -1. Clobbers x1–x7 and NZCV.
    .global ipv4_parse, IP2Hex
    .type   ipv4_parse, %function
    .type   IP2Hex, %function
ipv4_parse:
IP2Hex:
    mov     x1, #0
.Lscan:
    ldrb    w2, [x0, x1]
    cbz     w2, .Llength
    add     x1, x1, #1
    cmp     x1, #16
    b.lo    .Lscan
    b       .Lerror
.Llength:
    cmp     x1, #7
    b.lo    .Lerror
    add     x1, x0, x1              // Bound delimiter scans by the NUL
    mov     w2, #4
    mov     w3, #0
.Lgroup:
    mov     x4, x0
.Lfind:
    ldrb    w5, [x4]
    cbz     w5, .Lsize
    cmp     w5, #'.'
    b.eq    .Lsize
    add     x4, x4, #1
    b       .Lfind
.Lsize:
    sub     x5, x4, x0
    sub     x5, x5, #1
    cmp     x5, #2
    b.hi    .Lerror
    mov     w6, #0
.Ldigit:
    ldrb    w7, [x0], #1
    sub     w7, w7, #'0'
    cmp     w7, #9
    b.hi    .Lerror
    add     w6, w6, w6, lsl #2
    add     w6, w7, w6, lsl #1
    cmp     x0, x4
    b.lo    .Ldigit
    cmp     w6, #255
    b.hi    .Lerror
    orr     w3, w6, w3, lsl #8
    sub     w2, w2, #1
    cmp     x0, x1
    b.eq    .Llast
    cbz     w2, .Lerror
    add     x0, x0, #1              // Skip the dot without modifying it
    b       .Lgroup
.Llast:
    cbnz    w2, .Lerror
    mov     w0, w3
    ret
.Lerror:
    mov     x0, #-1
    ret
    .size   IP2Hex, .-IP2Hex
    .size   ipv4_parse, .-ipv4_parse

// Reverse w0 in place. Rotate each low half by eight around the
// central halfword swap. x1 is scratch.
    .global ipv4_reverse, htond, ntohd
    .type   ipv4_reverse, %function
    .type   htond, %function
    .type   ntohd, %function
ipv4_reverse:
htond:
ntohd:
    rev16   w1, w0
    bfi     w0, w1, #0, #16
    ror     w0, w0, #16
    rev16   w1, w0
    bfi     w0, w1, #0, #16
    ret
    .size   ipv4_reverse, .-ipv4_reverse
    .size   htond, .-htond
    .size   ntohd, .-ntohd

    .section .note.GNU-stack,"",%progbits
