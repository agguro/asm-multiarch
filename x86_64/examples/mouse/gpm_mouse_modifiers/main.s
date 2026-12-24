# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Show every held modifier and button on a mouse press.
# Architecture: x86_64 | Linux SysV ABI | AT&T Syntax
# =============================================================================

    .section .rodata
    .macro  message name, text
    .set    \name, .
    .ascii  "\text"
    .set    \name\()_len, .-\name
    .endm
    message report, "report string: "
    message shift, "Shift + "
    message ctrl, "Ctrl + "
    message alt, "Left Alt + "
    message altgr, "Right Alt + "
    message left, " Left Button click "
    message middle, " Middle Button click "
    message right, " Right Button click "
newline:
    .byte   10

# Test each bit independently so combinations retain the source order.
    .macro  show offset, mask, name
    testb   $\mask, event+\offset(%rip)
    jz      1f
    output  \name, \name\()_len
1:
    .endm
    .macro  on_key
    .endm
    .macro  on_event
    testl   $down, event+12(%rip)
    jz      .Lpoll
    output  report, report_len
    show    1, 1, shift
    show    1, 4, ctrl
    show    1, 8, alt
    show    1, 2, altgr
    show    0, 4, left
    show    0, 2, middle
    show    0, 1, right
    output  newline, 1
    .endm
    .include "../gpm.inc"
