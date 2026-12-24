# =============================================================================
# Project:      asm-linux-maintenance
# File:         main.s
# Description:  Two independent bit objects with change, set and reset events.
# Architecture: RISC-V 64 | Linux RV64GC LP64D
# =============================================================================

    .include "oop/bit.inc"
    .include "linux.inc"

    .section .data
    bit_object a
    bit_object b

    .section .rodata
changed:
    .ascii  "bit a has changed - "
changed_end:
set_text:
    .ascii  "bit a is set\n"
set_text_end:
reset_text:
    .ascii  "bit a is reset\n"
reset_text_end:
changed_b:
    .ascii  "bit b has changed - "
set_b:
    .ascii  "bit b is set\n"
reset_b:
    .ascii  "bit b is reset\n"

    .section .text
    .global _start
    .type   _start, @function
_start:
    .irp    obj, a, b
    bit_bind \obj, on_changed, notify_changed
    bit_bind \obj, on_set, notify_set
    bit_bind \obj, on_reset, notify_reset
    .endr

    bit_call a, bit_set
    beqz    a1, .Lerror
    bit_call a, bit_invert
    beqz    a1, .Lerror
    bit_call a, bit_reset
    bnez    a1, .Lerror
    bit_call a, bit_invert
    beqz    a1, .Lerror
    bit_call a, bit_get
    li      t6, 1
    bne     a0, t6, .Lerror
    li      a1, 1
    bit_call a, bit_load
    bnez    a1, .Lerror

    bit_call b, bit_set
    beqz    a1, .Lerror
    bit_call b, bit_reset
    beqz    a1, .Lerror
    bit_call b, bit_invert
    beqz    a1, .Lerror
    bit_call b, bit_invert
    beqz    a1, .Lerror
    bit_call b, bit_get
    bne     a0, zero, .Lerror
    li      a1, 0
    bit_call b, bit_load
    bnez    a1, .Lerror
    li      a0, 0
    j       .Lexit
.Lerror:
    li      a0, 1
.Lexit:
    li      a7, SYS_EXIT
    ecall
    .size   _start, .-_start

# Each handler receives the object pointer in a0. Select equal-length
# messages by identity. A failed write exits immediately with status 1.
    .macro  notify event, left, right
    .type   \event, @function
\event:
    lla     a1, \left
    lla     a2, \left\()_end
    sub     a2, a2, a1
    lla     t0, \right
    lla     a3, b
    bne     a0, a3, 1f
    mv      a1, t0
1:
    j       .Lmessage
    .size   \event, .-\event
    .endm
    notify  notify_changed, changed, changed_b
    notify  notify_set, set_text, set_b
    notify  notify_reset, reset_text, reset_b
.Lmessage:
    addi    sp, sp, -16
    sd      ra, 0(sp)
    li      a0, STDOUT
    call    write_span
    ld      ra, 0(sp)
    addi    sp, sp, 16
    bltz    a0, .Lerror
    ret

    .section .note.GNU-stack,"",@progbits
