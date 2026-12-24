// =============================================================================
// Project:      asm-linux-maintenance
// File:         print.s
// Description:  Route the two-argument print interface to standard output.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .text
    .p2align 2
// x0 readable bytes, x1 length through SSIZE_MAX. Return the full count
// or negative errno after a possible prefix. Clobbers x0–x4, x8 and NZCV.
    .global print
    .type   print, %function
print:
    mov     x2, x1                  // Save count before replacing x1
    mov     x1, x0
    mov     w0, #STDOUT
    b       write_span
    .size   print, .-print

    .section .note.GNU-stack,"",%progbits
