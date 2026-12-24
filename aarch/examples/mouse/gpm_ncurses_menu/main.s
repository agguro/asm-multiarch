// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Highlight a menu on motion and report clicks on row 23.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../ansi.inc"
    .section .rodata
choices:
    .ascii  "Choice 1Choice 2Choice 3Choice 4Exit"
lengths:
    .byte   8, 8, 8, 8, 4
reverse:
    .ascii  "\033[7m"
    .equ    reverse_len, .-reverse
reset:
    .ascii  "\033[0m"
    .equ    reset_len, .-reset
selection:
    .ascii  "Choice made is : "
    .equ    selection_len, .-selection
chosen:
    .ascii  " String Chosen is \""
    .equ    chosen_len, .-chosen

    .macro  label_text
    adr     x1, choices
    add     x1, x1, x20, lsl #3
    adr     x2, lengths
    ldrb    w2, [x2, x20]
    copy_text
    .endm

    .macro  begin_ui
    output  hide, hide_len
    mov     w19, #0                 // Initially highlight Choice 1
    b       .Ldraw
    .endm

// w19 retains the highlighted choice. w20 indexes the current row.
// Unsigned comparisons also reject negative offsets from the box.
    .macro  on_event
    ldrh    w20, [x24, #10]
    sub     w20, w20, #10
    cmp     w20, #4
    b.hi    .Lpoll
    ldrh    w9, [x24, #8]
    sub     w9, w9, #27
    adr     x10, lengths
    ldrb    w10, [x10, x20]
    cmp     w9, w10
    b.hs    .Lpoll                  // Exclude the blank after each label
    ldr     w9, [x24, #12]
    tbz     w9, #0, .Lclick
    cmp     w19, w20
    b.eq    .Lpoll
    mov     w19, w20
.Ldraw:
    adr     x23, frame
    mov     w9, #7
    mov     w10, #25
    box     30
    mov     w20, #0
.Litem:
    add     w9, w20, #10
    cursor  w9, #27
    cmp     w20, w19
    b.ne    .Lplain
    append  reverse
.Lplain:
    label_text
    append  reset
    add     w20, w20, #1
    cmp     w20, #5
    b.lo    .Litem
    flush_frame
    b       .Lpoll
.Lclick:
    tst     w9, #down
    b.eq    .Lpoll
    cmp     w20, #4
    b.eq    .Lquit
    adr     x23, frame
    cursor  #23, #1
    mov     w1, #80
    mov     w0, #32
.Lclear:
    strb    w0, [x23], #1
    subs    w1, w1, #1
    b.ne    .Lclear
    cursor  #23, #1
    append  selection
    add     w0, w20, #1
    decimal
    append  chosen
    label_text
    mov     w0, #0x0a22
    strh    w0, [x23], #2
    flush_frame
    .endm
    .include "../gpm.inc"
