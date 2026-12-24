// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Convert a bounded CGI form into ordered JSON string pairs.
// Memory Layout:
//   Allow six bytes per input byte for the longest JSON escape, plus
//   the header, two outer string quotes and the closing object brace.
// Architecture: AArch64 | Armv8-A Linux AAPCS64 little endian
// =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .equ    MAX_BODY, 1048576
    .equ    QUOTE, 34
    .equ    BACKSLASH, 92

    .section .rodata
header:
    .ascii  "Content-type: text/html\n\n{"
    .equ    HEADER_LEN, .-header
hex:
    .ascii  "0123456789ABCDEF"

    .section .bss
response:
    .skip   6*MAX_BODY+HEADER_LEN+3

    .section .text
    .p2align 2

// Process entry. Require POST, silently skip other methods and return 1
// for invalid input or output errors. x19 owns the break, x20 bounds the
// input. x4 advances through response. Emit nothing until parsing succeeds.
    .global _start
    .type   _start, %function
_start:
    ldr     x0, [sp]
    add     x1, sp, #16
    add     x0, x1, x0, lsl #3
    mov     w1, #MAX_BODY
    mov     w2, #1
    bl      cgi_read_post
    cmp     w0, #1
    b.eq    .Lok
    cbnz    w0, .Lbad
    mov     x19, x1
    add     x20, x1, x2
    adr     x4, response
    adr     x5, header
    mov     w6, #HEADER_LEN
.Lheader:
    ldrb    w7, [x5], #1
    strb    w7, [x4], #1
    subs    w6, w6, #1
    b.ne    .Lheader
    cbz     x2, .Lclose
    adr     x5, hex
    mov     w6, #QUOTE
    strb    w6, [x4], #1
    mov     w7, wzr                 // Zero in a name, one in a value
.Lnext:
    ldrb    w8, [x1], #1
    cmp     w8, #'&'
    b.eq    .Lseparator
    cmp     w8, #'='
    b.ne    .Lspace
    cbnz    w7, .Lemit              // Additional equals signs are literal
    mov     w7, #1
    mov     w8, #':'
    b       .Ldelimiter
.Lseparator:
    cbz     w7, .Linvalid
    mov     w7, wzr
    mov     w8, #','
.Ldelimiter:
    strb    w6, [x4], #1
    strb    w8, [x4], #1
    strb    w6, [x4], #1
    b       .Lmore
.Lspace:
    cmp     w8, #'+'
    mov     w9, #' '
    csel    w8, w9, w8, eq
    cmp     w8, #QUOTE
    b.eq    .Lquote
    cmp     w8, #BACKSLASH
    b.eq    .Lquote
    sub     w9, w8, #32
    cmp     w9, #94
    b.hi    .Lunicode
    cmp     w8, #'<'
    b.eq    .Lunicode
    cmp     w8, #'>'
    b.ne    .Lemit
.Lunicode:
    mov     w9, #0x755c             // Backslash, u and two zero digits
    movk    w9, #0x3030, lsl #16
    str     w9, [x4], #4
    lsr     w9, w8, #4
    ldrb    w9, [x5, x9]
    strb    w9, [x4], #1
    and     w8, w8, #15
    ldrb    w8, [x5, x8]
    b       .Lemit
.Lquote:
    mov     w9, #BACKSLASH
    strb    w9, [x4], #1
.Lemit:
    strb    w8, [x4], #1
.Lmore:
    cmp     x1, x20
    b.lo    .Lnext
    cbz     w7, .Linvalid
    strb    w6, [x4], #1
.Lclose:
    mov     w8, #'}'
    strb    w8, [x4], #1
    mov     x0, #STDOUT
    adr     x1, response
    sub     x2, x4, x1
    bl      write_span
    lsr     x21, x0, #63
    b       .Lrelease
.Linvalid:
    mov     w21, #1
.Lrelease:
    mov     x0, x19
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x19
    b.ne    .Lbad
    mov     w0, w21
    b       .Lexit
.Lok:
    mov     w0, wzr
    b       .Lexit
.Lbad:
    mov     w0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

    .section .note.GNU-stack,"",%progbits
