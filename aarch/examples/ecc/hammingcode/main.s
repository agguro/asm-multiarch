// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Show the original nibble and both Hamming codewords.
// Author:       Agguro, 2012
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    data_nibble, 0b1011
    .include "linux.inc"

    .section .data
line:
    .ascii  "Hammingcode demo by Agguro - 2012\nDatabits       : "
data_bits:
    .zero   4
    .ascii  "\nHamming(7,4)   : "
short_code:
    .zero   7
    .ascii  "\nhamming(8,4)   : "
extended:
    .zero   8
    .byte   10
    .equ    line_len, .-line

    .section .text
    .p2align 2
// Linux entry, no arguments. Retain the encoded byte in w19 while
// formatting both code lengths. Exit 1 on output failure, otherwise 0.
    .global _start
    .type   _start, %function
_start:
    mov     w0, #data_nibble
    bl      hamming84
    mov     w19, w0
    mov     w0, #(data_nibble << 4)
    adr     x1, data_bits
    mov     w2, #4
    bl      write_bits
    mov     w0, w19
    adr     x1, short_code
    mov     w2, #7
    bl      write_bits
    mov     w0, w19
    adr     x1, extended
    mov     w2, #8
    bl      write_bits
    mov     x0, #STDOUT
    adr     x1, line
    mov     x2, #line_len
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Write w2 digits (1..8) from bit seven of w0 downwards at x1.
// Return x1 past the last digit. Clobber w0, w2 through w4 and NZCV.
    .type   write_bits, %function
write_bits:
    lsl     w0, w0, #24
    mov     w3, #'0'
.Ldigit:
    adds    w0, w0, w0
    adc     w4, w3, wzr
    strb    w4, [x1], #1
    subs    w2, w2, #1
    b.ne    .Ldigit
    ret
    .size   write_bits, .-write_bits

    .section .note.GNU-stack,"",%progbits
