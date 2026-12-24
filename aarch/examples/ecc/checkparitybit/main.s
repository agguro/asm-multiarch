// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Two positions for a transmitted parity bit.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"

    .section .rodata
    .ifdef  high_bit
prefix:
    .ascii  "The parity bit is "
    .equ    prefix_len, .-prefix
negative:
    .ascii  "not "
    .equ    negative_len, .-negative
    .section .data
answer:
    .ascii  "0.\n"
    .equ    answer_len, .-answer
    .else
first:
    .ascii  "checking 01101110...\n"
    .equ    first_len, .-first
second:
    .ascii  "checking 01101111...\n"
    .equ    second_len, .-second
even_text:
    .ascii  "for parity variant EVEN: result: "
    .equ    even_text_len, .-even_text
odd_text:
    .ascii  "for parity variant ODD: result: "
    .equ    odd_text_len, .-odd_text
right:
    .ascii  "data seems ok.\n"
    .equ    right_len, .-right
wrong:
    .ascii  "data is definitely wrong.\n"
    .equ    wrong_len, .-wrong
    .endif

    .macro  output name
    mov     x0, #STDOUT
    adr     x1, \name
    mov     x2, #\name\()_len
    bl      write_span
    tbnz    x0, #63, .Lerror
    .endm

    .macro  check value, variant, label
    output  \label
    mov     w0, #\value
    mov     w1, #\variant
    bl      checkparitybit
    cbz     w0, 1f
    output  right
    b       2f
1:
    output  wrong
2:
    .endm

    .section .text
    .p2align 2
// Linux entry, no arguments. A mismatch is part of the demonstration.
// Only an output failure gives a nonzero process status.
    .global _start
    .type   _start, %function
_start:
    .ifdef  high_bit
    output  prefix
    mov     x0, #0xe000000000000000
    .ifdef  odd
    mov     w1, #1
    .else
    mov     w1, wzr
    .endif
    bl      checkparity63
    add     w1, w1, #'0'
    adr     x2, answer
    strb    w1, [x2]
    cbnz    w0, .Lanswer
    output  negative
.Lanswer:
    output  answer
    .else
    output  first
    check   0x6e, 0, even_text
    check   0x6e, 1, odd_text
    output  second
    check   0x6f, 0, even_text
    check   0x6f, 1, odd_text
    .endif
    mov     x0, xzr
    b       .Lexit
.Lerror:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
