// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Source:       nasm-archive/examples/math/minmax/minmax.asm
// Description:  Inspect signed halfword extrema after one forward scan.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .data
    .balign 2
numlist:
    .short  56, 45, 36, 67, 76, 22, 89, 12, 29, 83
    .equ    list_bytes, .-numlist
minimum:
    .short  0
maximum:
    .short  0

    .section .text
    .p2align 2
// Linux entry. Inspect w0 and w1 at result, before the silent exit.
    .global _start
    .type   _start, %function
_start:
    adr     x0, numlist
    mov     x1, #list_bytes
    bl      scan
result:
    mov     w0, wzr
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// scan takes signed halfwords at x0 with byte length x1. Return signed
// minimum w0 and maximum w1 and update the static debugger slots.
// Ignore any trailing odd byte. Clobber x0-x5 and flags. Non-reentrant.
    .global scan
    .type   scan, %function
scan:
    lsr     x1, x1, #1
    mov     w2, wzr
    mov     w3, wzr
    cbz     x1, .Ldone
    ldrsh   w2, [x0], #2            // First value seeds both bounds
    mov     w3, w2
.Lnext:
    subs    x1, x1, #1
    b.eq    .Ldone
    ldrsh   w4, [x0], #2
    cmp     w4, w3
    csel    w3, w4, w3, gt          // Signed comparisons after extension
    cmp     w4, w2
    csel    w2, w4, w2, lt
    b       .Lnext
.Ldone:
    adr     x5, minimum
    strh    w2, [x5]
    strh    w3, [x5, #2]
    ldrsh   w0, [x5]
    ldrsh   w1, [x5, #2]
    ret
    .size   scan, .-scan

    .section .note.GNU-stack,"",%progbits
