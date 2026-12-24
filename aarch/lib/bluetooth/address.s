// =============================================================================
// Project:      asm-linux-maintenance
// File:         address.s
// Description:  Reverse six octets between displayed and socket byte order.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .section .rodata
digits:
    .ascii  "0123456789ABCDEF"

    .section .text
    .p2align 2

// parse_bdaddr takes disjoint buffers x0 (six writable bytes) and x1
// (terminated XX:XX:XX:XX:XX:XX). Return w0=0 or -1 on invalid syntax.
// Earlier octets may already be written. Clobber x0-x6 and NZCV.
    .global parse_bdaddr
    .type   parse_bdaddr, %function
parse_bdaddr:
    mov     x2, #5
.Lpair:
    mov     w3, wzr
    mov     w4, #2
.Ldigit:
    ldrb    w5, [x1], #1
    sub     w6, w5, #'0'
    cmp     w6, #9
    b.ls    .Lappend
    orr     w5, w5, #0x20           // Fold ASCII A..F to a..f
    sub     w6, w5, #'a'
    cmp     w6, #5
    b.hi    .Lbad
    add     w6, w6, #10
.Lappend:
    orr     w3, w6, w3, lsl #4
    subs    w4, w4, #1
    b.ne    .Ldigit
    strb    w3, [x0, x2]
    ldrb    w5, [x1], #1
    cbz     x2, .Lend
    sub     x2, x2, #1
    cmp     w5, #':'
    b.eq    .Lpair
.Lbad:
    mov     w0, #-1
    ret
.Lend:
    cmp     w5, #0
    csetm   w0, ne
    ret
    .size   parse_bdaddr, .-parse_bdaddr

// format_bdaddr reads six bytes at x1 in socket order and writes 18 bytes
// at disjoint x0 including the terminator. No result or error return.
// Clobbers x0, x2-x5 and NZCV. Arbitrary byte alignment.
    .global format_bdaddr
    .type   format_bdaddr, %function
format_bdaddr:
    adr     x2, digits
    mov     x3, #5
.Loctet:
    ldrb    w4, [x1, x3]
    lsr     w5, w4, #4
    and     w4, w4, #15
    ldrb    w5, [x2, x5]
    ldrb    w4, [x2, x4]
    strb    w5, [x0], #1
    strb    w4, [x0], #1
    cbz     x3, .Lfinish
    mov     w5, #':'
    strb    w5, [x0], #1
    sub     x3, x3, #1
    b       .Loctet
.Lfinish:
    strb    wzr, [x0]
    ret
    .size   format_bdaddr, .-format_bdaddr

    .section .note.GNU-stack,"",%progbits
