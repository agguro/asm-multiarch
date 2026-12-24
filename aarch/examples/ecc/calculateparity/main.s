// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Render the sample word through carry and report its parity.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .section .data
line:
    .zero   64
    .ascii  " has parity "
result:
    .ascii  "even.\n"
    .equ    LINE_LEN, .-line
    .section .rodata
odd_text:
    .ascii  "odd.\n"

    .section .text
    .p2align 2
// Linux entry, no arguments. A single buffered write reports the result.
// Exit zero when all bytes reached stdout, one on failure.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, =0x0123456789abcdef
    .ifdef  odd
    eor     x0, x0, #0x8000000000000000
    .endif
    mov     x1, x0
    adr     x2, line
    mov     w3, #64
    mov     w4, #'0'
.Ldigit:
    adds    x1, x1, x1              // Bit 63 becomes carry
    adc     w5, w4, wzr
    strb    w5, [x2], #1
    subs    w3, w3, #1
    b.ne    .Ldigit
    bl      parity
    mov     x2, #LINE_LEN
    cbz     x0, .Lwrite
    adr     x3, odd_text
    adr     x4, result
    ldr     w5, [x3]
    str     w5, [x4]
    ldrb    w5, [x3, #4]
    strb    w5, [x4, #4]
    sub     x2, x2, #1
.Lwrite:
    mov     x0, #STDOUT
    adr     x1, line
    bl      write_span
    lsr     x0, x0, #63
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start
    .ltorg

    .section .note.GNU-stack,"",%progbits
