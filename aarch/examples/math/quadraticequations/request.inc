// =============================================================================
// Project:      asm-linux-maintenance
// File:         request.inc
// Description:  CGI environment lookup, exact-length POST reads and form fields.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    SYS_BRK, 214
    .equ    body_limit, 4096

    .section .bss
    .balign 8
fields:
d:
    .skip   8
root1:
    .skip   8
root2:
    .skip   8

    .section .text

    .p2align 2
// read_form takes envp in x0 and fills three signed fields. Non-POST
// exits silently, malformed input exits 1. Clobber volatile registers.
    .type   read_form, %function
read_form:
    stp     x29, x30, [sp, #-16]!
    mov     x29, sp
    mov     w1, #body_limit
    mov     w2, #1
    bl      cgi_read_post
    cmp     w0, #1
    b.eq    .Lok
    cbnz    w0, .Lbad
    cbz     x2, .Lbad
    mov     x9, x1
    add     x10, x1, x2
    mov     w3, #'&'
    str     w3, [x10]               // Reader provides four extra bytes
    mov     w11, wzr                // Seen-field bit mask
    mov     x12, #10
.Lkey:
    ldrb    w3, [x1], #1
    mov     w4, wzr
    cmp     w3, #'d'
    b.eq    .Lkey_end
    cmp     w3, #'x'
    b.ne    .Lbad
    ldrb    w4, [x1], #1
    sub     w4, w4, #'0'
    cmp     w4, #1
    b.eq    .Lkey_end
    cmp     w4, #2
    b.ne    .Lbad
.Lkey_end:
    ldrb    w3, [x1], #1
    cmp     w3, #'='
    b.ne    .Lbad
    mov     w3, #1
    lsl     w3, w3, w4
    tst     w11, w3
    b.ne    .Lbad
    orr     w11, w11, w3
    ldrb    w3, [x1]
    cmp     w3, #'-'
    cset    w5, eq
    b.ne    .Lpositive
    add     x1, x1, #1
    b       .Ldigits
.Lpositive:
    cmp     w3, #'%'
    b.ne    .Ldigits
    ldrb    w3, [x1, #1]
    cmp     w3, #'2'
    b.ne    .Lbad
    ldrb    w3, [x1, #2]
    orr     w3, w3, #32
    cmp     w3, #'b'
    b.ne    .Lbad
    add     x1, x1, #3
.Ldigits:
    mov     x2, xzr
.Ldigit:
    // Negative accumulation accommodates the full INT64_MIN magnitude.
    ldrb    w3, [x1], #1
    sub     w3, w3, #'0'
    cmp     w3, #9
    b.hi    .Lbad
    smulh   x6, x2, x12
    mul     x2, x2, x12
    cmp     x6, x2, asr #63
    b.ne    .Lbad
    subs    x2, x2, x3
    b.vs    .Lbad
    ldrb    w3, [x1]
    cmp     w3, #'&'
    b.ne    .Ldigit
    cbnz    w5, .Lstore
    negs    x2, x2
    b.vs    .Lbad
.Lstore:
    adr     x3, fields
    str     x2, [x3, x4, lsl #3]
    add     x1, x1, #1
    cmp     x1, x10
    b.lo    .Lkey
    b.eq    .Lbad                   // Reject trailing ampersand
    cmp     w11, #7
    b.ne    .Lbad
    mov     x0, x9
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x9
    b.ne    .Lbad
    ldp     x29, x30, [sp], #16
    ret
    .size   read_form, .-read_form
