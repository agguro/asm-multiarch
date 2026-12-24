// =============================================================================
// Project:      asm-linux-maintenance
// File:         ansi.inc
// Description:  Assemble fixed 80 by 24 terminal frames before writing them.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .equ    interface, 1
    .section .rodata
hide:
    .ascii  "\033[2J\033[H\033[?25l"
    .equ    hide_len, .-hide
restore:
    .ascii  "\033[0m\033[2J\033[H\033[?25h"
    .equ    restore_len, .-restore
    .section .bss
frame:
    .skip   4096                        // At most 40 rows of 38 cells + CSI codes

    .section .text
    .macro  end_ui
    mov     w0, #STDOUT
    adr     x1, restore
    mov     x2, #restore_len
    bl      write_span
    tbz     x0, #63, 1f
    mov     w28, #1
1:
    .endm
    .macro  on_key
    adr     x9, key
    ldrb    w9, [x9]
    cmp     w9, #4
    b.eq    .Lquit
    .endm

// x23 advances through the frame. x0–x4 and flags are scratch.
    .macro  flush_frame
    adr     x1, frame
    sub     x2, x23, x1
    mov     w0, #STDOUT
    bl      write_span
    tbnz    x0, #63, .Lbroken
    .endm
    .macro  copy_text
1:
    ldrb    w3, [x1], #1
    strb    w3, [x23], #1
    subs    w2, w2, #1
    b.ne    1b
    .endm
    .macro  append text
    adr     x1, \text
    mov     w2, #\text\()_len
    copy_text
    .endm

// Append unsigned w0 as decimal digits. Push the sentinel and each
// remainder into aligned stack slots, then pop in display order.
    .macro  decimal
    mov     w1, #10
    mov     w2, #-1
    str     w2, [sp, #-16]!
1:
    udiv    w2, w0, w1
    msub    w3, w2, w1, w0
    add     w3, w3, #'0'
    str     w3, [sp, #-16]!
    mov     w0, w2
    cbnz    w0, 1b
2:
    ldr     w0, [sp], #16
    tbnz    w0, #31, 3f
    strb    w0, [x23], #1
    b       2b
3:
    .endm

// Row and column are immediate values or registers above w4.
    .macro  cursor row, col
    mov     w0, #0x5b1b
    strh    w0, [x23], #2
    mov     w0, \row
    decimal
    mov     w0, #59
    strb    w0, [x23], #1
    mov     w0, \col
    decimal
    mov     w0, #72
    strb    w0, [x23], #1
    .endm

// Draw ten rows starting at w9 (top) and w10 (left). The two
// supported widths are 30 and 38. Clobbers w11–w15 and cursor scratch.
    .macro  box width
    mov     w11, w9
    mov     w12, #0
.Lrow\@:
    cursor  w11, w10
    mov     w13, #(\width-2)
    mov     w14, #'|'
    mov     w15, #32
    cbz     w12, .Ledge\@
    cmp     w12, #9
    b.ne    .Lfirst\@
.Ledge\@:
    mov     w14, #'+'
    mov     w15, #'-'
.Lfirst\@:
    strb    w14, [x23], #1
.Lfill\@:
    strb    w15, [x23], #1
    subs    w13, w13, #1
    b.ne    .Lfill\@
    strb    w14, [x23], #1
    add     w11, w11, #1
    add     w12, w12, #1
    cmp     w12, #10
    b.lo    .Lrow\@
    .endm
