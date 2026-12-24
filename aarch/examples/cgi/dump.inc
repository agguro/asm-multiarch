// =============================================================================
// Project:      asm-linux-maintenance
// File:         dump.inc
// Description:  Render character references and hex in two passes over a body.
// Memory Layout:
//   Each byte needs six character-panel bytes and three hex-panel bytes.
//   Each full row adds a six-byte break in each panel.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "linux.inc"
    .equ    SYS_BRK, 214
    .section .rodata
top:
    .ascii  "Content-type: text/html\n\n<!DOCTYPE html><html><head>"
    .ascii  "<title>Show RAW POST DATA</title></head><body>"
    .ascii  "<pre><div id=\"chars\" style=\"float:left;margin-right:100px;\">"
    .equ    top_len, .-top
middle:
    .ascii  "</div><div id=\"hex\" style=\"float:left; border-left: 1px solid #ccc;padding-left: 10px;\">"
    .equ    middle_len, .-middle
bottom:
    .ascii  "</div></pre></body></html>"
    .equ    bottom_len, .-bottom
    .section .bss
response:
    .skip   top_len+middle_len+bottom_len+9*MAX_BODY+12*(MAX_BODY/COLUMNS)

    .macro  append label
    adr     x1, \label
    mov     x2, #\label\()_len
.Lcopy\@:
    ldrb    w3, [x1], #1
    strb    w3, [x0], #1
    subs    x2, x2, #1
    b.ne    .Lcopy\@
    .endm

    .section .text
    .p2align 2

// Process entry. Skip argv and its terminator before locating envp.
// x19 holds the original break, x20 the input length. Other methods
// exit silently. Malformed requests and write failures exit 1.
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
    cmp     w0, #2
    b.eq    .Llimited
    cbnz    w0, .Lbad
    mov     x19, x1
    mov     x20, x2
    adr     x0, response
    append  top
    mov     w4, #0
    bl      .Lconvert
    append  middle
    mov     w4, #1
    bl      .Lconvert
    append  bottom
    adr     x1, response
    sub     x2, x0, x1
    mov     x0, x19
    mov     x8, #SYS_BRK
    svc     #0
    cmp     x0, x19
    b.ne    .Lbad
    b       .Lwrite
.Llimited:
    adr     x1, limited
    mov     x2, #LIMITED_LEN
.Lwrite:
    mov     x0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbad
.Lok:
    mov     x0, #0
    b       .Lexit
.Lbad:
    mov     x0, #1
.Lexit:
    mov     x8, #SYS_EXIT
    svc     #0
    .size   _start, .-_start

// Private panel conversion. x0 advances through response, x19 and x20
// give input and length. w4 selects characters (0) or hex (1).
// Clobbers x1-x3, x5-x10 and NZCV. No allocation or failure path.
    .type   .Lconvert, %function
.Lconvert:
    mov     x1, x19
    mov     x2, x20
    cbz     x2, .Ldone
    mov     w3, #COLUMNS
.Lbyte:
    ldrb    w5, [x1], #1
    cbnz    w4, .Lhex
    sub     w6, w5, #32
    cmp     w6, #94                 // Printable ASCII spans 32 through 126
    mov     w7, #'.'
    csel    w5, w5, w7, ls
    mov     w6, #0x2326             // "&#" in little endian
    strh    w6, [x0], #2
    mov     w6, #'x'
    strb    w6, [x0], #1
    b       .Ldigits
.Lhex:
    mov     w6, #' '
    strb    w6, [x0], #1
.Ldigits:
    .ifdef  SEPARATE_NIBBLES
    and     w6, w5, #15
    lsr     w7, w5, #4
    cmp     w6, #9
    add     w8, w6, #7
    csel    w6, w8, w6, hi
    cmp     w7, #9
    add     w8, w7, #7
    csel    w7, w8, w7, hi
    add     w6, w6, #'0'
    add     w7, w7, #'0'
    strb    w7, [x0], #1
    strb    w6, [x0], #1
    .else
    // The smaller viewer splits the original AX into two byte lanes.
    // Pack the low nibble below the high one, then bias both at once.
    lsl     w6, w5, #4
    uxtb    w7, w6
    lsr     w7, w7, #4
    bfi     w6, w7, #0, #8
    mov     w8, #0x3030
    orr     w6, w6, w8
    uxtb    w7, w6
    cmp     w7, #'9'
    add     w8, w6, #7
    csel    w6, w8, w6, hi
    lsr     w7, w6, #8
    cmp     w7, #'9'
    add     w8, w6, #0x700
    csel    w6, w8, w6, hi
    rev16   w6, w6                  // Write the high digit first
    strh    w6, [x0], #2
    .endif
    cbnz    w4, .Lrow
    mov     w6, #59                 // Entity terminator
    strb    w6, [x0], #1
.Lrow:
    subs    w3, w3, #1
    b.ne    .Lnext
    adr     x9, .Lbreak
    ldr     w10, [x9]
    str     w10, [x0], #4
    ldrh    w10, [x9, #4]
    strh    w10, [x0], #2
    mov     w3, #COLUMNS
.Lnext:
    subs    x2, x2, #1
    b.ne    .Lbyte
.Ldone:
    ret
    .size   .Lconvert, .-.Lconvert

    .section .rodata
.Lbreak:
    .ascii  "<br />"

    .section .note.GNU-stack,"",%progbits
