# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Echo keyboard input and report event types and signed positions.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .section .rodata
kind:
    .ascii  "Event Type: "
x_text:
    .ascii  " at x="
y_text:
    .ascii  " y="
newline:
    .byte   10

# Expand the historical backwards DIV loop. The largest event type has
# ten digits. Negate signed coordinates in a wider register before division.
    .macro  number
    lla     a1, digits+16
    mv      t0, a0
    bgez    a0, 3f
    neg     a0, a0
3:
    li      t1, 10
1:
    divu    t2, a0, t1
    remu    t3, a0, t1
    addi    t3, t3, '0'
    addi    a1, a1, -1
    sb      t3, 0(a1)
    mv      a0, t2
    bnez    a0, 1b
    bgez    t0, 2f
    li      t3, '-'
    addi    a1, a1, -1
    sb      t3, 0(a1)
2:
    lla     a2, digits+16
    sub     a2, a2, a1
    li      a0, STDOUT
    call    write_span
    bltz    a0, .Lbroken
    .endm
    .section .bss
digits:
    .skip   16

    .macro  on_key
    output  key, 1
    .endm
    .macro  on_event
    output  kind, 12
    lwu     a0, 12(s6)
    number
    output  x_text, 6
    lh      a0, 8(s6)
    number
    output  y_text, 3
    lh      a0, 10(s6)
    number
    output  newline, 1
    .endm
    .include "../gpm.inc"
