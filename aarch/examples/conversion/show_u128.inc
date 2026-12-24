// =============================================================================
// Project:      asm-linux-maintenance
// File:         show_u128.inc
// Description:  Show the sample or stream guarded test vectors to format_u128.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .include "linux.inc"
    .section .rodata
    .balign 8
sample:
    .quad   0x0123456789abcdef

    .section .bss
    .balign 16
words:
    .skip   16
guard:
    .skip   1
digits:
    .skip   DIGITS
newline:
    .skip   1

    .section .text
    .p2align 2

// Process entry without arguments. Display the original heading and digits.
// The probe consumes 16-byte little-endian pairs and returns guarded fields.
// Exit 1 for I/O or register mismatch. x19 retains the initial SP.
    .global _start
    .type   _start, %function
_start:
    .ifdef  PROBE
    mov     x19, sp
.Lread:
    mov     x0, #STDIN
    adr     x1, words
    mov     x2, #16
    mov     x8, #SYS_READ
    svc     #0
    cbz     x0, .Lexit
    cmp     x0, #16
    b.ne    .Lfailed
    ldp     x1, x2, [x1]
    adr     x0, digits
    mov     w3, #'!'
    strb    w3, [x0, #-1]
    strb    w3, [x0, #DIGITS]
    mov     x4, #4
    mov     x5, #5
    mov     x6, #6
    mov     x7, #7
    mov     x8, #8
    mov     x9, #9
    mov     x10, #10
    mov     x11, #11
    mov     x12, #12
    cmp     x1, x2
    mrs     x20, nzcv
    bl      format_u128
    mrs     x21, nzcv
    cmp     x20, x21
    b.ne    .Lfailed
    cmp     sp, x19
    b.ne    .Lfailed
    adr     x13, digits
    cmp     x0, x13
    b.ne    .Lfailed
    adr     x13, words
    ldp     x14, x15, [x13]
    cmp     x1, x14
    b.ne    .Lfailed
    cmp     x2, x15
    b.ne    .Lfailed
    cmp     x3, #'!'
    b.ne    .Lfailed
    .irp    reg, 4, 5, 6, 7, 8, 9, 10, 11, 12
    cmp     x\reg, #\reg
    b.ne    .Lfailed
    .endr
    mov     x0, #STDOUT
    adr     x1, guard
    mov     x2, #DIGITS+2
    bl      write_span
    tbnz    x0, #63, .Lfailed
    b       .Lread
    .else
    mov     x0, #STDOUT
    adr     x1, heading
    mov     x2, #heading_size
    bl      write_span
    tbnz    x0, #63, .Lfailed
    adr     x0, digits
    adr     x1, sample
    ldr     x1, [x1]
    mov     x2, x1
    bl      format_u128
    mov     x1, x0
    mov     w3, #10
    strb    w3, [x1, #DIGITS]
    mov     x2, #DIGITS+1
    .if     DIGITS != 128
.Ltrim:
    cmp     x2, #2                  // Always retain one digit and newline
    b.eq    .Lprint
    ldrb    w3, [x1]
    cmp     w3, #'0'
    b.ne    .Lprint
    add     x1, x1, #1
    sub     x2, x2, #1
    b       .Ltrim
    .endif
.Lprint:
    mov     x0, #STDOUT
    bl      write_span
    lsr     x0, x0, #63
    b       .Lexit
    .endif
.Lfailed:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
