// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Convert a synthetic CGI form to a local VAT fixture request.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
prefix:
    .ascii  "countrycode=XX&number="
    .equ    prefix_len, .-prefix
reply:
    .ascii  "Content-Type: application/json\r\n\r\n"
    .equ    reply_len, .-reply

// Read exactly the form layout posted by the example. Only the reserved
// fixture country XX is accepted. Copy ten checked digits into the path.
    .macro  prepare
    add     x0, sp, #32             // Two arguments and their sentinel
    mov     w1, #(prefix_len+10)
    mov     w2, #1
    bl      cgi_read_post
    cbnz    w0, .Lfailure
    cmp     x2, #(prefix_len+10)
    b.ne    .Lfailure
    mov     x19, x1
    adr     x3, prefix
    mov     x4, #prefix_len
.Lprefix:
    ldrb    w5, [x1], #1
    ldrb    w6, [x3], #1
    cmp     w5, w6
    b.ne    .Lfailure
    subs    x4, x4, #1
    b.ne    .Lprefix
    adr     x3, number
    mov     x4, #10
.Ldigit:
    ldrb    w5, [x1], #1
    sub     w6, w5, #'0'
    cmp     w6, #9
    b.hi    .Lfailure
    strb    w5, [x3], #1
    subs    x4, x4, #1
    b.ne    .Ldigit
    mov     x0, x19                 // Release POST storage before GET
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x19
    b.ne    .Lfailure
    .endm

// Search x21 received bytes for CRLF CRLF without reading beyond
// the response. AArch64 normal memory supports unaligned word loads.
    .macro  emit
    mov     x22, x20
    mov     w9, #0x0a0d
    movk    w9, #0x0a0d, lsl #16
.Lscan:
    cmp     x21, #4
    b.lo    .Lfailure
    ldr     w10, [x22]
    cmp     w10, w9
    b.eq    .Lbody
    add     x22, x22, #1
    sub     x21, x21, #1
    b       .Lscan
.Lbody:
    mov     w0, #STDOUT
    adr     x1, reply
    mov     x2, #reply_len
    bl      write_span
    tbnz    x0, #63, .Lfailure
    mov     w0, #STDOUT
    add     x1, x22, #4
    sub     x2, x21, #4
    bl      write_span
    tbnz    x0, #63, .Lfailure
    .endm
    .include "../vat_get.inc"
