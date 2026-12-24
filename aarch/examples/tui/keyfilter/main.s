// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Author:       Agguro (archive)
// Date:         2011 (archive)
// Description:  Show input bytes as uppercase hexadecimal. Preserve the archive
//               ESC filter from the FreeBSD Developers’ Handbook, section 11.7,
//               and the subtree rolling QUIT filter with branchless conversion.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    KEY_FILTER, 1
    .equ    ESCAPE, 27
    .equ    QUIT_WORD, 0x51554954
    .equ    LETTER_GAP, 'A' - '9' - 1

    .section .rodata
prompt:
    .if ARCHIVE
    .ascii  "filter - by Agguro 2011 source:  FreeBSD Developers’ Handbook.\n"
    .ascii  "The program shows the ASCII codes of the pressed keys. ESC terminates the "
    .ascii  "program with key code or CTRL-C without.\n"
    .else
    .ascii  "KeyFilter 2026 - Pure Assembly Edition\n"
    .ascii  "Type 'QUIT' to exit.\n"
    .endif
    .ascii  "start typing >> "
    .equ    prompt_size, .-prompt

    .section .data
.Lhex:
    .ascii  "00 "

    .section .bss
    .balign 4
.Lrolling:
    .skip   4

// consume_keys takes x1 bytes and positive x0 count. Keep the span
// in x20 and x21 across write_span. Preserve x19 for terminal cleanup.
// Clobbers x0–x15, x20–x22, x30 and NZCV. Branch back for another read.
    .macro  consume_keys
    mov     x20, x1
    add     x21, x1, x0
.Lbyte:
    ldrb    w22, [x20], #1
    adr     x1, .Lhex
    .if     ARCHIVE
    // Put the high nibble in the upper byte and bias both digits at once.
    and     w9, w22, #15
    and     w10, w22, #0xf0
    orr     w9, w9, w10, lsl #4
    mov     w10, #0x3030
    orr     w9, w9, w10
    uxtb    w10, w9
    cmp     w10, #'9'
    b.ls    .Lhigh
    add     w9, w9, #LETTER_GAP
.Lhigh:
    lsr     w10, w9, #8
    cmp     w10, #'9'
    b.ls    .Lpack
    add     w9, w9, #(LETTER_GAP << 8)
.Lpack:
    rev16   w9, w9                  // Little-endian store puts high digit first
    strh    w9, [x1]
    mov     w2, #2
    cmp     w22, #ESCAPE
    cinc    w2, w2, ne              // No space between final ESC code and LF
    .else
    // A word shift drops the oldest byte even when QUIT spans reads.
    adr     x9, .Lrolling
    ldr     w10, [x9]
    orr     w10, w22, w10, lsl #8
    str     w10, [x9]
    mov     w11, #(QUIT_WORD & 0xffff)
    movk    w11, #(QUIT_WORD >> 16), lsl #16
    cmp     w10, w11
    b.eq    .Lsuccess               // Suppress only the final T

    lsr     w9, w22, #4
    and     w10, w22, #15
    mov     w11, #LETTER_GAP
    cmp     w9, #10
    cset    w12, hs
    madd    w9, w12, w11, w9
    cmp     w10, #10
    cset    w12, hs
    madd    w10, w12, w11, w10
    add     w9, w9, #'0'
    add     w10, w10, #'0'
    strb    w9, [x1]
    strb    w10, [x1, #1]
    mov     w2, #3
    .endif
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lrestore_error
    .if     ARCHIVE
    cmp     w22, #ESCAPE
    b.eq    .Lsuccess
    .endif
    cmp     x20, x21
    b.lo    .Lbyte
    b       .Lread
    .endm

    .include "macros/key_wait.inc"
