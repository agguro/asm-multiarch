// =============================================================================
// Project:      asm-linux-maintenance
// File:         main.s
// Description:  Route motion and button events to four terminal regions.
// Architecture: AArch64 | Armv8-A Linux AAPCS64
// =============================================================================

    .include "../ansi.inc"
    .section .rodata
grid:
    .byte   1, 1, 12, 1, 1, 40, 12, 40  // Top and left, column-major order
entered:
    .ascii  "Entered              "
leaving:
    .ascii  "Leaving              "
pressed:
    .ascii  "Mouse button down    "
released:
    .ascii  "Mouse button up      "
left:
    .ascii  "Left Button clicked  "
middle:
    .ascii  "Middle Button clicked"
right:
    .ascii  "Right Button clicked "
blank:
    .fill   21, 1, 32

// x21 holds the grid base. x19 is the current region offset and x20
// the candidate offset. Eight denotes a point outside every region.
    .macro  origin index
    add     x11, x21, \index
    ldrb    w9, [x11]
    ldrb    w10, [x11, #1]
    .endm
    .macro  position row
    origin  x19
    add     w9, w9, #\row
    add     w10, w10, #1
    cursor  w9, w10
    .endm
    .macro  message text
    adr     x1, \text
    mov     w2, #21
    copy_text
    .endm

    .macro  begin_ui
    adr     x21, grid
    adr     x23, frame
    append  hide
    mov     x19, #0
.Ldraw:
    origin  x19
    box     38
    add     x19, x19, #2
    cmp     x19, #8
    b.lo    .Ldraw
    flush_frame
    .endm

// Unsigned offsets include borders and reject negative coordinates.
// On a transition, update the previous region before the new one.
    .macro  on_event
    adr     x23, frame
    mov     x20, #0
.Lfind:
    origin  x20
    ldrh    w0, [x24, #8]
    sub     w0, w0, w10
    cmp     w0, #38
    b.hs    .Lnext
    ldrh    w0, [x24, #10]
    sub     w0, w0, w9
    cmp     w0, #10
    b.lo    .Lfound
.Lnext:
    add     x20, x20, #2
    cmp     x20, #8
    b.lo    .Lfind
.Lfound:
    cmp     x20, x19
    b.eq    .Laction
    cmp     x19, #8
    b.eq    .Lenter
    position 1
    message leaving
.Lenter:
    mov     x19, x20
    cmp     x19, #8
    b.eq    .Lflush
    position 1
    message entered
.Laction:
    cmp     x19, #8
    b.eq    .Lflush
    ldr     w12, [x24, #12]
    tst     w12, #down
    b.eq    .Lrelease
    position 8
    message pressed
    b       .Lbuttons
.Lrelease:
    tst     w12, #up
    b.eq    .Lflush
    position 8
    message released
.Lbuttons:
    position 5
    ldrb    w9, [x24]
    tbz     w9, #2, .Lmiddle
    message left
    b       .Lflush
.Lmiddle:
    tbz     w9, #1, .Lright
    message middle
    b       .Lflush
.Lright:
    tbz     w9, #0, .Lclear
    message right
    b       .Lflush
.Lclear:
    message blank
.Lflush:
    flush_frame
    .endm
    .include "../gpm.inc"
