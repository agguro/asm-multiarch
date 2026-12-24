// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Read four unsigned 16-bit window dimensions from stdout.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_IOCTL, 29
    .equ    TIOCGWINSZ, 0x5413
    .equ    FIELDS, 4
    .equ    CAPACITY, 5

    .section .rodata
labels:
    .asciz  "rows    : "
    .equ    STRIDE, .-labels
    .asciz  "columns : "
    .asciz  "xpixels : "
    .asciz  "ypixels : "

    .section .bss
    .balign 2
dimensions:
    .skip   2 * FIELDS
digits:
    .skip   CAPACITY
newline:
    .skip   1

    .section .text
    .p2align 2
// Linux entry, no arguments. Output four labeled lines and exit 0.
// Exit 1 for failed ioctl, formatting or write.
    .global _start
    .type   _start, %function
_start:
    adr     x19, dimensions
    mov     w0, #STDOUT
    mov     w1, #TIOCGWINSZ
    mov     x2, x19
    mov     x8, #SYS_IOCTL
    svc     #0
    cbnz    x0, .Lbad
    adr     x20, labels
    mov     w21, #FIELDS
    adr     x22, newline
    mov     w9, #10
    strb    w9, [x22]
.Lfield:
    mov     w0, #STDOUT
    mov     x1, x20
    .ifdef  ARCHIVE
    mov     x2, #(STRIDE-1)
    bl      write_span
    .else
    bl      print_stringz
    .endif
    tbnz    x0, #63, .Lbad
    ldrh    w0, [x19], #2
    .ifdef  ARCHIVE
    mov     x1, x22
    mov     w3, #10
.Ldigit:
    udiv    w4, w0, w3
    msub    w5, w4, w3, w0
    add     w5, w5, #'0'
    strb    w5, [x1, #-1]!
    mov     w0, w4
    cbnz    w0, .Ldigit             // 2560 / 10 has a zero low byte
    sub     x2, x22, x1
    .else
    adr     x1, digits
    mov     x2, #CAPACITY
    bl      u64toa
    cbnz    x0, .Lbad
    .endif
    add     x2, x2, #1              // Include the adjacent newline
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
    add     x20, x20, #STRIDE
    subs    w21, w21, #1
    b.ne    .Lfield
    mov     w0, #0
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
